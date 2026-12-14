# Upstream coordination

The broker deliberately does not copy Stylix target implementations. Generic
targets remain owned by Stylix; the broker only coordinates their enable flags.

Provider selection is global for v1; for a per-target Stylix override escape
hatch, see `adr/0006-per-target-generated-selection.md`.

## OpenCode v2

At the pinned revisions, Stylix's OpenCode target emits the v1 flat theme
format, and Catppuccin's port selects a built-in theme through v1 `tui.json`.
Neither writes v2's `cli.json` settings or complete semantic theme format.

`targets/opencode-v2.nix` is a temporary compatibility engine using the broker's
normalized semantic palette, implemented against OpenCode's v2 contract rather
than copied from the upstream targets. The generated target disables both v1
writers. The Catppuccin port remains in the reviewed source manifest but is
excluded from the active adapter registry and generated support matrix.

Remove this engine after pinned Home Manager/Stylix integrations support v2
CLI-settings composition and complete themes with broker accent/override
fidelity. Re-enable Catppuccin's native adapter only after its pinned port
supports v2. See [OpenCode v2 integration](opencode-v2.md).

## Canicode

Import `canicode.homeManagerModules.default` alongside the broker’s
`homeModules.default`. With the broker enabled and a palette selected, set:

```nix
programs.canicode.enable = true;
themeBroker.targets.canicode.backend = "generated";
```

`auto` also selects the `canicode` engine. The broker supplies a version 1
environment theme using the same palette format as T3 Code. Canicode writes
the file and applies the default to web and desktop clients once per change.
Set `programs.canicode.settings.defaultTheme` to choose another default.
`themeBroker.targets.canicode.managed = false` stops future updates without
deleting existing preferences or theme files.

## T3 Code

T3 Code environment themes are integrated through the `nix-t3code` Home Manager
module rather than a Stylix target. The broker writes
`programs.t3code.themes.theme-broker` (an `EnvironmentThemeFile`, `version = 1`)
and sets `programs.t3code.defaultTheme` with `mkDefault` so users can override
it. nix-t3code owns the schema and writes `<T3 home>/userdata/themes/<id>.json`.
The broker does not copy any T3 Code implementation.

Current tests cover Home Manager stub composition across dark/light selections
and accents. Upstream coordination on desktop clients of a service-hosted
environment and the `defaultThemeSetAt` generation contract remains open in
[T3 Code discussion #33003](https://github.com/pingdotgg/t3code/discussions/33003).

## COSMIC

The temporary COSMIC manager target is tracked upstream in
[Stylix issue #265](https://github.com/nix-community/stylix/issues/265).
As checked on 2026-08-15, the issue is still open and Stylix has not shipped a
compatible target; the latest upstream note points to pending shared COSMIC
module work in Home Manager and nixpkgs.
Remove `targets/cosmic-manager.nix` and its registry entry when Stylix ships a
compatible COSMIC target with the required palette and v2 frosted-theme
behavior. Until then, `cosmicLib` and the COSMIC module options remain explicit
integration inputs.
