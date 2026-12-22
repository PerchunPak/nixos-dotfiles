{
  inputs,
  lib,
  nixosConfig,
  pkgs,
  ...
}:
let
  module = lib.modules.importApply ../../../nvim inputs;
  wrapper = inputs.wrappers.lib.evalModule module;
  settings.wl-copy = nixosConfig.my.gui.enable;
  nvim = wrapper.config.wrap { inherit pkgs settings; };
  testNvim = wrapper.config.wrap {
    inherit pkgs settings;
    isTest = true;
  };
in
{
  home.packages = [
    nvim
    testNvim
  ];

  my.persistence.directories = [
    ".local/state/nvim/dbee"
    ".local/state/nvim/shada"
    ".local/state/nvim/undo"
    ".local/share/nvim/devdocs"
  ];
}
