{ inputs, ... }:
{
  flake.modules.zen.home =
    {
      lib,
      config,
      pkgs,
      ...
    }:
    {

      imports = [ inputs.zen-browser.homeModules.beta ];

      my.persistence.directories = [
        ".local/share/zen"
        ".config/zen"
        ".cache/zen"
      ];

      programs.zen-browser = {
        enable = true;

        policies = {
          EnableTrackingProtection = {
            Value = true;
            Category = "strict";
            BaselineExceptions = true;
            ConvenienceExceptions = false;
          };
        };

        profiles.default = {
          id = 0;
          isDefault = true;
          pinsForce = true;

          # ddg = duckduckgo (not that one rapper)
          search = {
            force = true;
            default = "ddg";
          };

          # Pinned tabs need a randoom uuid
          pins = {
            "github" = {
              id = "f32ef326-7765-45d6-8a49-1b4a3b11fb2b";
              url = "https://github.com";
              isEssential = true;
              position = 100;
            };
            "codeberg" = {
              id = "e85ce697-1ead-4d05-bd29-6e956a9f69d0";
              url = "https://codeberg.org";
              isEssential = true;
              position = 200;
            };
            "piratenet" = {
              id = "7a6c80e3-0c60-4179-8186-d463d23c360a";
              url = "https://www.shu.edu/piratenet.html";
              isEssential = true;
              position = 300;
            };
            "gmail" = {
              id = "cb75ceaa-1387-4fe7-9038-59befc3db1c5";
              url = "https://mail.google.com";
              isEssential = true;
              position = 400;
            };
            "whatsapp" = {
              id = "d9e7d8e8-2c2d-47e5-ad92-6b885d841fd4";
              url = "https://web.whatsapp.com";
              isEssential = true;
              position = 500;
            };
            "youtube" = {
              id = "9e5ba205-ebbe-42ee-b45c-5da4907e2c47";
              url = "https://www.youtube.com";
              isEssential = true;
              position = 600;
            };
          };

          settings = {
            # ── Appearance ────────────────────────────────────────────────
            # Website appearance: dark (0=dark, 1=light, 2=system)
            "layout.css.prefers-color-scheme.content-override" = 0;

            # Default font: Noto Serif
            "font.default.x-western" = "serif";
            "font.name.serif.x-western" = "Noto Serif";

            # ── Vertical tabs ─────────────────────────────────────────────
            "zen.tabs.vertical.right-side" = true;
            "zen.tabs.show-newtab-vertical" = false;
            "zen.tabs.show-newtab-button-top" = false;

            # ── Search ────────────────────────────────────────────────────
            "browser.search.separatePrivateDefault" = false;
            "browser.search.separatePrivateDefault.ui.enabled" = false;

            "browser.search.suggest.enabled" = true;
            "browser.urlbar.suggest.searches" = true;
            "browser.ctrlTab.sortByRecentlyUsed" = true;

            # ── Privacy & Security ──────────────────────
            "browser.contentblocking.category" = "strict";
            "privacy.trackingprotection.allow_list.baseline.enabled" = true;
            "privacy.trackingprotection.allow_list.convenience.enabled" = false;
            "network.prefetch-next" = false;

            # ── Passwords ─────────────────────────────────────────────────
            "signon.rememberSignons" = false;
            "signon.autofillForms" = false;
            "signon.generation.enabled" = false;
            "signon.firefoxRelay.feature" = "disabled";
            "signon.management.page.breach-alerts.enabled" = false;

            # Allow Bitwarden to autofill
            "signon.formlessCapture.enabled" = false;
            "extensions.formautofill.available" = "off";
            "signon.privatebrowsing.autofill" = false;

            # ── Payment methods ───────────────────────────────────────────
            "extensions.formautofill.creditCards.enabled" = false;
            "extensions.formautofill.creditCards.supported" = "off";

            # ── Addresses ─────────────────────────────────────────────────
            "extensions.formautofill.addresses.enabled" = false;
            "extensions.formautofill.addresses.supported" = "off";

            # ── Custom CSS ────────────────────────────────────────────────
            "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
          };

          userChrome = ''
            @import url("file://${config.xdg.cacheHome}/noctalia/zen-browser/zen-userChrome.css");
          '';

          userContent = ''
            @import url("file://${config.xdg.cacheHome}/noctalia/zen-browser/zen-userContent.css");
          '';

          /*
            The uuid for the mods.
            right-clicking the mod on the store page and copying the link will get you the uuid
          */
          mods = [
            "a6335949-4465-4b71-926c-4a52d34bc9c0" # Better find bar
            # new zen update moved the position of the history panel and completely broke this
            # "253a3a74-0cc4-47b7-8b82-996a64f030d5" # Floating history
            "906c6915-5677-48ff-9bfc-096a02a72379" # Floating status bar
            "c01d3e22-1cee-45c1-a25e-53c0f180eea8" # Ghost tabs
            "0c3d77bf-44fc-47a6-a183-39205dfa5f7e" # Hidden reset button
            "4596d8f9-f0b7-4aeb-aa92-851222dc1888" # Only close on hover
            "ae051a40-3e3a-429a-a6f4-199a28b18a75" # Only reset on hover
            "c8d9e6e6-e702-4e15-8972-3596e57cf398" # Zen back forward
            # TS genuinely looks fucking ugly
            # "72f8f48d-86b9-4487-acea-eb4977b18f21" # Better CtrlTab panel
          ];

          extensions.packages = with inputs.firefox-addons.packages.${pkgs.stdenv.hostPlatform.system}; [
            ublock-origin
            darkreader
            decentraleyes
            bitwarden
            duckduckgo-privacy-essentials
            privacy-badger
            cookie-autodelete
          ];
        };
      };

      # Force zen to load the mods of a fresh install.
      home.activation.zenMods = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        MODS_SRC="$HOME/.config/zen/default/zen-mods-nix-managed.json"
        MODS_DST="$HOME/.config/zen/default/zen-mods.json"
        if [ -f "$MODS_SRC" ]; then
          cp "$MODS_SRC" "$MODS_DST"
        fi
      '';

      xdg.mimeApps.defaultApplications = {
        "text/html" = "zen-beta.desktop";
        "x-scheme-handler/http" = "zen-beta.desktop";
        "x-scheme-handler/https" = "zen-beta.desktop";
        "x-scheme-handler/ftp" = "zen-beta.desktop";
        "application/xhtml+xml" = "zen-beta.desktop";
        "application/x-extension-htm" = "zen-beta.desktop";
        "application/x-extension-html" = "zen-beta.desktop";
        "application/x-extension-xhtml" = "zen-beta.desktop";
        "application/x-extension-xht" = "zen-beta.desktop";
      };
    };
}
