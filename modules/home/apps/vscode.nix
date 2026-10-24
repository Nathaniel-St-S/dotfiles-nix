_: {
  flake.modules.vscode = {
    system = { pkgs, ... }: {
      my.allowedUnfreePackages = [
        "vscode"
        "vscode-extension-MS-python-vscode-pylance"
        "vscode-extension-github-copilot"
      ];
      environment.systemPackages = with pkgs; [
        vscode
        python3
        pyright
        ruff
      ];
      environment.variables = {
        NODE_EXTRA_CA_CERTS = "/etc/ssl/certs/ca-certificates.crt";
        NODE_OPTIONS = "--dns-result-order=ipv4first";
      };
    };

    home =
      { pkgs, ... }:
      let
        # Build the pmndrs (Poimandres) theme directly from the Visual Studio Marketplace
        poimandres-theme = pkgs.vscode-utils.extensionFromVscodeMarketplace {
          name = "pmndrs";
          publisher = "pmndrs";
          version = "0.3.0";
          hash = "sha256-dnUExIBPeSiNcxQ2xqpw3tXRuKGZbU6ujXBA7SyryWE=";
        };
      in
      {
        my.persistence.directories = [
          ".config/Code"
          ".local/share/vscode"
          # The following path is already declared in Nextcloud.
          # If it is ever removed from Nextcloud, make sure to update it here.
          # ".local/share/keyrings"
          ".config/github-copilot"
        ];

        programs.vscode = {
          enable = true;
          package = pkgs.vscode-with-extensions.override {
            vscode =
              (pkgs.vscode.override {
                commandLineArgs = "--password-store=gnome-libsecret";
              }).overrideAttrs
                (old: {
                  postFixup = (old.postFixup or "") + ''
                    chmod +x $out/lib/vscode/resources/app/node_modules.asar.unpacked/@github/copilot-sdk-linux-x64/prebuilds/linux-x64/copilot-runtime
                  '';
                });

            vscodeExtensions =
              (with pkgs.vscode-extensions; [
                # --- Language & Core ---
                ms-python.python # Python base support
                ms-python.vscode-pylance # Python language server / intellisense
                charliermarsh.ruff # Python linter + formatter

                # --- AI Completion & Chat ---
                github.copilot
                github.copilot-chat # Copilot Chat panel & inline edit

                # --- Productivity & Diagnostics ---
                usernamehw.errorlens
                yzhang.markdown-all-in-one
                tamasfe.even-better-toml
                eamodio.gitlens
                pkief.material-icon-theme
              ])
              ++ [
                poimandres-theme
              ];
          };
        };
      };
  };
}
