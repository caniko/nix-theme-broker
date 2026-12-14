# Options

The flake exports `themeBroker` modules for NixOS, Home Manager, and
nix-darwin. All options live under `themeBroker`, and the broker is disabled by
default on all three.

| Option | Meaning |
| --- | --- |
| `enable` | Enable selection, Stylix bridge, and broker-managed targets. |
| `selection.provider` | Registered provider ID (`blackbox`, `catppuccin`, `gruvbox`, or `rose-pine`). |
| `selection.variant` | Optional provider variant ID; `null` uses the provider default. |
| `selection.accent` | Optional accent; `null` uses the provider default. |
| `selection.overrides` | Attrset of override groups (`named`, `roles`, `ansi`, `base16`, `base24`) resolved with fixed precedence: named values resolve first, and explicit role overrides take precedence over accent bindings. |
| `registry.wallpapers` | Relative wallpaper collections keyed by provider ID. |
| `manageStylixScheme` | Keep the selected Base16 scheme in Stylix (default `true`). |
| `policy.defaultBackend` | Effective default: `auto`, `generated`, or `native`. |
| `policy.allowedNativeTiers` | Trust tiers accepted by the resolver. |
| `policy.requireAccentFidelity` | Reject native adapters without accent support. |
| `policy.requireOverrideFidelity` | Reject native adapters without override support. |
| `policy.onUnsupported` | `fallback`, `warn`, or `error` policy for unsupported requests. |
| `policy.preferNative` | Prefer an accepted native adapter over Stylix. |
| `targets.<id>.backend` | Per-target backend request. |
| `targets.<id>.managed` | Leave a target outside broker ownership when `false`. |
| `targets.<id>.nativeOptions` | Adapter-declared values only: `name` for Gruvbox cursors, `transparent` for Gruvbox Neovim, and `profile` for Catppuccin profile targets. Unsupported values fail resolution instead of being ignored. |
| `opencode.cliSettings` | Mergeable OpenCode v2 terminal preferences. With the Home Manager generated OpenCode target, writes `opencode/cli.json`; theme name and mode default to the broker selection. |
| `targets.t3code` | Home Manager T3 Code environment theme. Requires the nix-t3code module (`programs.t3code.themes`): writes `programs.t3code.themes.theme-broker` and defaults `programs.t3code.defaultTheme` to `theme-broker`. |
| `targets.canicode` | Home Manager [Canicode environment theme](upstream.md#canicode). Publishes `programs.canicode.themes.theme-broker` and defaults `programs.canicode.settings.defaultTheme` to `theme-broker`. |

`selected`, `resolved`, and `generatedTargets` are read-only debug outputs.
The public library exposes lowercase, hashtag, `0x`, and RGB color views and
reports path-aware validation errors.
The OpenCode generated target exposes `resolved.targets.opencode.engine =
"opencode-v2"`; see its CLI settings and theme file in
[OpenCode v2 integration](opencode-v2.md).
The T3 Code generated target exposes `resolved.targets.t3code.engine =
"t3code"`; selecting it without the nix-t3code module fails with an assertion.
`selected.wallpapers` is the matching `{ default, paths }` collection or `null`.
The broker exposes wallpaper metadata without configuring Stylix or desktop
wallpaper options. The managed `cursors` target selects a provider-native
cursor at size 24.

Base24 overrides may add an optional Base24 projection for providers without
one; those that publish Base24 keep their fixed key set.

Gruvbox uses `Bibata-Original-Amber` for dark variants and
`Bibata-Original-Classic` for light variants. Override the name when needed:

```nix
themeBroker.targets.cursors = {
  backend = "native";
  nativeOptions.name = "Bibata-Modern-Ice";
};
```

Set `themeBroker.targets.cursors.managed = false` to keep direct
`stylix.cursor` configuration.
