# Built-in providers

## Blackbox

`blackbox` is a local Gruvbox derivative, not an official Gruvbox release.
Its true-black palette keeps Gruvbox's hard-contrast color roles but sets the
primary background to `#000000`. `providers/blackbox/palette.json`
(`theme-broker.blackbox-palette/v1`) is the authoritative inventory.
`providers/blackbox/default.nix` derives aliases, semantic roles, ANSI, and
Base16 from it. This repository records the Gruvbox revision
(`5d15b2765f59754d7ac263c88a0f6e3e58124951`) from which Blackbox was derived.

For `dark` and `light`, the accent sets `ui.accent` and `ui.focus`: `orange`
("Blackbox Orange") is the default (`accent = null` preserves the desktop
look), and `blue` ("Blackbox Blue") is used by `web-theme-blackbox`. The third
variant, `honey`, uses a fixed honey ramp; it and the rose-pink pair, `pink`
(dark) and `pink-light` (light), have no accent axis.

```nix
themeBroker = {
  enable = true;
  selection = {
    provider = "blackbox";
    variant = "dark";
    accent = null;
  };
};
```

Restore the previous selection to switch back, e.g.
`provider = "gruvbox"; variant = "dark-hard";`.

Use these exact named colors. Do not sample the preview image: see
`previewErrata` in `palette.json`.

| Group | Colors |
| --- | --- |
| Backgrounds | `background #000000`, `surface_0 #1a1a1a`, `surface_1 #262626`, `surface_2 #3a3a3a` |
| Foregrounds | `foreground #ebdbb2`, `muted #bdae93`, `subtle #928374`, `foreground_bright #fbf1c7` |
| Normal | `red #cc241d`, `orange #d65d0e`, `yellow #d79921`, `green #98971a`, `aqua #689d6a`, `blue #458588`, `purple #b16286` |
| Bright | `bright_red #fb4934`, `bright_orange #fe8019`, `bright_yellow #fabd2f`, `bright_green #b8bb26`, `bright_aqua #8ec07c`, `bright_blue #83a598`, `bright_purple #d3869b` |
| Extra | `magenta #d3869b`, `bright_magenta #eb6f92` (inventoried; projections do not consume them) |

Semantic roles: `background` → `background`; `backgroundAlt` → `surface_0`;
`surface` → `surface_1`; `surfaceAlt`/`overlay`/`border` → `surface_2`;
`foregroundMuted` → `muted`; `selectionBackground` → `surface_1`;
`selectionForeground` → `foreground_bright`; `focus`/`accent` →
`bright_orange`; `link` → `bright_blue`. Status roles: `error` → `bright_red`,
`warning` → `bright_orange`, `success` → `bright_green`, `info` → `bright_blue`,
`hint` → `bright_aqua`. Syntax: `comment` → `subtle`, everything else follows
the Gruvbox assignments with the bright accents above.

ANSI banks: normal `black` = `background`, `white` = `foreground`,
`red`/`green`/`yellow`/`blue` = the normal accents, `magenta` = `purple`,
`cyan` = `aqua`; bright `black` = `subtle` (deliberately not `surface_0`),
`white` = `foreground_bright`, `red`/`green`/`yellow`/`blue` = the bright
accents, `magenta` = `bright_purple`, `cyan` = `bright_aqua`.

Base16: `base00` = `background` (so `base00 == #000000`), `base01` =
`surface_0`, `base02` = `surface_1`, `base03` = `subtle`, `base04` = `muted`,
`base05` = `foreground`, `base06` = `base07` = `foreground_bright`
(repetition is intentional), `base08` = `bright_red`, `base09` =
`bright_orange`, `base0A` = `bright_yellow`, `base0B` = `bright_green`,
`base0C` = `bright_aqua`, `base0D` = `bright_blue`, `base0E` = `bright_purple`,
`base0F` = `orange`. `base24` is `null` (no Base24 projection).

### Light variant

`light` keeps every `dark` role key and alias on a near-white canvas, with its
own `named` inventory in `palette.json` (`variants.light.named`) and a literal
`border` alias:

| Group | Colors |
| --- | --- |
| Backgrounds | `background #ffffff`, `surface_0 #f7f7f5`, `surface_1 #f2f2f0`, `surface_2 #e8e8e5`; `border #d9d9d6` |
| Foregrounds | `foreground #1d2021`, `muted #5a5550`, `subtle #7c6f64`, `foreground_bright #000000` |
| Normal | Gruvbox-light's regular hues: `red #cc241d`, `orange #d65d0e`, `yellow #d79921`, `green #98971a`, `aqua #689d6a`, `blue #458588`, `purple #b16286` |
| Bright | Gruvbox-light's darker hues, which the status and syntax roles use: `bright_red #9d0006`, `bright_orange #af3a03`, `bright_yellow #b57614`, `bright_green #79740e`, `bright_aqua #427b58`, `bright_blue #076678`, `bright_purple #8f3f71` |
| Extra | `magenta #8f3f71`, `bright_magenta #b4637a` |

`foreground` and `muted` reach at least 6.0:1 against all four surface steps
(WCAG AA needs 4.5:1).

The dark, warm-accent `honey` variant keeps the true-black canvas and
Gruvbox-derived functional hues, replacing the UI accent, focus and link roles
with the `honey_*` ramp. It adds optional `ui` roles the base variants do not need:
`foregroundSubtle`, `foregroundBright`, `borderSubtle`, `accentHover`,
`accentActive`, `accentMuted`, and `onAccent`. With no accent axis, `accent`
stays `honey_primary` and `focus` stays `honey_bright` instead of the
provider's orange default.

The `pink` (dark) and `pink-light` (light) variants follow the same pattern
with a rose-pink ramp: `pink_primary #da5b8d` on true black and the deeper
`pink_primary #b8436c` on near-white for WCAG AA accent text
(5.18:1 against white, and white on it). Unlike `honey`, they declare no
optional `ui` roles. With palettes scoped by `data-palette`, optional roles
from the default persist in palettes that lack them, so a pink default must
define only shared roles. Both reuse the `dark`/`light` figure groups via
`figureFrom`.

### Blackbox figure roles

Blackbox `dark` and `light` define the optional `roles.figure` group (see
[Figure roles](#figure-roles)). Through `variants.honey.figureFrom`, `honey`
reuses the `dark` group: scientific figures retain the existing `DARK`/`LIGHT`
values and dark web charts avoid falling back to light `:root` variables.

Limitations:

- Blackbox has no upstream Tinted scheme. It skips the Tinted/golden checks;
  `tests/eval/blackbox.nix` pins it instead.
- Base16-only renderers collapse the ANSI banks. The pinned `tinted-kitty`
  base16 template maps `color1-6` to the bright accents, `color8` to `base02`
  (`#262626`) instead of the normalized bright-black `#928374`,
  `color9-14` duplicate `color1-6`, and `selection_background` becomes
  `base03` (`#928374`) rather than `selectionBackground` (`#262626`). Forced
  Base16 pipelines lose the normal/bright distinction; inspect the generated
  file when ANSI fidelity matters.
- Blackbox ships no native adapters. `backend = "auto"` never picks another
  provider's adapter (including Gruvbox), and without a compatible custom
  adapter, explicit `backend = "native"` fails under the existing unsupported
  policy.

## Catppuccin

At evaluation time, the provider reads `palette.json` directly from the
locked non-flake `catppuccin/palette` input, without importing a derivation
(no IFD). It supplies `latte`, `frappe`, `macchiato`, and `mocha` with all
fourteen upstream accents. The accent changes semantic `ui.accent` and
`ui.focus`, not Base16 syntax slots.

## Gruvbox

The reviewed canonical snapshot supplies `dark-hard`, `dark-medium`,
`dark-soft`, `light-hard`, `light-medium`, and `light-soft`. Gruvbox has no
global accent axis; use a semantic role override when a different focus color
is needed:

```nix
themeBroker.selection.overrides.roles.ui.accent = "@bright_blue";
```

## Rosé Pine

The pinned `rose-pine/rose-pine-palette` snapshot supplies `main`, `moon`, and
`dawn` with six semantic accents: `love`, `gold`, `rose`, `pine`, `foam`, and
`iris`. Checks compare Base16 projections with pinned Tinted schemes. Dawn
keeps canonical palette colors for semantic roles and records Tinted's
compatible Base16 values where they differ.

Provider and variant IDs are data, not core assumptions. Add third-party
providers through the mergeable registry option. A shared conformance harness
evaluates every built-in provider's variants and accents; Catppuccin, Gruvbox,
and Rosé Pine are also checked against pinned Tinted Base16 schemes (Blackbox
has no upstream Tinted scheme and is pinned locally in
`tests/eval/blackbox.nix`). Keep native adapter provenance separate from
palette provenance: a maintained application port is not the canonical palette
source.

## Figure roles

`roles.figure` is optional for scientific figures and web charts, but
providers that declare it must include every key.
Colour keys (hex or `@name`) are `background`, `surface`, `surface_alt`,
`border`, `ink`, `muted`, `link`, `accent`, `positive`, `negative`,
`highlight`, `on_status`, `true_mask`, `false_mask`, `unavailable`, `point`,
`box_fill`, `reference`, and `categorical` (a list of exactly 10 colours). Data
keys pass through unresolved: `sequential_cmap`, `density_cmap`, `time_cmap`
(matplotlib colormap names) and `time_range` (`[lo, hi]` fractions of the
colormap). Blackbox `dark` and `light` keep bekiper's `themekit` crate values
verbatim so published figures retain their colours, independent of `ui` chrome.

## Web renderer

`lib.web` turns a `{providers, light, dark}` pair of selections (each resolved
through `resolveSelection`) into:

- `lib.web.css`: `:root` for light, an `@media (prefers-color-scheme: dark)`
  block scoped to `:root:not([data-theme=light])`, and `[data-theme=dark]` /
  `[data-theme=light]` overrides. Every scalar colour of `ui`, `status`,
  `syntax` and `figure` becomes `--tb-<group>-<role>` (camelCase and
  snake_case kebab-cased, e.g. `--tb-ui-background-alt`,
  `--tb-figure-surface-alt`). Optional `palette = "<id>"` (matching
  `^[a-z0-9-]+$`) scopes all four selectors to `:root[data-palette=<id>]`.
  Concatenate one `css` call per palette to switch palettes in one stylesheet
  via `data-palette`.
- `lib.web.json`: every role in both modes, including figure lists and colormap names.
- `lib.web.uiPalette selected`: `roles.ui` as plain `"#rrggbb"` strings for
  web surfaces without the module.

`packages.<system>.web-theme-blackbox` contains `theme.css` and `theme.json` for
`blackbox/light` + `blackbox/dark`. `packages.<system>.web-theme-blackbox-honey`
pairs the same `blackbox/light` with `blackbox/honey`. The Rust crate
`crates/theme-broker` embeds committed copies from
`crates/theme-broker/generated/` and `crates/theme-broker/generated/honey/`.
Refresh them after a palette change:

```console
nix build .#web-theme-blackbox
cp result/theme.css result/theme.json crates/theme-broker/generated/
chmod u+w crates/theme-broker/generated/*
nix build .#web-theme-blackbox-honey
cp result/theme.css result/theme.json crates/theme-broker/generated/honey/
chmod u+w crates/theme-broker/generated/honey/*
```

`theme-broker-snapshot` and `theme-broker-snapshot-honey` fail on drift.
`web-golden` pins the figure-less Gruvbox path in
`tests/golden/web-gruvbox.css`.
