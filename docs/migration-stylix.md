# Migrating from Stylix-only configuration

Keep existing Stylix font, opacity, and wallpaper settings; the Base16 bridge
leaves non-color Stylix settings alone. Add the broker and select a provider;
Stylix still renders generic targets:

```nix
themeBroker.enable = true;
themeBroker.selection = {
  provider = "gruvbox";
  variant = "dark-hard";
  accent = null;
};
```

When `themeBroker.manageStylixScheme` is `true` (the default), setting
`stylix.base16Scheme` directly to a different value fails an assertion; remove
the direct `stylix.base16Scheme` declaration or set
`themeBroker.manageStylixScheme = false`.

Generic target IDs come from a checked-in compatibility registry for the
pinned Stylix release. It records canonical aliases and generated-target
safety metadata. Dynamic Stylix option introspection is intentionally disabled.

Enroll one native target at a time with `themeBroker.targets.<id>.backend`.
To manage the cursor, use `themeBroker.targets.cursors`; set it to
`managed = false` to keep an existing direct `stylix.cursor` configuration
authoritative.
