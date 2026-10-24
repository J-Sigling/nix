{ nixpkgs, nixpkgsUnstable, flake-utils, rust-overlay }:
system:
let
  overlays = [ (import rust-overlay) ];
  pkgs = import nixpkgs {
    config.allowUnfree = true;
    inherit system overlays;
  };
  unstablePkgs = import nixpkgsUnstable {
    config.allowUnfree = true;
    inherit system;
  };
  rustToolchain = pkgs.rust-bin.nightly.latest.default.override {
    extensions = [ "rust-src" ];
    targets = [ "riscv32imac-unknown-none-elf" ];
  };
  sccachePackage = unstablePkgs.sccache;
in
{
  # Function to create a Rust dev shell with additional packages
  mkRustShell = {
    ide ? "rustrover",
    enableSccache ? true,
    sccacheCacheSize ? "30G",
    sccacheIdleTimeout ? 0,
    sccacheBaseDirs ? [ "$HOME/RustroverProjects" "$HOME/.air/worktrees" ],
    extraBuildInputs ? [],
    extraNativeBuildInputs ? [],
    extraEnv ? {},
    extraShellHook ? ""
  }:
    with pkgs;
    let
      allNativeBuildInputs = [
        pkg-config
      ] ++ lib.optionals enableSccache [ sccachePackage ] ++ extraNativeBuildInputs;

      allBuildInputs = [
        rustToolchain
        bash
        udev
        openssl
      ] ++ extraBuildInputs;

      sccacheEnv = lib.optionalAttrs enableSccache {
        RUSTC_WRAPPER = "sccache";
        SCCACHE_CACHE_SIZE = sccacheCacheSize;
        SCCACHE_IDLE_TIMEOUT = toString sccacheIdleTimeout;
      };

      sccacheBaseDirsHook = lib.optionalString enableSccache ''
        if [ -z "''${SCCACHE_BASEDIRS:-}" ]; then
          export SCCACHE_BASEDIRS="${lib.concatStringsSep ":" sccacheBaseDirs}"
        fi
      '';

      # X11/GUI libraries required to launch a desktop IDE (skiko/AWT) on NixOS,
      # where these are not available in the default library search paths.
      guiLibs = [
        xorg.libX11
        xorg.libXext
        xorg.libXcursor
        xorg.libXrandr
        xorg.libXrender
        xorg.libXi
        xorg.libXcomposite
        xorg.libXdamage
        xorg.libXfixes
        xorg.libxcb
        xorg.libXinerama
        xorg.libXtst
        xorg.libXft
        xorg.libXt
        xorg.libICE
        xorg.libSM
        freetype
        fontconfig
        libGL
        libGLU
      ];

      # Runtime libs for JCEF, which renders the Markdown preview and other web views.
      markdownPreviewLibs = [
        glib
        nss
        nspr
        dbus
        cups
        expat
        atk
        at-spi2-core
        cairo
        pango
        alsa-lib
        libxkbcommon
        libgbm
        mesa
        gtk3
        gdk-pixbuf
        wayland
        libdrm
        libxshmfence
      ];

      ideLibraryPath = lib.makeLibraryPath (allBuildInputs ++ guiLibs ++ markdownPreviewLibs);

      trimmedExtraShellHook = lib.strings.trim extraShellHook;

      # Available IDEs that the shell hook can launch
      ides = {
        rustrover = {
          name = "RustRover";
          script = "/home/siglaz/.local/share/JetBrains/Toolbox/scripts/rustrover";
        };
        pycharm = {
          name = "PyCharm";
          script = "/home/siglaz/.local/share/JetBrains/Toolbox/scripts/pycharm";
        };
        air = {
          name = "Air";
          script = "/home/siglaz/.local/share/JetBrains/Toolbox/scripts/air";
        };
        zeditor = {
          name = "Zed";
          script = "/home/siglaz/.nix-profile/bin/zeditor";
          direct = true;
        };
      };
      selectedIde = ides.${ide} or (throw "Unknown ide '${ide}', expected one of: ${lib.concatStringsSep ", " (builtins.attrNames ides)}");

      # Zed ships an ELF binary rather than a bash wrapper, so run it directly.
      launchCmd = if selectedIde.direct or false
        then "exec ${selectedIde.script} \"$PWD\""
        else "exec bash ${selectedIde.script} \"$PWD\"";
    in
    mkShell (sccacheEnv // extraEnv // {
      #Environment Variables
      LD_LIBRARY_PATH = lib.makeLibraryPath allBuildInputs;
      nativeBuildInputs = allNativeBuildInputs;
      buildInputs = allBuildInputs;

      shellHook = ''
        ${sccacheBaseDirsHook}
        echo -e "\nStarting ${selectedIde.name} DevShell:\nloading..."
        (
          export LD_LIBRARY_PATH="${ideLibraryPath}"
          unset LD_PRELOAD
          ${launchCmd}
        ) >"/tmp/${selectedIde.name}-devshell.log" 2>&1 &
      '' + (if trimmedExtraShellHook != "" then "\n" + trimmedExtraShellHook else "");
    });

  # Export useful items
  inherit rustToolchain;
  inherit pkgs;
}
