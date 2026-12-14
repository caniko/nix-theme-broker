# Changelog

## Unreleased

- Add a Home Manager `canicode` target. It publishes the selected palette
  for web and desktop and respects an explicit environment default.

- Add Blackbox `pink` (dark) and `pink-light` (light) variants on a rose-pink
  ramp (`pink_primary #da5b8d` and #b8436c), with only the required `ui` roles
  and no accent axis; figures reuse the `dark`/`light` groups. The
  web renderer's `css` gains an optional `palette` id that scopes all four
  selectors to `:root[data-palette=<id>]`, so one stylesheet can hold several
  palettes switched by the `data-palette` attribute.

- Add the `t3code` generated target for the nix-t3code Home Manager module:
  writes `programs.t3code.themes.theme-broker` (a `version = 1` environment
  theme from the resolved semantic palette) and defaults
  `programs.t3code.defaultTheme`. Selecting `targets.t3code` without nix-t3code
  fails with an assertion naming the missing module.

- Blackbox gains orange (default) and blue accents; the web theme uses blue.
  `accent = null` resolves to orange (`#fe8019` dark), blue is `#83a598`
  (dark) / `#076678` (light).

- Add a Blackbox `honey` dark variant with a warm `honey_*` UI ramp, the
  `web-theme-blackbox-honey` pair (existing light + Honey dark) and a committed
  Rust snapshot exposed as `theme_broker::BLACKBOX_HONEY`. Honey opts out of the
  accent axis so `focus` stays `honey_bright`; the `dark`/`light` snapshots and
  the scientific figure palettes are unchanged.

- Add Blackbox `light` variant (near-white canvas, Gruvbox-light's darker
  hues for status and syntax) with the same role keys as `dark`.

- Add the optional `roles.figure` group (figure/chart palette with a 10-colour
  categorical cycle, colormap names and `time_range`) to the provider and
  normalized-theme schemas; Blackbox `dark`/`light` carry bekiper's themekit
  values verbatim.

- Add the web renderer (`lib.web.{css,json,uiPalette}`,
  `packages.<system>.web-theme-blackbox`) emitting `--tb-<group>-<role>` custom
  properties for light and dark, and the framework-neutral `theme-broker` Rust
  crate that embeds the generated snapshot (checked for drift in CI).

- Add a provider-neutral Chromium/Brave theme extension: `chromium` and `brave`
  accept `backend = "generated"` on Home Manager (engine `chrome-theme`), reusing
  the Gruvbox theme renderer with the selection name and a separate stable
  extension id. Registry entries may now set `engines.<platform>` to override
  `engine` per platform; NixOS `chromium` stays on Stylix.

- Name the Stylix Base16 scheme (`scheme`, `slug`) after the selected provider
  variant so targets no longer show "untitled"; provider display names are now
  complete (for example `Gruvbox Dark Hard`).

- Add the `vencord` generated (Stylix) target; it only writes
  `Vencord/themes/stylix.theme.css`. `vesktop` is left out because it also edits
  `programs.vesktop.vencord.settings`.

- Add the `blender`, `floorp`, `k9s`, `qt`, `fontconfig` and `font-packages`
  generated (Stylix) targets; `qt`, `fontconfig` and `font-packages` also cover
  NixOS. `qt` (sets the Qt platform theme and Kvantum style) and `fontconfig`
  (replaces the default font families) change global behaviour, so neither is
  `autoSafe`.

- Add the `rio` generated (Stylix) target.

- Add `lib.readWallpaperCatalog`, which loads a `theme-broker.wallpapers/v1`
  catalog file and returns its validated provider registry, and
  `lib.hasAdapter { provider, variant, target, platform; }` for auto-safe
  built-in adapter coverage. The exported wallpaper catalog schema also accepts that envelope.

- Add OpenCode v2 terminal theming for every provider: complete semantic tokens,
  light/dark variants, accent and named/role override fidelity, and mergeable
  `themeBroker.opencode.cliSettings` written to `cli.json`. The generated
  `opencode` backend now uses the broker's v2 compatibility engine. Disable
  the pinned v1 writers and exclude `catppuccin-opencode` from the active
  native registry; existing native users should switch to `auto` or
  `generated` and move v2 CLI preferences out of `programs.opencode.tui`.

- Add the `blackbox` built-in provider: a local, true-black (`#000000`),
  Gruvbox-inspired derivative with a single `dark` variant, no accent axis,
  and no Base24 projection. Ships its authoritative `palette.json` inventory,
  semantic/ANSI/Base16 projections, an eval assertion suite, a real Home
  Manager generated-file check, and a `blackbox-home-manager` example.
  Gruvbox is unchanged; Blackbox declares no native adapters, so `auto` never
  picks a provider-mismatched adapter.

## 1.0.3 - 2026-08-15

- Reserve exported built-in adapter IDs in the public resolver and validate
  every `trustedAdapters` entry by exact built-in identity; custom adapters
  reuse those IDs only at their own risk and are rejected.
- Restore simple-adapter `nativeOptions` support: declared keys are validated
  and forwarded into the adapter's option path, restoring `adapter/v1`
  compatibility with v1.0.1 behavior.
- Require a non-empty `provenance.repository` at runtime, matching the JSON
  Schema.
- Separate push and pull-request CI concurrency groups so an older branch
  event is not cancelled by its newer counterpart.

## 1.0.2 - 2026-08-15

- Reject duplicate adapter IDs across built-in, module, registry, and public
  resolver inputs; the public resolver keeps accepting the released
  `trustedAdapters` argument.
- Allow the exported built-in adapter registry to compose with the public
  resolver while keeping forged renderer descriptors on the custom path.
- Require adapters declaring native options to be complex and align the JSON
  Schema with runtime renderer ownership, native-option, and provenance
  validation.
- Prefer content hashes over dirty revisions for input provenance.

## 1.0.1 - 2026-08-15

- Reject native options that the selected adapter does not declare or consume.
- Reserve built-in renderer kinds for their built-in adapters and improve
  fallback diagnostics.
- Keep built-in renderer adapters in a trusted channel and validate custom
  adapters through the normal resolver path.
- Correct the Rosé Pine snapshot and validator to use canonical
  `source/index.ts`; regenerate and verify the goldens.
- Allow Base24 overrides to create an optional projection when a provider does
  not publish Base24 colors.
- Use revisions from evaluated flake inputs for provider provenance and tighten
  resolver, schema, and provider-conformance checks.

## 1.0.0 - 2026-08-15

- Added the Rosé Pine provider with three variants, six accents, and Tinted
  Base16 conformance.
- Added renderer-aware native target metadata, profile-based Home Manager
  bridges, stricter option validation, and safer generated fallback handling.
- Added palette-neutral provider normalization for Catppuccin, Gruvbox, and
  Rosé Pine.
- Added deterministic generated/native resolution with provenance-aware
  adapters.
- Added Stylix coordination, complete pinned Catppuccin target renderers,
  profile-aware Firefox and VS Code-family adapters, and Gruvbox Vim, Neovim,
  VS Code, and cursor adapters.
- Added reproducible provider, manifest, golden, and support-matrix checks.
- Added real Home Manager, NixOS, and nix-darwin evaluation coverage, schema
  validation, provenance synchronization, and a no-IFD gate.
