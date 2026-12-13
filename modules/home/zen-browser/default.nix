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
        mouse-pinch-to-zoom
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

  mouse-pinch-to-zoom = rycee-nur.firefox-addons.buildFirefoxXpiAddon {
    pname = "mouse-pinch-to-zoom";
    version = "2.4.1";
    addonId = "mouse-pinch-to-zoom@niziolek.dev";
    url = "https://addons.mozilla.org/firefox/downloads/file/4123119/mouse_pinch_to_zoom-2.4.1.xpi";
    sha256 = "628e930159cd16e41c91cd51422c629f6aba02689f14f12275c5f72499843f53";
    meta = with lib; {
      description = "Zoom in on a specific part of the website, like you would with a touchpad gesture!";
      license = licenses.mpl20;
      mozPermissions = [
        "storage"
        "notifications"
        "<all_urls>"
      ];
      platforms = platforms.all;
    };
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
