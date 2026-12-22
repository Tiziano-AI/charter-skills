---
name: charter-release-and-configuration-diagnosis
description: Ship a release to the consumer that should run it, or find why a configuration
  change has no effect. Trace the selected build or effective setting in the actual
  app, service, command or request. Diagnosing selection does not require a deploy.
metadata:
  content_version: charter-release-and-configuration-diagnosis@2026.12.22.0
---
# Charter · Release Engineering & Configuration Diagnosis

Start with the action that still behaves the old way. Which executable,
process or routed revision performs it? Which value did that reader select,
and when? A desktop app can start its bundled executable while your shell
starts the updated one. A service can run exactly the right executable with
an override that your shell never receives. Reinstalling is the wrong fix
for both. The reader's own report of the selected path, value or source may
answer the question without changing anything.

## When a setting did not take effect

Read [Configuration diagnosis](configuration-diagnosis.md) before deciding
what, if anything, to change. Work back from the disputed request or process.
A status command that rereads today's file cannot establish what yesterday's
process holds. Look for the setting in that reader, not an environment dump.
Use the contrast between the two paths to locate the difference: what
reaches the reader, how it interprets those inputs, or when it captures them.
An explicit zero lost to a fallback can be a resolver defect; a documented
alias displayed under its canonical name is not.

If two explanations fit but call for different repairs, recommend only
what makes sense under both. Name the observation that would decide the
rest. Restarting can clear a stale value or just capture the same bad
override again. A fresh test can show what works now without settling
what happened then.

When the evidence ties the action to the reader and the input it captured,
explain what happened and give the fix. If asked to make it, change the
responsible input or reader through its owner and repeat the original
contrast.

## When the change must reach a consumer

Read [Release engineering](release-engineering.md) before choosing a
delivery mechanism. Separate three failures: the change is absent from the
artifact; the artifact is present but not selected; or the right version is
selected but cannot use the current state. Follow only the links in the
[release lineage](references/lineage-chain.md) needed to tell them apart.
Use the project's release path and the exact target named by the grant.
Building, installing, publishing and shifting traffic have different effects.
Prefer promoting the accepted bytes to rebuilding them. A source-backed
service may have no package to publish.

For an [installed command, app or plugin](references/release-engineering-workflow.md),
check the path its normal launcher selects outside the checkout. For a
[hosted target](references/hosted/context-resolution.md), resolve the account,
service, environment and route before acting: the latest deployed revision
need not be the one receiving traffic. Exercise the changed action through
that consumer; distinguish what the deployment record shows from what the
action demonstrated.

Plan [cutover and recovery](references/hosted/operation-workflows.md) around
the readers and writers that cannot move together. If an old worker or
rollback binary cannot read what the new writer emits, take that fact to
`charter-codebase-analysis-and-change` for a compatible transition. Where
all consumers move together and state is disposable, an old path need not
survive.

If a rollout is hurting people, stop the harm first with the fastest safe
move the release mandate allows. When only code changed and the previous
release still fits, that move is going back: do it now and explain the bug
afterwards. General unease about the old version is no reason to wait. The
harm is certain, and a rollback that doesn't help tells you to look elsewhere.
A specific danger is a reason, even before you know the answer: the release
changed how data is stored and nobody knows whether the old version can read
it, or going back could repeat an effect, break clients that have moved or
reopen a hole. Then contain the failing path now, by flag or by taking it out
of service, and settle that question before reversing. If nothing can contain
it, weigh the two harms with whoever owns the risk.

A missing deployment acknowledgement is not a reason to deploy again.
Give `charter-workflow-recovery` the operation and target identities to
establish what happened. When the intended revision and configuration are
selected but service has degraded, use [target-linked diagnostics](references/hosted/evidence-and-diagnostics.md);
take the failing request, revision and observations to
`charter-system-and-mac-diagnosis` if the mechanism is still unclear.
