# Troubleshooting

Inspect the effective selection and target decisions:

```console
nix eval --json .#nixosConfigurations.<host>.config.themeBroker.resolved
```

If `stylix.base16Scheme` conflicts with the broker selection while
`themeBroker.manageStylixScheme` is `true`, remove the direct
`stylix.base16Scheme` declaration or set
`themeBroker.manageStylixScheme = false`. If generated and native backends
conflict for a target, set exactly one explicit backend or opt the target out
with `themeBroker.targets.<id>.managed = false`. A native request fails without
an adapter matching the provider, variant, platform, and allowed trust tier.
For Stylix-backed targets, use `backend = "generated"` to select Stylix.

The broker reports an accent mismatch as `partial` unless
`policy.requireAccentFidelity = true`; it never changes unrelated Base16
syntax colors.

A CI run that fails within seconds during action setup with `A task was
canceled` at `Getting action download info` usually hit a transient
GitHub-hosted runner failure. First check whether a newer push or pull-request
run on the same branch superseded this one: both share a concurrency group per
branch, and `cancel-in-progress` intentionally stops the older run. If it did
not, rerun the failed check (`gh run rerun <run-id>` or the Actions rerun
button) to continue the release gate.
