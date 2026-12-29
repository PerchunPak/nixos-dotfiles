{
  pkgs,
  lib,
  nixosConfig,
  ...
}:
let
  icons = pkgs.runCommandLocal "rofi-icons" { } ''
    mkdir $out
    sed 's/#000/#fff/g' ${./icons/search.svg} > $out/search.svg

    for name in terminal text photo equal; do
      {
        echo '<svg xmlns="http://www.w3.org/2000/svg" width="40" height="40" viewBox="0 0 40 40">'
        echo '<circle cx="20" cy="20" r="20" fill="#fff" fill-opacity="0.16"/>'
        echo '<g transform="translate(8 8)">'
        grep -o '<path[^>]*/>' ${./icons}/$name.svg | sed 's/#000/#fff/g'
        echo '</g></svg>'
      } > $out/$name.svg
    done
  '';

  clipboard = pkgs.writeShellScript "rofi-clipboard" ''
    set -uo pipefail
    export PATH=${
      lib.makeBinPath [
        pkgs.cliphist
        pkgs.wl-clipboard
        pkgs.coreutils
      ]
    }

    if [[ -z ''${1:-} ]]; then
      cliphist list | while IFS= read -r line; do
        text=''${line#*$'\t'}
        icon=text
        [[ $text == "[[ binary data "* ]] && icon=photo
        printf '%s\0display\x1f%s\x1ficon\x1f${icons}/%s.svg\n' "$line" "''${text//$'\x1f'/ }" "$icon"
      done
    else
      cliphist decode <<<"$1" | wl-copy
    fi
  '';
in
{
  catppuccin.rofi.enable = false;

  programs.rofi = {
    enable = nixosConfig.my.gui.enable;
    theme = {
      "@theme" = "${./theme.rasi}";
      icon-search.filename = "${icons}/search.svg";
    };
    plugins = [ pkgs.rofi-calc ];
    settings = {
      modi = "drun,run,calc,clipboard:${clipboard}";
      display-drun = "Apps";
      display-run = "Run";
      display-clipboard = "Clipboard";
      display-calc = "Calc";

      # Tab cycles tabs. Tab and Shift+Tab are kb-element-next/prev by
      # default, and rofi refuses to start on a duplicate binding, so both
      # have to be cleared first.
      kb-element-next = "";
      kb-element-prev = "";
      kb-mode-next = "Tab";
      kb-mode-previous = "ISO_Left_Tab";
      drun-match-fields = "name,generic,keywords,categories";
      drun-display-format = "{icon} {name}";
      show-icons = true;
      run.fallback-icon = "${icons}/terminal.svg";
      dmenu.fallback-icon = "${icons}/text.svg";
      calc = {
        fallback-icon = "${icons}/equal.svg";
        hint-result = "";
        hint-welcome = "Calculator";
      };
      sidebar-mode = true;
      terminal = "zellij terminal";
      run-command = "uwsm app -- {cmd}";
      run-shell-command = "uwsm app -- {terminal} -e {cmd}";
    };
  };
}
