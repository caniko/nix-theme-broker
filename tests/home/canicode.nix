{
  pkgs,
  homeManager,
  stylix,
  catppuccin,
  providers,
  adapters,
}: let
  inherit (pkgs) lib;
  # Match Canicode's nested settings option without depending on its flake.
  canicode = {
    options.programs.canicode = {
      enable = lib.mkEnableOption "Canicode";
      themes = lib.mkOption {
        type = lib.types.attrsOf (pkgs.formats.json {}).type;
        default = {};
      };
      settings = lib.mkOption {
        type = lib.types.submodule {
          options.defaultTheme = lib.mkOption {
            type = lib.types.str;
            default = "";
          };
        };
        default = {};
      };
    };
  };
  evaluate = modules:
    (homeManager.lib.homeManagerConfiguration {
      inherit pkgs;
      modules =
        [
          stylix.homeModules.stylix
          catppuccin.homeModules.default
          (import ../../modules/home-manager.nix {
            themeBrokerProviders = providers;
            themeBrokerBuiltinAdapters = adapters;
          })
          {
            home = {
              username = "test";
              homeDirectory = "/home/test";
              stateVersion = "26.05";
            };
            stylix.enable = false;
          }
        ]
        ++ modules;
    }).config;
  broker = {
    themeBroker = {
      enable = true;
      selection = {
        provider = "blackbox";
        variant = "dark";
        accent = "orange";
      };
      targets.canicode.backend = "auto";
    };
  };
  dark = evaluate [canicode broker];
  theme = dark.programs.canicode.themes.theme-broker;
  light = evaluate [
    canicode
    {
      themeBroker = {
        enable = true;
        selection = {
          provider = "catppuccin";
          variant = "latte";
          accent = "blue";
        };
        targets.canicode.backend = "generated";
      };
      programs.canicode = {
        settings.defaultTheme = "mine";
        themes.mine.name = "Mine";
      };
    }
  ];
  untouched = cfg: cfg.programs.canicode.themes == {} && cfg.programs.canicode.settings.defaultTheme == "";
  unmanaged = evaluate [canicode broker {themeBroker.targets.canicode.managed = false;}];
in
  assert dark.themeBroker.resolved.targets.canicode.backend == "generated";
  assert dark.themeBroker.resolved.targets.canicode.engine == "canicode";
  assert !dark.programs.canicode.enable;
  assert dark.programs.canicode.settings.defaultTheme == "theme-broker";
  assert theme.version == 1 && theme.appearance == "dark";
  assert theme.canvas == "#000000" && theme.colors.text == "#ebdbb2" && theme.accent == "#fe8019";
  assert theme.colors.terminalCursor == theme.accent && theme.colors.codeForeground == theme.colors.text;
  assert light.programs.canicode.themes.theme-broker.appearance == "light";
  assert light.programs.canicode.themes.theme-broker.accent == light.themeBroker.selected.roles.ui.accent.withHashtag;
  assert light.programs.canicode.themes.mine.name == "Mine" && light.programs.canicode.settings.defaultTheme == "mine";
  assert untouched unmanaged && !(unmanaged.themeBroker.resolved.targets ? canicode);
  assert untouched (evaluate [canicode]);
  assert untouched (evaluate [
    canicode
    {
      themeBroker = {
        enable = true;
        selection.provider = "blackbox";
      };
    }
  ]);
  assert !(builtins.tryEval (evaluate [broker])).success;
  assert (evaluate [broker {themeBroker.targets.canicode.managed = false;}]).themeBroker.enable; true
