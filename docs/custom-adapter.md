# Custom adapters

Declare a local adapter only when its source and capabilities are pinned:

```nix
myAdapter = {
  schema = "theme-broker.adapter/v1";
  id = "my-editor-theme";
  provider = "my-theme";
  target = "my-editor";
  platforms = ["homeManager"];
  provenance = {
    tier = "local";
    repository = "https://example.invalid/my-editor-theme";
    revision = "full-revision";
    license = "MIT";
  };
  capabilities = {variants = "all"; accent = "none"; nativeOptions = [];};
  autoSafe = true;
  class = "simple";
  optionPath = ["programs" "my-editor" "theme"];
};
```

The normal resolver validates adapters, resolves target aliases, filters by
trust, and uses stable tie-breaking. Pass simple adapters through the platform
module's `themeBrokerAdapters` argument so their option paths are part of the
module's fixed shape and they become the default active registry. The resolver
never selects registry-only adapters without a declared renderer. Do not add
activation-time network fetches.

Declare every consumed key in `capabilities.nativeOptions`. The resolver
rejects native candidates that cannot consume a requested key; simple renderers
forward requested values into their option path. Adapter IDs must be unique
across built-in, module, and registry inputs. Exported built-in IDs are
reserved, as are built-in `rendererKind` values for their corresponding
adapters. Pass the exported registry to the public resolver as
`flake.lib.resolveBackend { adapters = flake.lib.adapters; ... }`. Only exact
exported built-in descriptors enter the trusted channel.
