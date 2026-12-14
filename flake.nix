{
  description = "DegenView desktop application from the upstream Linux release";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      inherit (builtins.fromJSON (builtins.readFile ./version.json)) version sha256;
      release = pkgs.stdenvNoCC.mkDerivation {
        pname = "degenview-release";
        inherit version;

        src = pkgs.fetchurl {
          url = "https://github.com/degenview/degenview/releases/download/v${version}/DegenView-v${version}-linux-x64.tar.gz";
          inherit sha256;
        };
        sourceRoot = ".";
        dontBuild = true;
        dontStrip = true;
        dontPatchELF = true;

        installPhase = ''
          runHook preInstall

          install -Dm755 degenview "$out/libexec/degenview"
          install -Dm644 degenview.png "$out/share/icons/hicolor/512x512/apps/degenview.png"
          install -Dm644 degenview.desktop "$out/share/applications/degenview.desktop"
          cp -r licenses "$out/share/licenses"

          runHook postInstall
        '';
      };

      degenview = pkgs.buildFHSEnv {
        pname = "degenview";
        inherit version;

        targetPkgs = pkgs: with pkgs; [
          libglvnd
          libx11
          libxcb
          libxcursor
          libxi
          libxkbcommon
          vulkan-loader
          wayland
          xdg-utils
        ];

        profile = ''
          export LIBGL_DRIVERS_PATH="''${LIBGL_DRIVERS_PATH:-/run/opengl-driver/lib/dri}"
          export __EGL_VENDOR_LIBRARY_DIRS="''${__EGL_VENDOR_LIBRARY_DIRS:-/run/opengl-driver/share/glvnd/egl_vendor.d}"
          export XDG_DATA_DIRS="/run/opengl-driver/share:''${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
        '';

        runScript = "${release}/libexec/degenview";

        extraInstallCommands = ''
          ln -s ${release}/libexec "$out/libexec"
          cp -r ${release}/share "$out/share"
          substituteInPlace "$out/share/applications/degenview.desktop" \
            --replace-fail 'Exec=degenview' "Exec=$out/bin/degenview"
        '';

        meta = {
          mainProgram = "degenview";
          platforms = [ system ];
          license = pkgs.lib.licenses.gpl3Only;
        };
      };
    in
    {
      packages.${system}.default = degenview;
      checks.${system}.degenview = degenview;
    };
}
