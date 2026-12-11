{
  pkgs,
  inputs,
  lib,
  nixosConfig,
  ...
}:
let
  rycee-nur = import "${inputs.rycee-nur}" { inherit pkgs; };

  profile = {
    bookmarks = {
      force = true;
      settings = [
        {
          name = "NixOS repo";
          url = "https://github.com/NixOS/nixpkgs";
        }
      ];
    };

    extensions = {
      force = true;
      packages = with rycee-nur.firefox-addons; [
        better-history-ng
        bitwarden
        darkreader
        disable-javascript
        grammarly
        historyblock
        improved-tube
        refined-github
        sponsorblock
        stylus
        ublock-origin
      ];

      settings = {
        # refined github
        "{a4c4eda4-fb84-4a84-b4a1-f7c1cbf2a1ad}".settings = {
          welcomed = true;
        };
        "uBlock0@raymondhill.net".settings = {
          selectedFilterLists = [
            "ublock-filters"
            "ublock-badware"
            "ublock-privacy"
            "ublock-quick-fixes"
            "ublock-unbreak"
            "adguard-generic"
            "adguard-mobile"
            "easylist"
            "adguard-spyware"
            "adguard-spyware-url"
            "easyprivacy"
            "urlhaus-1"
            "curben-phishing"
            "dpollock-0"
            "plowe-0"
            "adguard-mobile-app-banners"
            "adguard-other-annoyances"
            "adguard-popup-overlays"
            "adguard-social"
            "adguard-widgets"
            "adguard-cookies"
            "ublock-cookies-adguard"
            "easylist-newsletters"
            "easylist-notifications"
            "easylist-annoyances"
            "fanboy-social"
            "fanboy-cookiemonster"
            "ublock-cookies-easylist"
            "ublock-annoyances"
            "CZE-0"
            "RUS-0"
          ];
        };
      };
    };

    settings = {
      "extensions.webextensions.ExtensionStorageIDB.enabled" = false;
      "browser.download.lastDir" = "/home/perchun/Downloads";
      "browser.sessionstore.max_resumed_crashes" = -1;
      "mousewheel.default.delta_multiplier_y" = 100;
      "browser.sessionstore.restore_on_demand" = false;
      "zen.view.experimental-no-window-controls" = true;
    };

    search = {
      default = "google";

      engines = {
        "Nix Packages" = {
          urls = [
            {
              template = "https://search.nixos.org/packages";
              params = [
                {
                  name = "type";
                  value = "packages";
                }
                {
                  name = "channel";
                  value = "unstable";
                }
                {
                  name = "query";
                  value = "{searchTerms}";
                }
              ];
            }
          ];

          icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
          definedAliases = [ "@np" ];
        };
      };
    };
  };

  grammarly =
    # https://gitlab.com/rycee/nur-expressions/-/work_items/430
    assert lib.assertMsg (
      lib.getVersion rycee-nur.firefox-addons.grammarly == "8.939.0"
    ) "Grammarly changed in rycee-nur; review the 8.937.0 pin.";
    rycee-nur.firefox-addons.grammarly.override {
      version = "8.937.0";
      url = "https://addons.mozilla.org/firefox/downloads/file/4774290/grammarly_1-8.937.0.xpi";
      sha256 = "d8f2deca5a0d23d8d072ed24548d3897eef19bc871556b18d7c09e91c07139b7";
    };
in
{
  imports = [
    inputs.zen-browser.homeModules.beta
  ];

  config = lib.mkIf nixosConfig.my.gui.enable {
    programs.zen-browser = {
      enable = true;
      languagePacks = [
        "uk"
        "ru" # sorry
        "cs" # czech
      ];
      profiles = {
        perchun = profile;
        work = profile // {
          id = 1;
        };
      };
    };

    my.persistence.directories = [
      ".config/zen"
      ".cache/zen"
    ];

    home.file."/home/perchun/.config/zen/perchun/search.json.mozlz4".force = lib.mkForce true;
    home.file."/home/perchun/.config/zen/work/search.json.mozlz4".force = lib.mkForce true;
  };
}
