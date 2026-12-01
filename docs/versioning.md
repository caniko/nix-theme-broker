# Compatibility and versioning

Provider and adapter schemas have versions independent of the flake.
This checkout implements `theme-broker.provider/v1`,
`theme-broker.adapter/v1`, and `theme-broker.support-matrix/v1`.

Before 1.0, optional fields can be added without a schema bump. Removing a
field or changing an option type, resolver ordering, or an existing target's
meaning requires a new schema version and migration note. Provider palette
corrections are data changes: update the pinned source revision, golden
fixtures, and support matrix together.

Compatibility covers the exact resolved nixpkgs, Stylix, and Catppuccin
revisions in `flake.lock`. Provenance comes from evaluated flake inputs, not
duplicated lockfile metadata. Upgrades are reviewable input changes, not
floating runtime dependencies.
