# Release checklist

Before tagging a release:

1. run `nix develop -c alejandra --check .`;
2. run `nix flake check --no-update-lock-file --all-systems`;
3. build the `schema-validation`, `no-ifd`, `evaluation`, and
   `support-matrix-stale` checks;
4. run the explicit provider and native update validators when inputs changed;
5. run `python3 scripts/update-golden.py` and inspect any diff;
6. verify the support matrix, real Home Manager/NixOS/darwin evaluations, and
   all example evaluations;
7. review schema, option, provenance, and compatibility changes in the
   changelog;
8. tag only after `trunk` is pushed and all remote checks pass; publish the
   matching GitHub release.

The flake qualifies `x86_64-linux`, `aarch64-linux`, and `aarch64-darwin`,
including real Home Manager, NixOS, and nix-darwin module evaluations. It
exports a Darwin module but omits packages and checks for `x86_64-darwin`
because the pinned `nixpkgs` 26.11 dropped that system.

The release gate is separate from deployment. The project uses MIT licensing
and publishes immutable version tags; downstream consumers should pin a release
tag or commit, not a moving branch. A repository ruleset blocks deletion and
force-push on `refs/tags/v*`.
