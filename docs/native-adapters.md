# Native adapters

Native adapters pin application implementations and record their provenance.
The resolver filters by provider, canonical target ID, platform, variant,
trust tier, and fidelity, then applies a stable priority order.

Built-ins currently include:

| Adapter | Tier | Targets |
| --- | --- | --- |
| `catppuccin-alacritty` | official | Catppuccin Alacritty module |
| `catppuccin-cursors` | official | Catppuccin pointer cursors |
| `gruvbox-cursors` | maintained | Bibata cursor variants selected for Gruvbox |
| `gruvbox-vim` | canonical | Vim |
| `gruvbox-neovim` | maintained | Neovim |
| `gruvbox-vscode` | maintained | VS Code color and Material icon extensions |
| `gruvbox-chromium`, `gruvbox-brave` | canonical | Permissionless Gruvbox dark-hard browser theme |

The VS Code adapters own Marketplace extension provenance and the flat
`workbench.colorTheme`/`workbench.iconTheme` settings. Gruvbox uses the pinned
`jdinhlife.gruvbox` 1.29.1 extension and the fixed 4.6.0
`navernoedenis.gruvbox-material-icons` VSIX; its canonical `dark-hard` variant
maps to the extension label `Gruvbox Dark Hard`. Catppuccin uses its matching
color/icon extensions and preserves the existing disabled generated-source
workaround. A native VS Code selection disables the Stylix VS Code target so
only the explicitly enrolled broker backend writes these settings.

The Catppuccin source manifest is generated deterministically from the pinned
upstream module inventory (95 entries at this pin), checked against it for
drift, and records each entry's renderer kind. The active adapter registry
derives from that manifest, implements the active renderers, and filters out
OpenCode v1 before resolution. OpenCode v1 stays in the manifest but not the
generated support matrix, which is the authoritative per-target list. See
[upstream coordination](upstream.md) before re-enabling it.

Simple renderers use the recorded upstream option path. Firefox and the six
VS Code-family profile renderers set explicit profile options in pinned
upstream Catppuccin modules instead of copying port implementations. The
broker disables upstream auto-enrollment and enables a Catppuccin renderer only
for explicitly enrolled targets under `themeBroker.targets.<id>`. Once any
broker-managed Catppuccin native target is selected, however, the broker sets
global `catppuccin.flavor` and `catppuccin.accent`, which pinned upstream
Catppuccin ports enabled directly outside the broker can also inherit.

The Gruvbox Vim and Neovim adapters pin and hash their upstream sources under
canonical/maintained trust tiers and are evaluated across all six Gruvbox
variants and mixed native/generated configurations.

The Gruvbox browser adapters share a locally built Manifest V3 CRX. Its
repository-owned signing key is an identity, not a credential: the extension
contains only explicit theme colors and has no permissions, scripts, images,
or remote update URL.

The broker does not trust `community` artifacts by default. Declare a local
simple adapter with an `optionPath` through the platform module's
`themeBrokerAdapters` argument. The active registry entry must match that
renderer exactly before resolution. The broker never fetches it from a remote
registry or downloads it during activation. Automatic native selection also
requires exact accent/override fidelity and `autoSafe = true`.
