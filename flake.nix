{
  description = "Palette-neutral theme broker for Stylix and native adapters";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.tinted-schemes.follows = "tinted-schemes";
    };
    catppuccin = {
      url = "github:catppuccin/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    catppuccin-palette = {
      url = "github:catppuccin/palette";
      flake = false;
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rose-pine-palette = {
      url = "github:rose-pine/rose-pine-palette";
      flake = false;
    };
    tinted-schemes = {
      url = "github:tinted-theming/schemes";
      flake = false;
    };
  };

  outputs = inputs @ {
    flake-parts,
    nixpkgs,
    stylix,
    catppuccin,
    catppuccin-palette,
    home-manager,
    nix-darwin,
    rose-pine-palette,
    tinted-schemes,
    ...
  }: let
    lib = nixpkgs.lib;
    inputRevision = input: let
      sourceInfo = input.sourceInfo or null;
    in
      if input ? rev
      then input.rev
      else if input ? narHash
      then input.narHash
      else if input ? dirtyRev
      then input.dirtyRev
      else if builtins.isAttrs sourceInfo && sourceInfo ? rev
      then sourceInfo.rev
      else throw "themeBroker: input has no reproducible revision or narHash";
    catppuccinPaletteRevision = inputRevision catppuccin-palette;
    catppuccinNativeRevision = inputRevision catppuccin;
    rosePinePaletteRevision = inputRevision rose-pine-palette;
    tintedSchemesRevision = inputRevision tinted-schemes;
    themeBrokerLib = import ./lib {inherit (nixpkgs) lib;};
    adapterLib = import ./lib/adapter.nix {inherit (nixpkgs) lib;};
    catppuccinProvider = import ./providers/catppuccin {
      inherit (nixpkgs) lib;
      palette = catppuccin-palette;
      revision = catppuccinPaletteRevision;
    };
    gruvbox = import ./providers/gruvbox {inherit (nixpkgs) lib;};
    rosePine = import ./providers/rose-pine {
      inherit (nixpkgs) lib;
      revision = rosePinePaletteRevision;
    };
    blackbox = import ./providers/blackbox {inherit (nixpkgs) lib;};
    providers = {
      blackbox = blackbox;
      catppuccin = catppuccinProvider;
      inherit gruvbox;
      rose-pine = rosePine;
    };
    catppuccinManifest = let
      manifest = import ./native/catppuccin/manifest.nix;
    in
      manifest
      // {
        source = manifest.source // {revision = catppuccinNativeRevision;};
      };
    catppuccinAdapters = import ./native/catppuccin/default.nix {manifest = catppuccinManifest;};
    rawAdapters =
      catppuccinAdapters
      ++ [
        {
          schema = "theme-broker.adapter/v1";
          id = "gruvbox-vim";
          provider = "gruvbox";
          target = "vim";
          platforms = ["homeManager"];
          priority = 100;
          autoSafe = true;
          provenance = {
            tier = "canonical";
            repository = "https://github.com/morhetz/gruvbox";
            revision = "5d15b2765f59754d7ac263c88a0f6e3e58124951";
            license = "MIT";
          };
          capabilities = {
            variants = "all";
            accent = "none";
            namedOverrides = false;
            roleOverrides = false;
            transparency = false;
            nativeOptions = [];
          };
          class = "complex";
          rendererKind = "gruvbox-vim";
        }
        {
          schema = "theme-broker.adapter/v1";
          id = "gruvbox-neovim";
          provider = "gruvbox";
          target = "neovim";
          platforms = ["homeManager"];
          priority = 100;
          autoSafe = true;
          provenance = {
            tier = "maintained";
            repository = "https://github.com/ellisonleao/gruvbox.nvim";
            revision = "154eb5ff5b96d0641307113fa385eaf0d36d9796";
            license = "MIT";
          };
          capabilities = {
            variants = "all";
            accent = "none";
            namedOverrides = false;
            roleOverrides = false;
            transparency = true;
            nativeOptions = ["transparent"];
          };
          class = "complex";
          rendererKind = "gruvbox-neovim";
        }
        {
          schema = "theme-broker.adapter/v1";
          id = "gruvbox-vscode";
          provider = "gruvbox";
          target = "vscode";
          platforms = ["homeManager"];
          priority = 100;
          autoSafe = false;
          provenance = {
            tier = "maintained";
            repository = "https://github.com/jdinhify/vscode-theme-gruvbox";
            revision = "ca3b8ad203e84a884ca33fb84b5795cf43032709";
            license = "MIT";
          };
          capabilities = {
            variants = "all";
            accent = "none";
            namedOverrides = false;
            roleOverrides = false;
            transparency = false;
            nativeOptions = [];
          };
          class = "complex";
          rendererKind = "gruvbox-vscode";
        }
        {
          schema = "theme-broker.adapter/v1";
          id = "gruvbox-chromium";
          provider = "gruvbox";
          target = "chromium";
          platforms = ["homeManager"];
          priority = 100;
          autoSafe = true;
          provenance = {
            tier = "canonical";
            repository = "https://github.com/morhetz/gruvbox";
            revision = "5d15b2765f59754d7ac263c88a0f6e3e58124951";
            license = "MIT";
          };
          capabilities = {
            variants = ["dark-hard"];
            accent = "none";
            namedOverrides = true;
            roleOverrides = true;
            transparency = false;
            nativeOptions = [];
          };
          class = "complex";
          rendererKind = "gruvbox-browser";
        }
        {
          schema = "theme-broker.adapter/v1";
          id = "gruvbox-brave";
          provider = "gruvbox";
          target = "brave";
          platforms = ["homeManager"];
          priority = 100;
          autoSafe = true;
          provenance = {
            tier = "canonical";
            repository = "https://github.com/morhetz/gruvbox";
            revision = "5d15b2765f59754d7ac263c88a0f6e3e58124951";
            license = "MIT";
          };
          capabilities = {
            variants = ["dark-hard"];
            accent = "none";
            namedOverrides = true;
            roleOverrides = true;
            transparency = false;
            nativeOptions = [];
          };
          class = "complex";
          rendererKind = "gruvbox-browser";
        }
        {
          schema = "theme-broker.adapter/v1";
          id = "gruvbox-cursors";
          provider = "gruvbox";
          target = "cursors";
          platforms = ["homeManager" "nixos"];
          priority = 100;
          autoSafe = true;
          provenance = {
            tier = "maintained";
            repository = "https://github.com/ful1e5/Bibata_Cursor";
            revision = "v2.0.7";
            license = "GPL-3.0-only";
          };
          capabilities = {
            variants = "all";
            accent = "none";
            namedOverrides = false;
            roleOverrides = false;
            transparency = false;
            nativeOptions = ["name"];
          };
          class = "complex";
          rendererKind = "gruvbox-cursors";
        }
      ];
    adapters = map adapterLib.mkBuiltinAdapter rawAdapters;
    publicThemeBrokerLib =
      themeBrokerLib
      // {
        hasAdapter = {
          provider,
          variant,
          target,
          platform,
          allowedTiers ? builtins.attrNames adapterLib.tierRank,
        }:
          lib.any (
            adapter:
              (adapter.autoSafe or false)
              && adapterLib.adapterMatches {
                inherit adapter platform allowedTiers;
                providerId = provider;
                variantId = variant;
                targetId = adapterLib.canonicalTarget target;
              }
          )
          adapters;
        resolveBackend = args: let
          suppliedAdapters = args.adapters or [];
          suppliedTrusted = args.trustedAdapters or [];
          # Only descriptors structurally identical to an exported built-in enter
          # the trusted channel; anything else, from either argument, is a custom
          # adapter and goes through custom validation.
          isBuiltin = adapter: lib.any (builtin: adapter == builtin) adapters;
          supplied = suppliedTrusted ++ suppliedAdapters;
          builtinAdapters = lib.filter isBuiltin supplied;
          customAdapters = lib.filter (adapter: !isBuiltin adapter) supplied;
          reservedIds = map (adapter: adapter.id) adapters;
          customIds = map (adapter: adapter.id or "<missing>") customAdapters;
          uniqueCustomIds = lib.unique customIds;
          collision =
            lib.findFirst (id: builtins.elem id reservedIds) null customIds;
        in
          if builtins.length uniqueCustomIds != builtins.length customIds
          then throw "themeBroker: duplicate adapter ID; built-in and custom adapter IDs must be unique"
          else if collision != null
          then throw "themeBroker: adapter ID `${collision}` is reserved for a built-in adapter; choose a different ID"
          else
            themeBrokerLib.resolveBackend (args
              // {
                adapters = customAdapters;
                trustedAdapters = builtinAdapters;
              });
      };
    syntheticProvider = lib.recursiveUpdate gruvbox {
      id = "synthetic";
      name = "Synthetic";
      description = "First-slice resolver fixture";
      defaults.variant = "dark-hard";
      variants = {"dark-hard" = gruvbox.variants.dark-hard;};
    };
    syntheticAdapter = themeBrokerLib.mkAdapter {
      schema = "theme-broker.adapter/v1";
      id = "synthetic-alacritty";
      provider = "synthetic";
      target = "alacritty";
      platforms = ["homeManager"];
      priority = 1;
      autoSafe = true;
      provenance = {
        tier = "local";
        repository = "https://example.invalid/theme-broker-fixture";
        revision = "fixture";
        license = "MIT";
      };
      capabilities = {
        variants = "all";
        accent = "none";
        namedOverrides = false;
        roleOverrides = false;
        transparency = false;
        nativeOptions = [];
      };
    };
    platformModules = {
      homeManager = ./modules/home-manager.nix;
      nixos = ./modules/nixos.nix;
      darwin = ./modules/darwin.nix;
    };
    brokerModule = platform: {
      imports = [
        (import platformModules.${platform} {
          themeBrokerProviders = providers;
          themeBrokerAdapters = [];
          themeBrokerBuiltinAdapters = adapters;
        })
      ];
    };
  in
    flake-parts.lib.mkFlake {inherit inputs;} {
      # nixpkgs 26.11 dropped x86_64-darwin; keep the darwin module portable
      # while avoiding an impossible package-system evaluation at this pin.
      systems = ["x86_64-linux" "aarch64-linux" "aarch64-darwin"];

      flake = {
        lib = publicThemeBrokerLib // {inherit providers adapters;};
        homeModules.default = {
          imports = [
            stylix.homeModules.stylix
            catppuccin.homeModules.default
            (brokerModule "homeManager")
          ];
        };
        nixosModules.default = {
          imports = [
            stylix.nixosModules.stylix
            catppuccin.nixosModules.default
            (brokerModule "nixos")
          ];
        };
        darwinModules.default = {
          imports = [
            stylix.darwinModules.stylix
            catppuccin.darwinModules.catppuccin
            (brokerModule "darwin")
          ];
        };
      };

      perSystem = {
        pkgs,
        system,
        ...
      }: let
        darkHard = themeBrokerLib.resolveSelection {
          inherit providers;
          selection = {
            provider = "gruvbox";
            variant = "dark-hard";
            accent = null;
          };
        };
        lightHard = themeBrokerLib.resolveSelection {
          inherit providers;
          selection = {
            provider = "gruvbox";
            variant = "light-hard";
            accent = null;
          };
        };
        namedOverride = themeBrokerLib.resolveSelection {
          inherit providers;
          selection = {
            provider = "gruvbox";
            variant = "dark-hard";
            accent = null;
            overrides.named.background = "#000000";
          };
        };
        nativeResolution = themeBrokerLib.resolveBackend {
          providerId = "gruvbox";
          variantId = "dark-hard";
          selection = {
            backend = "auto";
            accent = null;
            overrides = {};
          };
          targetId = "neovim";
          platform = "homeManager";
          trustedAdapters = adapters;
          policy = {
            allowedNativeTiers = ["official" "canonical" "maintained" "local"];
            requireAccentFidelity = false;
            requireOverrideFidelity = true;
            preferNative = true;
          };
        };
        syntheticGenerated = themeBrokerLib.resolveBackend {
          providerId = "synthetic";
          variantId = "dark-hard";
          selection = {
            backend = "generated";
            accent = null;
            overrides = {};
          };
          targetId = "alacritty";
          platform = "homeManager";
          adapters = [syntheticAdapter];
          policy = {
            allowedNativeTiers = ["local"];
            requireAccentFidelity = false;
            requireOverrideFidelity = true;
            preferNative = true;
          };
        };
        syntheticNative = themeBrokerLib.resolveBackend {
          providerId = "synthetic";
          variantId = "dark-hard";
          selection = {
            backend = "auto";
            accent = null;
            overrides = {};
          };
          targetId = "alacritty";
          platform = "homeManager";
          adapters = [syntheticAdapter];
          generatedAvailable = true;
          policy = {
            allowedNativeTiers = ["local"];
            requireAccentFidelity = false;
            requireOverrideFidelity = true;
            preferNative = true;
          };
        };
        provenancePrecedence = let
          withRev = {
            rev = "rev";
            narHash = "hash";
            dirtyRev = "dirty";
            sourceInfo = {rev = "info";};
          };
          withNarHash = {
            narHash = "hash";
            dirtyRev = "dirty";
          };
          withSourceInfo = {sourceInfo = {rev = "info";};};
        in
          inputRevision withRev
          == "rev"
          && inputRevision withNarHash == "hash"
          && inputRevision withSourceInfo == "info";
        evaluationTests = [
          (import ./tests/eval/color.nix {inherit lib;})
          (import ./tests/eval/selection.nix {inherit lib providers;})
          (import ./tests/eval/blackbox.nix {inherit lib providers adapters;})
          (import ./tests/eval/public-lib.nix {
            inherit lib providers adapters;
            publicLib = publicThemeBrokerLib;
          })
          (import ./tests/eval/adapter.nix {inherit lib;})
          (import ./tests/eval/generated-targets.nix {inherit lib;})
          (import ./tests/eval/opencode-v2.nix {inherit lib providers;})
          (import ./tests/eval/web.nix {
            inherit lib providers;
            publicLib = publicThemeBrokerLib;
          })
          (import ./tests/resolver/table.nix {inherit lib;})
          (import ./tests/eval/module.nix {inherit lib pkgs providers adapters;})
          (import ./tests/eval/platforms.nix {inherit lib pkgs providers adapters;})
          (import ./tests/eval/examples.nix {
            inherit lib pkgs providers adapters;
            themeLib = themeBrokerLib;
          })
          (import ./tests/eval/real-platforms.nix {
            inherit nixpkgs stylix catppuccin providers adapters;
            homeManager = home-manager;
            nixDarwin = nix-darwin;
          })
          (import ./tests/eval/catppuccin-manifest.nix {inherit lib;})
          (import ./tests/home/opencode-v2.nix {
            inherit pkgs stylix catppuccin providers adapters;
            homeManager = home-manager;
          })
          (import ./tests/home/t3code.nix {
            inherit pkgs stylix catppuccin providers adapters;
            homeManager = home-manager;
          })
          (import ./tests/home/canicode.nix {
            inherit pkgs stylix catppuccin providers adapters;
            homeManager = home-manager;
          })
          (import ./tests/golden/check.nix {
            inherit lib providers;
            tintedRevision = tintedSchemesRevision;
          })
          provenancePrecedence
        ];
        invalidProvider = builtins.tryEval (themeBrokerLib.mkProvider (import ./tests/fixtures/provider-invalid.nix {inherit lib;}));
        providerConformance =
          lib.mapAttrsToList (
            _: provider:
              (import ./tests/providers/harness.nix {inherit lib;} provider).valid
          )
          providers;
        supportMatrix = themeBrokerLib.supportMatrix {inherit providers adapters;};
        resolveBase16 = provider: variant: accent: let
          selected = themeBrokerLib.resolveSelection {
            inherit providers;
            selection = {
              inherit provider variant accent;
            };
          };
        in
          lib.mapAttrs (_: color: color.withHashtag) selected.base16;
        tintedBase16 = pkgs.writeText "theme-broker-tinted-base16.json" (builtins.toJSON {
          catppuccin = lib.mapAttrs (variant: _: resolveBase16 "catppuccin" variant "mauve") catppuccinProvider.variants;
          gruvbox = lib.mapAttrs (variant: _: resolveBase16 "gruvbox" variant null) gruvbox.variants;
          rose-pine = lib.mapAttrs (variant: _: resolveBase16 "rose-pine" variant "rose") rosePine.variants;
        });
        providerSchemaInputs = lib.mapAttrsToList (id: provider: pkgs.writeText "theme-broker-provider-${id}.json" (builtins.toJSON provider)) providers;
        adapterSchemaInputs = lib.imap0 (index: adapter: pkgs.writeText "theme-broker-adapter-${toString index}.json" (builtins.toJSON adapter)) adapters;
        wallpaperSchemaInput = pkgs.writeText "theme-broker-wallpapers.json" (builtins.toJSON {});
        wallpaperCatalogSchemaInput = pkgs.writeText "theme-broker-wallpaper-catalog.json" (builtins.toJSON {
          schema = "theme-broker.wallpapers/v1";
          providers.gruvbox = {
            variants = ["dark"];
            default = "gruvbox/a.png";
            paths = ["gruvbox/a.png"];
          };
        });
        normalizedThemeSchemaInputs = map (selected: pkgs.writeText "theme-broker-normalized-theme-${selected.provider}-${selected.variant}.json" (builtins.toJSON selected)) [
          darkHard
          (themeBrokerLib.resolveSelection {
            inherit providers;
            selection = {
              provider = "blackbox";
              variant = "light";
              accent = null;
            };
          })
        ];
        opencodeThemeInputs = let
          render = import ./lib/renderers/opencode-v2.nix {inherit lib;};
          variantSelections =
            lib.concatMap (provider:
              lib.concatMap (variant:
                [{inherit provider variant;}]
                ++ map (accent: {inherit provider variant accent;})
                (builtins.attrNames (providers.${provider}.variants.${variant}.accents or {})))
              (builtins.attrNames providers.${provider}.variants))
            (builtins.attrNames providers);
          overrideSelections = lib.concatMap (variant:
            map (overrides: {
              provider = "gruvbox";
              inherit variant overrides;
            }) [
              {named.bright_green = "#12ab34";}
              {
                roles.ui.accent = "#123456";
                roles.ui.background = "#010203";
                roles.syntax.keyword = "#abcdef";
              }
              {
                named.bright_green = "#12ab34";
                roles.ui.accent = "#123456";
                roles.ui.background = "#010203";
                roles.syntax.keyword = "#abcdef";
              }
            ]) ["dark-hard" "light-soft"];
        in
          lib.imap0 (index: selection:
            pkgs.writeText "opencode-${selection.provider}-${selection.variant}-${toString index}.json" (builtins.toJSON (render (themeBrokerLib.resolveSelection {
              inherit providers selection;
            })))) (variantSelections ++ overrideSelections);
        webBlackbox = {
          inherit providers;
          light = {
            provider = "blackbox";
            variant = "light";
            accent = "blue";
          };
          dark = {
            provider = "blackbox";
            variant = "dark";
            accent = "blue";
          };
        };
        # The paired Honey output reuses the existing light snapshot.
        webBlackboxHoney =
          webBlackbox
          // {
            dark = {
              provider = "blackbox";
              variant = "honey";
              accent = null;
            };
          };
        # theme.css + theme.json for the Blackbox light/dark pair; the Rust
        # crate embeds a committed copy (`crates/theme-broker/generated`).
        webThemeBlackbox =
          pkgs.runCommand "web-theme-blackbox" {
            nativeBuildInputs = [pkgs.jq];
            css = themeBrokerLib.web.css webBlackbox;
            json = themeBrokerLib.web.json webBlackbox;
            passAsFile = ["css" "json"];
          } ''
            mkdir "$out"
            cp "$cssPath" "$out/theme.css"
            jq -S . "$jsonPath" > "$out/theme.json"
          '';
        # Same renderer, paired with Honey dark; snapshotted under `generated/honey`.
        webThemeBlackboxHoney =
          pkgs.runCommand "web-theme-blackbox-honey" {
            nativeBuildInputs = [pkgs.jq];
            css = themeBrokerLib.web.css webBlackboxHoney;
            json = themeBrokerLib.web.json webBlackboxHoney;
            passAsFile = ["css" "json"];
          } ''
            mkdir "$out"
            cp "$cssPath" "$out/theme.css"
            jq -S . "$jsonPath" > "$out/theme.json"
          '';
        webGruvboxCss = pkgs.writeText "web-gruvbox.css" (themeBrokerLib.web.css {
          inherit providers;
          light = {
            provider = "gruvbox";
            variant = "light-hard";
            accent = null;
          };
          dark = {
            provider = "gruvbox";
            variant = "dark-hard";
            accent = null;
          };
        });
        themeBrokerCrateSrc = lib.fileset.toSource {
          root = ./.;
          fileset = lib.fileset.unions [./Cargo.toml ./Cargo.lock ./crates];
        };
        blackboxHome = import ./tests/home/blackbox.nix {
          inherit pkgs providers adapters;
          homeManager = home-manager;
          inherit stylix catppuccin;
        };
        browserThemeExtension =
          builtins.head
          (import ./native/gruvbox/chromium.nix {
            inherit lib pkgs;
            selected = darkHard;
            target = "chromium";
          }).programs.chromium.extensions.content;
      in {
        formatter = pkgs.alejandra;
        devShells.default = pkgs.mkShell {packages = [pkgs.alejandra pkgs.python3];};
        packages = {
          web-theme-blackbox = webThemeBlackbox;
          web-theme-blackbox-honey = webThemeBlackboxHoney;
          support-matrix-json = pkgs.writeText "theme-broker-support-matrix.json" supportMatrix.json;
          support-matrix-markdown = pkgs.writeText "theme-broker-support-matrix.md" supportMatrix.markdown;
          provider-schema = pkgs.writeText "theme-broker-provider.schema.json" (builtins.readFile ./schema/provider.schema.json);
          normalized-theme-schema = pkgs.writeText "theme-broker-normalized-theme.schema.json" (builtins.readFile ./schema/normalized-theme.schema.json);
          adapter-schema = pkgs.writeText "theme-broker-adapter.schema.json" (builtins.readFile ./schema/adapter.schema.json);
          wallpaper-catalog-schema = pkgs.writeText "theme-broker-wallpaper-catalog.schema.json" (builtins.readFile ./schema/wallpaper-catalog.schema.json);
        };
        checks = {
          opencode-v2-themes =
            pkgs.runCommand "theme-broker-opencode-v2-themes" {
              nativeBuildInputs = [pkgs.check-jsonschema];
            } ''
              check-jsonschema --check-metaschema ${./tests/fixtures/opencode-v2-theme.schema.json}
              check-jsonschema --schemafile ${./tests/fixtures/opencode-v2-theme.schema.json} ${lib.escapeShellArgs (map toString opencodeThemeInputs)}
              touch "$out"
            '';
          # Gruvbox has no figure roles: golden for the chrome-only renderer path.
          web-golden = pkgs.runCommand "theme-broker-web-golden" {} ''
            diff -u ${./tests/golden/web-gruvbox.css} ${webGruvboxCss}
            touch "$out"
          '';
          # The committed Rust snapshot must equal the renderer output.
          theme-broker-snapshot = pkgs.runCommand "theme-broker-snapshot" {} ''
            diff -u ${./crates/theme-broker/generated/theme.css} ${webThemeBlackbox}/theme.css
            diff -u ${./crates/theme-broker/generated/theme.json} ${webThemeBlackbox}/theme.json
            touch "$out"
          '';
          theme-broker-snapshot-honey = pkgs.runCommand "theme-broker-snapshot-honey" {} ''
            diff -u ${./crates/theme-broker/generated/honey/theme.css} ${webThemeBlackboxHoney}/theme.css
            diff -u ${./crates/theme-broker/generated/honey/theme.json} ${webThemeBlackboxHoney}/theme.json
            touch "$out"
          '';
          theme-broker-crate = pkgs.rustPlatform.buildRustPackage {
            pname = "theme-broker";
            version = "0.1.0";
            src = themeBrokerCrateSrc;
            cargoLock.lockFile = ./Cargo.lock;
            buildAndTestSubdir = "crates/theme-broker";
            doCheck = true;
          };
          gruvbox-dark-hard = pkgs.runCommand "theme-broker-gruvbox-dark-hard" {} ''
            test ${pkgs.lib.escapeShellArg darkHard.base16.base00.withHashtag} = '#1d2021'
            test ${pkgs.lib.escapeShellArg darkHard.roles.ui.background.withHashtag} = '#1d2021'
            touch "$out"
          '';
          blackbox-dark = let
            blackboxSelected = themeBrokerLib.resolveSelection {
              inherit providers;
              selection = {
                provider = "blackbox";
                variant = "dark";
                accent = null;
              };
            };
            checks = [
              (blackboxSelected.roles.ui.background.withHashtag == "#000000")
              (blackboxSelected.base16.base00.withHashtag == "#000000")
              (blackboxSelected.ansi.bright.black.withHashtag == "#928374")
              (blackboxSelected.roles.syntax.comment.withHashtag == "#928374")
              (blackboxSelected.ansi.normal.blue.withHashtag == "#458588")
              (blackboxSelected.ansi.bright.blue.withHashtag == "#83a598")
              (blackboxSelected.ansi.bright.cyan.withHashtag == "#8ec07c")
              (blackboxSelected.ansi.normal.magenta.withHashtag == "#b16286")
              (blackboxSelected.base24 == null)
            ];
          in
            pkgs.runCommand "theme-broker-blackbox-dark" {} ''
              test ${
                if builtins.all (value: value) checks
                then "true"
                else "false"
              } = true
              touch "$out"
            '';
          blackbox-home-manager = let
            cfg = blackboxHome.home.config;
            resolved =
              cfg.themeBroker.selected.provider
              == "blackbox"
              && cfg.themeBroker.selected.variant == "dark"
              && cfg.stylix.base16Scheme.base00 == "#000000"
              && cfg.themeBroker.resolved.targets.kitty.backend == "generated"
              && cfg.themeBroker.resolved.targets.kitty.adapter == null
              && cfg.themeBroker.resolved.targets.helix.backend == "generated"
              && cfg.themeBroker.resolved.targets.helix.adapter == null
              && cfg.stylix.targets.kitty.enable
              && cfg.stylix.targets.helix.enable
              && cfg.programs.helix.settings.theme == "stylix";
          in
            pkgs.runCommand "theme-broker-blackbox-home-manager" {} ''
              test ${
                if resolved
                then "true"
                else "false"
              } = true
              # Generated kitty theme: the true-black canvas reaches the file.
              grep -F -x 'background #000000' ${blackboxHome.kittyTheme}
              grep -F -x 'color0 #000000' ${blackboxHome.kittyTheme}
              grep -F -x 'foreground #ebdbb2' ${blackboxHome.kittyTheme}
              # Generated helix theme: Base16 keeps base00 at true black.
              grep -F 'base00 = "#000000"' ${blackboxHome.helixTheme}
              grep -F '"ui.background" = { bg = "base00" }' ${blackboxHome.helixTheme}
              touch "$out"
            '';
          gruvbox-browser-theme = pkgs.runCommand "theme-broker-gruvbox-browser-theme" {nativeBuildInputs = [pkgs.go-crx3 pkgs.jq];} ''
            mkdir unpacked
            crx3 unpack --disable-subdir --outfile unpacked ${browserThemeExtension.crxPath}
            test "$(crx3 id ${browserThemeExtension.crxPath})" = ${browserThemeExtension.id}
            jq -e '
              .manifest_version == 3
              and .version == "${browserThemeExtension.version}"
              and (.permissions? == null)
              and (.background? == null)
              and (.content_scripts? == null)
              and (.update_url? == null)
              and (.theme.images? == null)
              and (.theme.colors | length == 24)
              and .theme.colors.frame == [29, 32, 33]
              and .theme.colors.toolbar == [60, 56, 54]
              and .theme.colors.omnibox_text == [235, 219, 178]
              and .theme.colors.ntp_link == [131, 165, 152]
            ' unpacked/manifest.json
            touch "$out"
          '';
          blackbox-browser-theme = let
            extension = blackboxHome.chromiumExtension;
          in
            pkgs.runCommand "theme-broker-blackbox-browser-theme" {nativeBuildInputs = [pkgs.go-crx3 pkgs.jq];} ''
              mkdir unpacked
              crx3 unpack --disable-subdir --outfile unpacked ${extension.crxPath}
              test "$(crx3 id ${extension.crxPath})" = ${extension.id}
              test ${extension.id} != lmfonlemcgahfkfdalcnjgjibaiinhna
              jq -e '
                .name == "Blackbox Dark"
                and .theme.colors.frame == [0, 0, 0]
                and .theme.colors.ntp_background == [0, 0, 0]
                and .theme.colors.toolbar == [26, 26, 26]
                and .theme.colors.omnibox_text == [235, 219, 178]
              ' unpacked/manifest.json
              touch "$out"
            '';
          provider-shape = pkgs.runCommand "theme-broker-provider-shape" {} ''
            test ${toString (builtins.length (builtins.attrNames gruvbox.variants))} = 6
            test ${toString (builtins.length (builtins.attrNames catppuccinProvider.variants))} = 4
            test ${toString (builtins.length (builtins.attrNames catppuccinProvider.variants.mocha.accents))} = 14
            test ${toString (builtins.length (builtins.attrNames rosePine.variants))} = 3
            test ${toString (builtins.length (builtins.attrNames rosePine.variants.main.accents))} = 6
            test ${toString (builtins.length (builtins.attrNames blackbox.variants))} = 5
            test ${toString (builtins.length (builtins.attrNames blackbox.variants.honey.accents))} = 0
            test ${toString (builtins.length (builtins.attrNames blackbox.variants.dark.accents))} = 2
            test ${
              toString (
                builtins.length (
                  builtins.attrNames (builtins.fromJSON (builtins.readFile ./providers/blackbox/palette.json)).named
                )
              )
            } = 24
            touch "$out"
          '';
          named-override-propagation = pkgs.runCommand "theme-broker-named-override-propagation" {} ''
            test ${pkgs.lib.escapeShellArg namedOverride.roles.ui.background.withHashtag} = '#000000'
            test ${pkgs.lib.escapeShellArg namedOverride.base16.base00.withHashtag} = '#000000'
            touch "$out"
          '';
          resolver-native = pkgs.runCommand "theme-broker-resolver-native" {} ''
            test ${pkgs.lib.escapeShellArg nativeResolution.backend} = native
            test ${pkgs.lib.escapeShellArg nativeResolution.adapter} = gruvbox-neovim
            touch "$out"
          '';
          resolver-synthetic-slice = pkgs.runCommand "theme-broker-resolver-synthetic-slice" {} ''
            test ${pkgs.lib.escapeShellArg syntheticGenerated.backend} = generated
            test ${pkgs.lib.escapeShellArg syntheticNative.backend} = native
            test ${pkgs.lib.escapeShellArg syntheticNative.adapter} = synthetic-alacritty
            touch "$out"
          '';
          evaluation = pkgs.runCommand "theme-broker-evaluation-tests" {} ''
            test ${
              if builtins.all (value: value) evaluationTests && !invalidProvider.success
              then "true"
              else "false"
            } = true
            test ${
              if builtins.all (value: value) providerConformance
              then "true"
              else "false"
            } = true
            touch "$out"
          '';
          cosmic-target-shape = let
            cosmicLib = {
              cosmic.mkRON = kind: value:
                if kind == "enum" && builtins.isAttrs value
                then {
                  __type = kind;
                  inherit (value) value variant;
                }
                else {
                  __type = kind;
                  inherit value;
                };
            };
            forcedValue = value:
              if value ? content
              then forcedValue value.content
              else value;
            cosmic = import ./targets/cosmic-manager.nix {
              inherit cosmicLib lib;
              selected = darkHard;
            };
            light = import ./targets/cosmic-manager.nix {
              inherit cosmicLib lib;
              selected = lightHard;
            };
          in
            pkgs.runCommand "theme-broker-cosmic-target-shape" {} ''
              test ${
                if cosmic.wayland.desktopManager.cosmic.content.appearance.theme.mode == "dark"
                then "true"
                else "false"
              } = true
              test ${
                let
                  theme = cosmic.wayland.desktopManager.cosmic.content.configFile."com.system76.CosmicTheme.Dark";
                in
                  if theme.version == 2 && theme.entries.frosted_maximized_apps == false
                  then "true"
                  else "false"
              } = true
              test ${
                if
                  builtins.length cosmic.wayland.desktopManager.cosmic.content.appearance.theme.dark.palette.value
                  == 1
                  && builtins.isAttrs (builtins.head cosmic.wayland.desktopManager.cosmic.content.appearance.theme.dark.palette.value)
                  && !(builtins.head cosmic.wayland.desktopManager.cosmic.content.appearance.theme.dark.palette.value) ? __type
                then "true"
                else "false"
              } = true
              test ${
                let
                  palette = builtins.head cosmic.wayland.desktopManager.cosmic.content.appearance.theme.dark.palette.value;
                in
                  if palette.blue.red.__type == "raw" && builtins.isString palette.blue.red.value
                  then "true"
                  else "false"
              } = true
              test ${
                if cosmic.wayland.desktopManager.cosmic.content.appearance.toolkit.apply_theme_global
                then "true"
                else "false"
              } = true
              test ${
                if forcedValue cosmic.stylix.targets.gtk.enable == false
                then "true"
                else "false"
              } = true
              test ${
                if
                  !(cosmic ? home)
                  && !(cosmic.wayland.desktopManager.cosmic.content ? wallpapers)
                  && !(cosmic.wayland.desktopManager.cosmic.content.appearance.toolkit ? icon_theme)
                  && !(builtins.all (assertion: assertion.assertion) light.assertions.content)
                then "true"
                else "false"
              } = true
              touch "$out"
            '';
          support-matrix = pkgs.runCommand "theme-broker-support-matrix" {} ''
            test ${pkgs.lib.escapeShellArg (toString (builtins.length supportMatrix.matrix.providers))} = 4
            test ${pkgs.lib.escapeShellArg (toString (builtins.length supportMatrix.matrix.adapters))} -ge 3
            test ${
              if builtins.all (adapter: adapter.status == "supported") supportMatrix.matrix.adapters
              then "true"
              else "false"
            } = true
            touch "$out"
          '';
          schema-validation =
            pkgs.runCommand "theme-broker-schema-validation" {
              nativeBuildInputs = [pkgs.check-jsonschema];
            } ''
              check-jsonschema --check-metaschema ${./schema}/*.schema.json
              check-jsonschema --schemafile ${./schema/provider.schema.json} ${lib.concatStringsSep " " providerSchemaInputs}
              check-jsonschema --schemafile ${./schema/adapter.schema.json} ${lib.concatStringsSep " " adapterSchemaInputs}
              if check-jsonschema --schemafile ${./schema/adapter.schema.json} ${./tests/fixtures/adapter-invalid-renderer-owner.json}; then
                echo "expected renderer ownership fixture to fail schema validation" >&2
                exit 1
              fi
              if check-jsonschema --schemafile ${./schema/adapter.schema.json} ${./tests/fixtures/adapter-invalid-simple-renderer.json}; then
                echo "expected simple renderer fixture to fail schema validation" >&2
                exit 1
              fi
              check-jsonschema --schemafile ${./schema/wallpaper-catalog.schema.json} ${wallpaperSchemaInput} ${wallpaperCatalogSchemaInput}
              check-jsonschema --schemafile ${./schema/normalized-theme.schema.json} ${lib.concatStringsSep " " normalizedThemeSchemaInputs}
              test ${pkgs.lib.escapeShellArg catppuccinNativeRevision} = ${pkgs.lib.escapeShellArg catppuccinManifest.source.revision}
              test ${pkgs.lib.escapeShellArg catppuccinPaletteRevision} = ${pkgs.lib.escapeShellArg catppuccinProvider.provenance.revision}
              test ${pkgs.lib.escapeShellArg rosePinePaletteRevision} = ${pkgs.lib.escapeShellArg rosePine.provenance.revision}
              test ${pkgs.lib.escapeShellArg rosePinePaletteRevision} = ${pkgs.lib.escapeShellArg (builtins.fromJSON (builtins.readFile ./providers/rose-pine/palette.json)).source.revision}
              touch "$out"
            '';
          catppuccin-target-inventory = pkgs.runCommand "theme-broker-catppuccin-target-inventory" {} ''
            test ${toString (builtins.length (builtins.attrNames catppuccinManifest.targets))} -ge 80
            touch "$out"
          '';
          vscode-adapter = let
            colorTheme = pkgs.vscode-extensions.jdinhlife.gruvbox;
            iconTheme = import ./native/gruvbox/vscode-icons.nix {inherit lib pkgs;};
          in
            pkgs.runCommand "theme-broker-vscode-adapter" {} ''
              test -f ${colorTheme}/share/vscode/extensions/jdinhlife.gruvbox/package.json
              test -f ${iconTheme}/share/vscode/extensions/navernoedenis.gruvbox-material-icons/package.json
              touch "$out"
            '';
          catppuccin-manifest =
            pkgs.runCommand "theme-broker-catppuccin-manifest" {
              nativeBuildInputs = [pkgs.python3];
            } ''
              python3 ${./native/catppuccin/generate-manifest.py} ${catppuccin.outPath} --output generated.nix
              diff -u ${./native/catppuccin/manifest.nix} generated.nix
              touch "$out"
            '';
          catppuccin-palette =
            pkgs.runCommand "theme-broker-catppuccin-palette" {
              nativeBuildInputs = [pkgs.python3];
            } ''
              python3 ${./providers/catppuccin/update.py} ${catppuccin-palette}
              touch "$out"
            '';
          rose-pine-palette =
            pkgs.runCommand "theme-broker-rose-pine-palette" {
              nativeBuildInputs = [pkgs.python3];
            } ''
              python3 ${./providers/rose-pine/update.py} ${rose-pine-palette} --snapshot ${./providers/rose-pine/palette.json}
              touch "$out"
            '';
          tinted-base16 =
            pkgs.runCommand "theme-broker-tinted-base16" {
              nativeBuildInputs = [pkgs.python3];
            } ''
              python3 ${./scripts/check-tinted.py} --source ${tinted-schemes} --actual ${tintedBase16}
              touch "$out"
            '';
          support-matrix-stale = pkgs.runCommand "theme-broker-support-matrix-stale" {} ''
            printf '%s' ${pkgs.lib.escapeShellArg supportMatrix.markdown} > generated.md
            diff -u ${./docs/support-matrix.md} generated.md
            touch "$out"
          '';
          update-scripts =
            pkgs.runCommand "theme-broker-update-scripts" {
              nativeBuildInputs = [pkgs.python3];
            } ''
              python3 -c 'import ast, pathlib; [ast.parse(path.read_text()) for path in pathlib.Path("${./scripts}").glob("*.py")]'
              python3 ${./tests/test-golden-refresh.py} ${./.}
              touch "$out"
            '';
          no-ifd = pkgs.runCommand "theme-broker-no-ifd" {} ''
            if ${pkgs.ripgrep}/bin/rg -n 'import-from-derivation|builtins\\.derivation' ${./lib} ${./modules} ${./native} ${./providers}; then
              echo "theme-broker: import-from-derivation pattern found" >&2
              exit 1
            fi
            mkdir -p "$TMPDIR/home" "$TMPDIR/state" "$TMPDIR/cache"
            cat > "$TMPDIR/no-ifd.nix" <<'EOF'
            let
              lib = (import ${pkgs.path} {}).lib;
              themeLib = import ${./lib} {inherit lib;};
              catppuccinProvider = import ${./providers/catppuccin} {
                inherit lib;
                palette = ${catppuccin-palette};
              };
              rosePineProvider = import ${./providers/rose-pine} {inherit lib;};
              blackboxProvider = import ${./providers/blackbox} {inherit lib;};
            in
              builtins.deepSeq [themeLib.generatedTargets catppuccinProvider rosePineProvider blackboxProvider] "ok"
            EOF
            mkdir -p "$TMPDIR/home" "$TMPDIR/state" "$TMPDIR/cache"
            HOME="$TMPDIR/home" XDG_STATE_HOME="$TMPDIR/state" XDG_CACHE_HOME="$TMPDIR/cache" \
              ${pkgs.nix}/bin/nix --extra-experimental-features nix-command eval --store "local?root=$TMPDIR/store" --option allow-import-from-derivation false --raw --file "$TMPDIR/no-ifd.nix"
            touch "$out"
          '';
        };
      };
    };
}
