# Theme Broker for Nix

The palette-neutral `themeBroker` module and provider library normalize
Gruvbox's six variants, Catppuccin's four appearances, Rosé Pine's three
variants, and Blackbox's true-black dark, near-white light, warm-accent honey,
and rose-pink pink/pink-light variants into semantic roles, ANSI, Base16, and
optional Base24 projections. The flake exports `themeBroker` modules for NixOS,
Home Manager, and nix-darwin (disabled by default on all three), curated
Gruvbox Vim/Neovim/VS Code/cursor adapters, pinned Catppuccin target renderers
(excluding the v1 OpenCode port), and a deterministic generated/native backend
resolver.

The Atlas Home Manager profile selects `gruvbox/dark-hard` and
lets Stylix consume the broker's Base16 projection:

```nix
themeBroker = {
  enable = true;
  selection = {
    provider = "gruvbox";
    variant = "dark-hard";
  };
};
```

Enroll the cursor target to select a provider-native cursor. Dark Gruvbox
variants use `Bibata-Original-Amber`, light variants `Bibata-Original-Classic`.
Catppuccin uses its official flavor/accent cursor package.

```nix
themeBroker.targets.cursors.backend = "auto";
```

Stylix remains the generic target engine. Native integrations are opt-in per
managed target:

```nix
themeBroker = {
  enable = true;
  selection = {
    provider = "catppuccin";
    variant = "mocha";
    accent = "mauve";
  };
  targets.alacritty.backend = "native";
};
```

The checked-in `lib/generated-targets.nix` compatibility registry lists
generic target IDs for pinned Stylix. Stylix owns most generated target
implementations, while the broker supplies its own generated engines for COSMIC,
OpenCode v2 (`opencode-v2`), Home Manager Chromium and Brave (`chrome-theme`,
distinct from NixOS Chromium), and T3 Code (`t3code`).

Use `backend = "generated"` for the generated engine (Stylix for Stylix-backed
targets), `backend = "native"` to require an allowed adapter, or
`backend = "auto"` (the default) to prefer an exact native adapter. Inspect
`themeBroker.resolved.targets` with `nix eval --json`.

## OpenCode v2 terminal themes

Enroll OpenCode to generate a complete v2 theme from the selected provider's
semantic palette, including its accent and named/role overrides:

```nix
themeBroker.targets.opencode.backend = "auto";
themeBroker.opencode.cliSettings = {
  tabs.mode = "off";
  animations = false;
};
```

Under the configured XDG config directory, the Home Manager target writes
`opencode/themes/theme-broker.json` and selects it in `opencode/cli.json`. Mode
defaults to the selected variant's light/dark appearance. See
[OpenCode v2 integration](docs/opencode-v2.md) for settings composition and
migration from the pinned v1 integrations.

Consumers can register relative wallpaper collections under
`themeBroker.registry.wallpapers`. The broker exposes the matching collection
as `themeBroker.selected.wallpapers`; consumers own the source root and desktop
wallpaper configuration. `lib.readWallpaperCatalog` loads a
`theme-broker.wallpapers/v1` catalog file (`{ schema, providers }`) into a validated
registry. `lib.hasAdapter { provider, variant, target, platform; allowedTiers ? all; }`
checks for an auto-safe built-in adapter for the selection, target (aliases
accepted), and platform, so consumers can request `auto` only where one
exists. The resolver still checks accent and override fidelity.

The flake exports `packages.<system>.support-matrix-json` and
`support-matrix-markdown`, plus the provider, normalized-theme, wallpaper
catalog, and adapter schemas. Nix evaluation reads only locked inputs and
reviewed files; updater scripts never run during a build.

## Documentation

- **Reference:** [Options](docs/options.md), [providers](docs/providers.md),
  [native adapters](docs/native-adapters.md), [support matrix](docs/support-matrix.md)
- **Extend:** [Custom providers](docs/custom-provider.md), [custom adapters](docs/custom-adapter.md)
- **Migrate and troubleshoot:** [Catppuccin migration](docs/migration-catppuccin.md),
  [Stylix migration](docs/migration-stylix.md), [troubleshooting](docs/troubleshooting.md)
- **Maintenance:** [Updating pins](docs/updating.md), [versioning](docs/versioning.md),
  [release checklist](docs/releasing.md), [upstream coordination](docs/upstream.md)
