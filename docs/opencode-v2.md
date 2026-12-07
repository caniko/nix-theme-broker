# OpenCode v2 terminal themes

The Home Manager `opencode` target renders a provider-neutral v2 theme from
`themeBroker.selected` for all built-in providers and variants, with selected
accents and named/semantic-role overrides.

```nix
themeBroker = {
  enable = true;
  selection = {
    provider = "catppuccin";
    variant = "latte";
    accent = "mauve";
  };
  targets.opencode.backend = "auto";
  opencode.cliSettings = {
    animations = false;
    tabs.mode = "off";
  };
};
```

`generated` selects the `opencode-v2` engine explicitly; `auto` follows
`policy.defaultBackend` and selects `opencode-v2` under the default policy when
no eligible exact, auto-safe custom native adapter wins. Inspect the backend
decision at `themeBroker.resolved.targets.opencode.backend`, and check
`themeBroker.resolved.targets.opencode.engine` when the generated backend is
selected (`.engine` is absent when a custom native adapter wins). The active
native registry excludes pinned Catppuccin OpenCode because it writes v1
settings. An explicit `native` request requires a registered compatible custom
adapter.

## Generated files

Under Home Manager's `xdg.configHome`:

- `opencode/themes/theme-broker.json`: a complete semantic token tree and the
  selected variant's single light or dark hue palette.
- `opencode/cli.json`: mergeable CLI preferences, with `theme.name` defaulting
  to `theme-broker` and `theme.mode` defaulting to the variant's appearance.

Core UI, status, and syntax colors match the selected semantic roles exactly.
Hue scales, feedback fills, and diff highlights use deterministic integer sRGB
interpolation. Blackbox's true-black variants keep their base background at
exactly `#000000`. Dialogs
use the palette's raised surfaces. Generated themes define action states,
form fields, Markdown, diffs, scrollbars, and agent/category colors.

OpenCode v2 accepts single-mode themes and falls back to the available mode.
Set `themeBroker.opencode.cliSettings.theme.mode = "system"` to follow the
terminal's mode preference; this does not synthesize an opposite broker
variant. Select a different light/dark palette with `themeBroker.selection.variant`.

## Settings ownership and migration

Set other CLI preferences in `themeBroker.opencode.cliSettings` to merge
structured Nix values with generated theme defaults. The option uses the
same JSON value type as other Home Manager settings.

If another module owns `xdg.configFile."opencode/cli.json"`, move its
declarative settings to `themeBroker.opencode.cliSettings` before enrolling
the target. Move hand-edited CLI preferences before Home Manager takes
ownership, too. Normal Home Manager file-collision handling applies:
activation does not edit an existing unmanaged file.

The pinned `programs.opencode.tui` option writes v1 `tui.json`, not v2 `cli.json`.
Move v2 CLI settings to the broker option using the
[v2 settings reference](https://opencode.ai/v2/docs/cli/config): some field
names differ. Server/project settings stay in `programs.opencode.settings`.

Whenever the broker manages the `opencode` target (whether generated or via a
custom native adapter), it disables both pinned Stylix and Catppuccin v1
OpenCode writers. An unmanaged target (`targets.opencode.managed = false`) or
disabled broker writes no broker-owned OpenCode files.

After first installing the custom theme, restart OpenCode and inspect it with
`/themes`. Valid CLI settings edits reload while the TUI runs.
`OPENCODE_CLI_CONFIG_CONTENT` takes precedence over the file. A project-local
theme with the same filename can replace the global theme.

## Upstream format

The implementation follows the [v2 theme reference](https://opencode.ai/v2/docs/cli/theme)
and the Theme Tool contract inspected on 2026-10-03 in bundle `index-CQ7B4SMg.js`
(the upstream asset URL is no longer immutable; [`tests/fixtures/opencode-v2-theme.schema.json`](../tests/fixtures/opencode-v2-theme.schema.json)
is the reproducible checked-in schema recording the emitted subset of that contract).
The advertised theme-schema endpoint returned 404 at
inspection, so offline validation uses this reviewed local schema. The check
generates a default selection for every registered variant, one for each
declared per-variant accent, and representative named and role override
combinations. The real Home Manager fixture checks settings composition and
file ownership. Separately from automated checks, manual smoke tests on
OpenCode v2.0.12 verified the `/themes` picker and truecolor rendering for
Blackbox `dark` and Catppuccin `latte`. Nix evaluation and activation never
fetch theme definitions.
