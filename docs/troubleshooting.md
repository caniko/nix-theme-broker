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

An accent mismatch is graded `partial` regardless of
`policy.requireAccentFidelity`; when `policy.requireAccentFidelity = true`, the
policy rejects that accent-mismatched candidate. An effective `auto` request
never selects a `partial` candidate (note that a target configured with
`backend = "auto"` when `policy.defaultBackend = "native"` resolves as `native`
and can still select a `partial` adapter: `policy.requireAccentFidelity = true`
blocks accent mismatches, while an accent-exact but override-partial adapter
remains eligible when `policy.requireOverrideFidelity = false`). The broker
never changes unrelated Base16 syntax colors.

A CI run that fails within seconds during action setup with `A task was
canceled` at `Getting action download info` usually hit a transient
GitHub-hosted runner failure. First check whether a newer run of the same
workflow, event type, and branch superseded this one: concurrency groups include
the event name, so push and pull-request runs do not cancel each other, while
`cancel-in-progress` intentionally stops an older run in the same group. If it
did not, rerun the failed check (`gh run rerun <run-id>` or the Actions rerun
button) to continue the release gate.
