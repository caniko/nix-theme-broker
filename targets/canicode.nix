{
  lib,
  options,
  selected,
  enabled ? true,
  ...
}: let
  render = import ../lib/renderers/t3code.nix {inherit lib;};
  hasCanicode = options ? programs.canicode.themes && options ? programs.canicode.settings;
in
  lib.mkMerge [
    (lib.mkIf (enabled && !hasCanicode) {
      assertions = [
        {
          assertion = false;
          message = "themeBroker.targets.canicode requires the Canicode Home Manager module (programs.canicode.themes and programs.canicode.settings)";
        }
      ];
    })
    (lib.optionalAttrs hasCanicode {
      programs.canicode.themes = lib.mkIf enabled {theme-broker = render selected;};
      programs.canicode.settings.defaultTheme = lib.mkIf enabled (lib.mkDefault "theme-broker");
    })
  ]
