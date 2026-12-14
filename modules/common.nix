{
  config,
  lib,
  options,
  pkgs,
  cosmicLib ? null,
  themeBrokerAdapters ? [],
  themeBrokerBuiltinAdapters ? [],
  themeBrokerPlatform ? "homeManager",
  themeBrokerProviders,
  ...
}: let
  # Read only input options here.  `config.themeBroker` also contains the
  # read-only `selected`/`resolved` outputs defined below; forcing that whole
  # attrset while computing those outputs creates an evaluation cycle.
  brokerEnabled = config.themeBroker.enable;
  themeLib = import ../lib {inherit lib;};
  customAdapters = map themeLib.mkAdapter (themeBrokerAdapters ++ config.themeBroker.registry.adapters);
  declaredAdapters = let
    declared = themeBrokerBuiltinAdapters ++ map themeLib.mkAdapter themeBrokerAdapters;
    uniqueIds = lib.unique (map (adapter: adapter.id) declared);
  in
    if builtins.length uniqueIds != builtins.length declared
    then throw "themeBroker: duplicate adapter ID; built-in and module adapter IDs must be unique"
    else declared;
  adapterIdsUnique = adapters: let
    ids = map (adapter: adapter.id) adapters;
  in
    builtins.length (lib.unique ids) == builtins.length ids;
  registryCfg = {
    providers = config.themeBroker.registry.providers;
    adapters = themeBrokerBuiltinAdapters ++ customAdapters;
    wallpapers = themeLib.validateRegistry config.themeBroker.registry.wallpapers;
  };
  selectionCfg = {
    provider = config.themeBroker.selection.provider;
    variant = config.themeBroker.selection.variant;
    accent = config.themeBroker.selection.accent;
    overrides = config.themeBroker.selection.overrides;
  };
  policyCfg = {
    defaultBackend = config.themeBroker.policy.defaultBackend;
    allowedNativeTiers = config.themeBroker.policy.allowedNativeTiers;
    requireAccentFidelity = config.themeBroker.policy.requireAccentFidelity;
    requireOverrideFidelity = config.themeBroker.policy.requireOverrideFidelity;
    onUnsupported = config.themeBroker.policy.onUnsupported;
    preferNative = config.themeBroker.policy.preferNative;
  };
  canonicalTarget = target: themeLib.targetAliases.${target} or target;
  rawTargetsCfg = lib.filterAttrs (_: targetCfg: targetCfg.managed) config.themeBroker.targets;
  configuredCanonicalTargets = map canonicalTarget (builtins.attrNames rawTargetsCfg);
  targetsCfg =
    if builtins.length configuredCanonicalTargets == builtins.length (lib.unique configuredCanonicalTargets)
    then
      lib.listToAttrs (lib.mapAttrsToList (target: value: {
          name = canonicalTarget target;
          inherit value;
        })
        rawTargetsCfg)
    else throw "themeBroker: target aliases and canonical target IDs cannot both be configured";
  # Stylix owns generic implementations. Registry engine tags identify the
  # temporary compatibility targets implemented by the broker.
  generatedRegistry = themeLib.generatedTargets;
  generatedTargets = builtins.attrNames generatedRegistry;
  # A registry entry may override its engine per platform (`engines`).
  engineOf = target:
    generatedRegistry.${target}.engines.${themeBrokerPlatform} or generatedRegistry.${target}.engine or "stylix";
  paletteEngines = {
    canicode = "Canicode";
    opencode-v2 = "OpenCode v2";
    t3code = "T3 Code";
  };
  cosmicAvailable =
    lib.hasAttrByPath ["wayland" "desktopManager" "cosmic" "appearance"] options
    && cosmicLib != null;
  profileRendererKinds = ["vscode-profile" "firefox-profile"];
  complexRendererKinds = ["gruvbox-browser" "gruvbox-cursors" "gruvbox-neovim" "gruvbox-vim" "gruvbox-vscode"];
  nativeOptionAdapters = declaredAdapters;
  validNativeOptions = target: value: let
    targetAdapters = builtins.filter (adapter: canonicalTarget adapter.target == target) nativeOptionAdapters;
    keys = lib.unique (lib.concatMap (adapter: adapter.capabilities.nativeOptions or []) targetAdapters);
    knownTarget = targetAdapters != [];
  in
    (!knownTarget || builtins.all (key: builtins.elem key keys) (builtins.attrNames value))
    && (!(value ? transparent) || builtins.isBool value.transparent)
    && (!(value ? name) || (builtins.isString value.name && value.name != ""))
    && (!(value ? profile) || (builtins.isString value.profile && value.profile != ""));
  declaredAdaptersById = lib.listToAttrs (map (adapter: {
      name = adapter.id;
      value = adapter;
    })
    declaredAdapters);
  hasRenderer = adapter: let
    declared = declaredAdaptersById.${adapter.id} or null;
  in
    declared
    != null
    && adapter == declared
    && themeLib.rendererSupported adapter;
  trustedRenderers = builtins.filter themeLib.rendererSupported themeBrokerBuiltinAdapters;
  customRenderers = builtins.filter hasRenderer customAdapters;
  renderableAdapters = trustedRenderers ++ customRenderers;
  generatedConfigTargets =
    builtins.filter (
      target:
        engineOf target
        == "stylix"
        && builtins.elem themeBrokerPlatform (generatedRegistry.${target}.platforms or [])
    )
    generatedTargets;
  manageStylixScheme = config.themeBroker.manageStylixScheme;
  selected = themeLib.resolveSelection {
    providers = registryCfg.providers;
    selection = selectionCfg;
    wallpapers = registryCfg.wallpapers;
  };
  targetSelections =
    lib.mapAttrs (
      target: targetCfg: let
        resolved = themeLib.resolveBackend {
          providerId = selected.provider;
          variantId = selected.variant;
          selection =
            selectionCfg
            // {
              accent = selected.accent;
              backend =
                if targetCfg.backend == "auto"
                then policyCfg.defaultBackend
                else targetCfg.backend;
              nativeOptions = targetCfg.nativeOptions;
            };
          targetId = target;
          platform = themeBrokerPlatform;
          generatedAvailable =
            builtins.elem target generatedTargets
            && builtins.elem themeBrokerPlatform (generatedRegistry.${target}.platforms or [])
            && (
              engineOf target
              != "cosmic-manager"
              || (
                if cosmicLib == null
                then throw "themeBroker: COSMIC generated target requires cosmicLib"
                else if !cosmicAvailable
                then throw "themeBroker: COSMIC generated target requires cosmic-manager options"
                else if selected.metadata.appearance != "dark"
                then throw "themeBroker: COSMIC generated target supports dark variants only"
                else true
              )
            );
          generatedAutoSafe = (generatedRegistry.${target} or {}).autoSafe or false;
          adapters = customRenderers;
          trustedAdapters = trustedRenderers;
          policy = policyCfg;
        };
        engine =
          if generatedRegistry ? ${target}
          then engineOf target
          else "stylix";
      in
        resolved
        // {nativeOptions = targetCfg.nativeOptions;}
        // lib.optionalAttrs (resolved.backend == "generated" && paletteEngines ? ${engine}) {
          inherit engine;
          reasons = ["${paletteEngines.${engine}} generated target selected" "theme rendered from the broker's resolved semantic palette"];
        }
    )
    targetsCfg;
  adaptersById = lib.listToAttrs (map (adapter: {
      name = adapter.id;
      value = adapter;
    })
    registryCfg.adapters);
  simpleNativeConfig =
    map (
      adapter:
        if (adapter.class or "simple") != "simple"
        then {}
        else
          lib.setAttrByPath adapter.optionPath (
            lib.mkIf (
              targetSelections ? ${adapter.target}
              && targetSelections.${adapter.target}.backend == "native"
              && targetSelections.${adapter.target}.adapter == adapter.id
            ) (
              {enable = true;}
              // (adapter.optionValues or {})
              // (targetSelections.${adapter.target}.nativeOptions or {})
            )
          )
    )
    (builtins.filter (
        adapter:
          (adapter.class or "simple")
          == "simple"
          && builtins.elem themeBrokerPlatform (adapter.platforms or [])
          && builtins.isList (adapter.optionPath or null)
      )
      declaredAdapters);
  catppuccinNative = builtins.any (
    targetCfg: let
      adapter =
        if targetCfg.adapter == null
        then {}
        else adaptersById.${targetCfg.adapter} or {};
    in
      (adapter.module or null) == "catppuccin"
  ) (builtins.attrValues targetSelections);
  profileRendererModules = map (
    adapter: let
      inherit (adapter) target rendererKind;
      profile = targetSelections.${target}.nativeOptions.profile or "default";
      enabled =
        targetSelections ? ${target}
        && targetSelections.${target}.backend == "native"
        && targetSelections.${target}.adapter == adapter.id;
    in
      if rendererKind == "vscode-profile"
      then import ../native/catppuccin/home-manager/vscode.nix {inherit enabled lib profile target;}
      else import ../native/catppuccin/home-manager/firefox.nix {inherit enabled lib profile;}
  ) (builtins.filter (adapter: builtins.elem (adapter.rendererKind or null) profileRendererKinds) declaredAdapters);
  nativeConfig =
    [
      (lib.mkIf catppuccinNative {
        catppuccin = {
          enable = true;
          autoEnable = lib.mkForce false;
          flavor = selected.variant;
          accent = selected.accent;
        };
      })
    ]
    ++ simpleNativeConfig
    ++ lib.optional (themeBrokerPlatform == "homeManager") (lib.mkMerge [
      (lib.mkIf (
          targetSelections ? neovim
          && targetSelections.neovim.backend == "native"
          && targetSelections.neovim.adapter == "gruvbox-neovim"
        ) (import ../native/gruvbox/neovim.nix {
          inherit lib pkgs selected;
          transparent = targetSelections.neovim.nativeOptions.transparent or false;
        }))
      (lib.mkIf (
        targetSelections ? vim
        && targetSelections.vim.backend == "native"
        && targetSelections.vim.adapter == "gruvbox-vim"
      ) (import ../native/gruvbox/vim.nix {inherit lib pkgs selected;}))
    ])
    ++ lib.optional (themeBrokerPlatform == "homeManager") (lib.mkMerge [
      (lib.mkIf (
        targetSelections ? vscode
        && targetSelections.vscode.backend == "native"
        && targetSelections.vscode.adapter == "gruvbox-vscode"
      ) (import ../native/gruvbox/vscode.nix {inherit lib pkgs selected;}))
    ])
    ++ lib.optional (themeBrokerPlatform == "homeManager") (lib.mkMerge (map (
      target:
        lib.mkIf (
          targetSelections ? ${target}
          && targetSelections.${target}.backend == "native"
          && targetSelections.${target}.adapter == "gruvbox-${target}"
        ) (import ../native/gruvbox/chromium.nix {inherit lib pkgs selected target;})
    ) ["chromium" "brave"]))
    ++ lib.optional (themeBrokerPlatform == "homeManager") (lib.mkMerge (map (
      target:
        lib.mkIf (
          targetSelections ? ${target}
          && targetSelections.${target}.backend == "generated"
          && engineOf target == "chrome-theme"
        ) (import ../native/gruvbox/chromium.nix {
          inherit lib pkgs selected target;
          name = selected.formatted.base16Scheme.scheme;
          id = "dfohnijoepiancdeidnfelabpepkhmmc";
          pem = ../native/chromium-theme.pem;
          crxName = "theme-broker-browser-theme";
        })
    ) ["chromium" "brave"]))
    ++ lib.optionals (themeBrokerPlatform != "darwin") [
      (lib.mkIf (
        targetSelections ? cursors
        && targetSelections.cursors.backend == "native"
        && targetSelections.cursors.adapter == "catppuccin-cursors"
      ) (import ../native/catppuccin/cursors.nix {inherit config lib selected;}))
      (lib.mkIf (
          targetSelections ? cursors
          && targetSelections.cursors.backend == "native"
          && targetSelections.cursors.adapter == "gruvbox-cursors"
        ) (import ../native/gruvbox/cursors.nix {
          inherit lib pkgs selected;
          name = targetSelections.cursors.nativeOptions.name or null;
          platform = themeBrokerPlatform;
        }))
    ];
  generatedConfig = targets:
    lib.map (target: {
      stylix.targets.${target}.enable = lib.mkIf (
        targetSelections ? ${target}
        && targetSelections.${target}.backend == "generated"
        && builtins.elem themeBrokerPlatform (generatedRegistry.${target}.platforms or [])
      ) (lib.mkForce true);
    })
    targets;
  disabledGeneratedConfig = targets:
    lib.map (target: {
      stylix.targets.${target}.enable = lib.mkIf (
        targetSelections ? ${target}
        && targetSelections.${target}.backend == "native"
        && builtins.elem themeBrokerPlatform (generatedRegistry.${target}.platforms or [])
      ) (lib.mkForce false);
    })
    targets;
  cosmicConfig =
    if themeBrokerPlatform == "homeManager" && cosmicAvailable
    then
      import ../targets/cosmic-manager.nix {
        inherit cosmicLib lib selected;
        enabled = targetSelections ? cosmic && targetSelections.cosmic.backend == "generated";
      }
    else {};
  ghosttyConfig =
    if themeBrokerPlatform == "homeManager"
    then {
      programs.ghostty.settings.window-theme = lib.mkIf (
        targetSelections ? ghostty && targetSelections.ghostty.backend == "generated"
      ) "ghostty";
    }
    else {};
  opencodeConfig =
    if themeBrokerPlatform == "homeManager"
    then
      import ../targets/opencode-v2.nix {
        inherit config lib selected;
        enabled = targetSelections ? opencode && targetSelections.opencode.backend == "generated";
        managed = targetSelections ? opencode;
      }
    else {};
  environmentTheme = target:
    if themeBrokerPlatform == "homeManager"
    then
      import ../targets/${target}.nix {
        inherit lib options selected;
        enabled = targetSelections ? ${target} && targetSelections.${target}.backend == "generated";
      }
    else {};
in {
  imports = lib.optionals (themeBrokerPlatform == "homeManager") profileRendererModules;
  options.themeBroker = {
    enable = lib.mkEnableOption "theme broker";

    platform = lib.mkOption {
      type = lib.types.enum ["homeManager" "nixos" "darwin"];
      default = "homeManager";
      internal = true;
    };

    registry = {
      providers = lib.mkOption {
        type = lib.types.attrsOf lib.types.raw;
        default = themeBrokerProviders;
        description = "Palette providers registered with the broker.";
      };
      adapters = lib.mkOption {
        type = lib.types.listOf lib.types.raw;
        default = [];
        description = "Native target adapters registered with the broker.";
      };
      wallpapers = lib.mkOption {
        type = lib.types.attrsOf lib.types.raw;
        default = {};
        description = "Relative wallpaper collections keyed by provider ID.";
      };
    };

    selection = {
      provider = lib.mkOption {
        type = lib.types.str;
        default = "gruvbox";
        description = "Theme provider ID.";
      };
      variant = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Provider-defined variant ID; null uses the provider default.";
      };
      accent = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional provider accent.";
      };
      overrides = lib.mkOption {
        type = lib.types.attrs;
        default = {};
        description = "Named, semantic-role, and projection overrides.";
      };
    };

    manageStylixScheme = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether the broker owns the Stylix Base16 scheme.";
    };

    policy = {
      defaultBackend = lib.mkOption {
        type = lib.types.enum ["auto" "generated" "native"];
        default = "auto";
        description = "Backend used when a target requests auto.";
      };
      allowedNativeTiers = lib.mkOption {
        type = lib.types.listOf (lib.types.enum ["official" "canonical" "maintained" "community" "local"]);
        default = ["official" "canonical" "maintained" "local"];
        description = "Native artifact trust tiers accepted by the resolver.";
      };
      requireAccentFidelity = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Require native adapters to preserve the selected accent.";
      };
      requireOverrideFidelity = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Require native adapters to preserve requested color overrides.";
      };
      onUnsupported = lib.mkOption {
        type = lib.types.enum ["fallback" "warn" "error"];
        default = "fallback";
        description = "Action when a requested native capability is unsupported.";
      };
      preferNative = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Prefer an accepted native adapter over a generated target.";
      };
    };

    targets = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule ({name, ...}: let
        target = canonicalTarget name;
      in {
        options = {
          backend = lib.mkOption {
            type = lib.types.enum ["auto" "generated" "native"];
            default = "auto";
            description = "Requested backend for this managed target.";
          };
          managed = lib.mkOption {
            type = lib.types.bool;
            default = true;
            description = "Whether the broker owns this target's backend switches.";
          };
          nativeOptions = lib.mkOption {
            type = lib.types.addCheck lib.types.attrs (validNativeOptions target);
            default = {};
            description = "Validated adapter-specific options for this target.";
          };
        };
      }));
      default = {};
      description = "Targets whose generated/native backend is coordinated.";
    };

    selected = lib.mkOption {
      type = lib.types.nullOr lib.types.attrs;
      readOnly = true;
      description = "Resolved normalized theme.";
    };
    resolved = lib.mkOption {
      type = lib.types.attrsOf lib.types.attrs;
      readOnly = true;
      description = "Read-only backend resolution records.";
    };
    generatedTargets = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      readOnly = true;
      description = "Generated target IDs in the pinned compatibility registry, including broker compatibility engines.";
    };
    opencode.cliSettings = lib.mkOption {
      type = (pkgs.formats.json {}).type;
      default = {};
      description = "Mergeable OpenCode v2 CLI settings written to opencode/cli.json when the Home Manager OpenCode target uses the generated backend. Theme name and mode default to the broker selection.";
    };
  };

  config = lib.mkIf brokerEnabled (lib.mkMerge (
    [
      {
        themeBroker.selected = selected;
        themeBroker.resolved = targetSelections // {targets = targetSelections;};
        themeBroker.generatedTargets = generatedTargets;
        stylix.enable = lib.mkDefault true;
        stylix.base16Scheme = lib.mkIf manageStylixScheme (lib.mkDefault selected.formatted.base16Scheme);
        catppuccin.autoEnable = lib.mkForce false;
        assertions =
          [
            {
              assertion = adapterIdsUnique (themeBrokerBuiltinAdapters ++ customAdapters);
              message = "themeBroker: adapter IDs must be unique across the built-in registry, module adapters, and registry adapters";
            }
          ]
          ++ lib.optional manageStylixScheme {
            assertion = config.stylix.base16Scheme == selected.formatted.base16Scheme;
            message = "themeBroker: stylix.base16Scheme conflicts with the broker selection; remove the direct scheme or set themeBroker.manageStylixScheme = false.";
          };
      }
    ]
    ++ generatedConfig generatedConfigTargets
    ++ disabledGeneratedConfig generatedConfigTargets
    ++ nativeConfig
    ++ [cosmicConfig ghosttyConfig opencodeConfig (environmentTheme "t3code") (environmentTheme "canicode")]
  ));
}
