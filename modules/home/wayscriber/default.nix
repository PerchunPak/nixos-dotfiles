{
  lib,
  nixosConfig,
  ...
}:
let
  base-preset = {
    arrow_angle = 26;
    arrow_head_at_end = true;
    arrow_length = 20;
    color = "red";
    drag_tools = {
      left = {
        ctrl_drag_tool = "rect";
        ctrl_shift_drag_tool = "arrow";
        drag_tool = "pen";
        shift_drag_tool = "line";
        tab_drag_tool = "ellipse";
      };
    };
    fill_enabled = false;
    font_size = 32;
    marker_opacity = 0.9;
    polygon_sides = 5;
    show_status_bar = true;
    size = 3;
    text_background_enabled = false;
    tool_settings = {
      arrow = {
        color = "red";
        size = 3;
      };
      blur = {
        color = "red";
        size = 3;
      };
      ellipse = {
        color = "red";
        size = 3;
      };
      eraser_size = 12;
      line = {
        color = "red";
        size = 3;
      };
      marker = {
        color = "yellow";
        size = 20;
      };
      pen = {
        color = "red";
        size = 3;
      };
      rect = {
        color = "red";
        size = 3;
      };
      step_marker = {
        color = "red";
        size = 19.2;
      };
    };
  };
in
{
  imports = [ ./module.nix ];

  services.wayscriber = {
    enable = lib.mkDefault nixosConfig.my.gui.enable;
    settings = {
      config_revision = 3;
      presets = {
        slot_1 = base-preset // {
          tool = "live-shape";
        };
        slot_2 = base-preset // {
          tool = "pen";
        };
        slot_3 = base-preset // {
          tool = "select";
        };
      };
      ui = {
        show_onboarding_hints = false;
        toolbar = {
          top_minimized = true;
          items = {
            hidden = [
              "top.tool.ellipse"
              "top.tool.laser"
              "top.tool.line"
              "top.tool.spotlight"
              "top.tool.rect"
            ];
            order = {
              side_sections = [
                "side.actions.freeze"
                "side.actions.redo-all"
                "side.actions.redo-all-delayed"
                "side.actions.reset-zoom"
                "side.actions.toggle-zoom-lock"
                "side.actions.undo-all"
                "side.actions.undo-all-delayed"
                "side.actions.zoom-in"
                "side.actions.zoom-out"
                "side.boards.delete"
                "side.boards.duplicate"
                "side.boards.new"
                "side.boards.next"
                "side.boards.picker"
                "side.boards.previous"
                "side.group.actions"
                "side.group.actions-advanced"
                "side.group.boards"
                "side.group.pages"
                "side.group.presets"
                "side.group.step-undo"
                "side.group.text-controls"
                "side.group.zoom-actions"
                "side.pages.delete"
                "side.pages.duplicate"
                "side.pages.new"
                "side.pages.next"
                "side.pages.previous"
                "side.session.clear"
                "side.session.home"
                "side.session.info"
                "side.session.manager"
                "side.session.open"
                "side.session.save-as"
                "side.settings.about"
                "side.settings.actions"
                "side.settings.advanced-actions"
                "side.settings.boards"
                "side.settings.command-palette"
                "side.settings.config-file"
                "side.settings.configurator"
                "side.settings.context-aware-ui"
                "side.settings.floating-badge-always"
                "side.settings.pages"
                "side.settings.preset-toasts"
                "side.settings.presets"
                "side.settings.status-bar"
                "side.settings.status-board-badge"
                "side.settings.status-page-badge"
                "side.settings.step-controls"
                "side.settings.text-controls"
                "side.settings.zoom-actions"
              ];
              top_controls = [
                "top.utility.highlight"
                "top.utility.highlight-ring"
                "top.utility.ocr"
                "top.utility.sticky-note"
                "top.utility.text"
              ];
              top_tools = [
                "top.tool.select"
                "top.tool.pen"
                "top.tool.live-shape"
                "top.tool.arrow"
                "top.tool.blur"
                "top.tool.marker"
                "top.tool.step-marker"
                "top.tool.eraser"
                "top.tool.freeform-polygon"
                "top.tool.parallelogram"
                "top.tool.regular-polygon"
                "top.tool.rhombus"
                "top.tool.triangle"
              ];
            };
            shown = [
              "side.actions.freeze"
              "side.actions.redo-all"
              "side.actions.redo-all-delayed"
              "side.actions.reset-zoom"
              "side.actions.toggle-zoom-lock"
              "side.actions.undo-all"
              "side.actions.undo-all-delayed"
              "side.actions.zoom-in"
              "side.actions.zoom-out"
              "side.boards.delete"
              "side.boards.duplicate"
              "side.boards.new"
              "side.boards.next"
              "side.boards.picker"
              "side.boards.previous"
              "side.group.actions"
              "side.group.actions-advanced"
              "side.group.boards"
              "side.group.pages"
              "side.group.presets"
              "side.group.step-undo"
              "side.group.text-controls"
              "side.group.zoom-actions"
              "side.pages.delete"
              "side.pages.duplicate"
              "side.pages.new"
              "side.pages.next"
              "side.pages.previous"
              "side.session.clear"
              "side.session.home"
              "side.session.info"
              "side.session.manager"
              "side.session.open"
              "side.session.save-as"
              "side.settings.about"
              "side.settings.actions"
              "side.settings.advanced-actions"
              "side.settings.boards"
              "side.settings.command-palette"
              "side.settings.config-file"
              "side.settings.configurator"
              "side.settings.context-aware-ui"
              "side.settings.floating-badge-always"
              "side.settings.pages"
              "side.settings.preset-toasts"
              "side.settings.presets"
              "side.settings.status-bar"
              "side.settings.status-board-badge"
              "side.settings.status-page-badge"
              "side.settings.step-controls"
              "side.settings.text-controls"
              "side.settings.zoom-actions"
              "top.chrome.about"
              "top.chrome.close"
              "top.chrome.drag"
              "top.chrome.exit"
              "top.chrome.layout"
              "top.chrome.overflow"
              "top.chrome.pin"
              "top.group.quick-colors"
              "top.tool.arrow"
              "top.tool.blur"
              "top.tool.eraser"
              "top.tool.freeform-polygon"
              "top.tool.live-shape"
              "top.tool.marker"
              "top.tool.parallelogram"
              "top.tool.pen"
              "top.tool.regular-polygon"
              "top.tool.rhombus"
              "top.tool.select"
              "top.tool.step-marker"
              "top.tool.triangle"
              "top.utility.clear-canvas"
              "top.utility.fill"
              "top.utility.highlight"
              "top.utility.highlight-ring"
              "top.utility.icon-mode-icons"
              "top.utility.icon-mode-text"
              "top.utility.ocr"
              "top.utility.redo"
              "top.utility.screenshot"
              "top.utility.shape-picker"
              "top.utility.sticky-note"
              "top.utility.text"
              "top.utility.undo"
            ];
          };
        };
      };
      updates.check = false;
    };
  };
}
