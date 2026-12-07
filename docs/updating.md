# Updating pinned inputs

Pass explicit realized source paths to maintenance commands. These commands
never run during Nix evaluation or in a build sandbox.

```text
python3 scripts/update-catppuccin.py /path/to/catppuccin-palette --write-golden
python3 scripts/update-native.py /path/to/catppuccin-nix
python3 scripts/update-gruvbox.py /path/to/morhetz-gruvbox
python3 scripts/update-rose-pine.py /path/to/rose-pine-palette
python3 scripts/update-golden.py             # verify reviewed fixtures
python3 scripts/update-golden.py --write     # rewrite after reviewing a diff
python3 scripts/update-golden.py --refresh-source # provenance only; refuses color changes
```

After an update, review the provider, manifest, golden, and support-matrix
diffs together. Flake checks parse the updater scripts' Python ASTs, evaluate
without import from derivation (IFD), run the shared variant/accent conformance
harness (with pinned Tinted Base16 comparisons for Catppuccin, Gruvbox, and
Rosé Pine), and guard against stale output with palette, manifest, golden, and
support-matrix comparisons. Canonical `morhetz/gruvbox` source comparison is a
separate manual check via `python3 scripts/update-gruvbox.py <checkout>`.
Review upstream target removals and native capability changes explicitly; builds
never accept them silently. Exact upstream revisions live in `flake.lock`,
provider snapshots, and adapter descriptors rather than a separate prose table.

`canix-update.toml` registers the provenance refresh after dependency updates.
Before advancing the source revision, the refresh verifies existing golden
values against both provider output and the new pinned Tinted source.
Unattended refreshes do not rewrite color changes; review them explicitly.
