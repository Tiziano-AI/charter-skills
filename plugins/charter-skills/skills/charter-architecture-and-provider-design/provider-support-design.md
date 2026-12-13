# Provider Support Design

Support is the relationship between a user-visible promise and a particular
execution path. A provider name is too coarse: one model may support images but
not structured output, or one transport may omit a feature its sibling exposes.
Describe the capability and the dimensions that can change it—provider/model or
backend, version, host/transport, region or account tier, and selection mode.

The central design question is equivalence: which differences leave the user's
job intact, which require a narrower promise, and which change the choice the
user made? A common interface can normalize syntax. It cannot by itself make
latency, quality, privacy, cancellation or effect guarantees equivalent.

Start by naming the capability the user asked for, the path that ran or will
run, and whether the two are the same. When one path is exposed and implements
the capability directly, that statement and the one branch that could break it,
such as an override, a quota failure or an unsupported input, are the whole
answer. The support states below, and a per-lane record, earn their place when
several paths are exposed or a substitution is disputed. For those cases,
use [capability equivalence and routing](references/workflow.md) to distinguish
the selection rule from what each path delivers.

## Separate selection from capability

A configured default, an explicit override, a router's choice and the path that
actually ran may differ. Selection is part of the feature, not setup around it:
forcing a model directly bypasses the default router whose behavior may be
wrong. Keep the request and effective path together so a successful substitute
cannot be mistaken for support on the requested path.

An offline image model may only need starting. Starting a text-only model
won't give it vision. Judge each capability on the selected path:

| State | Meaning | Product behavior |
| --- | --- | --- |
| `native` | implements the promise directly | expose normally |
| `adapted` | a known transformation preserves the promise | expose and document material differences |
| `degraded` | only a narrower result is possible | narrow the promise or offer a choice |
| `unsupported` | the path cannot perform this capability | deny it before execution |
| `unavailable` | support exists but this path cannot run now | show recovery or an eligible fallback |
| `unknown` | evidence has not settled the question | investigate before claiming support |

Unknown is neither failure nor automatic prohibition. Catalog presence alone
can't settle it. Inspect the source or use a bounded, authorized probe where
the consequences permit. Read bundled or local provider documentation before
proposing a paid probe; keep documented contracts distinct from observed
runtime behavior. Even a preliminary token count can transmit content or
incur cost; account for those calls separately from inference. If two paths
would be advertised alike but behave differently, compare them with the
[worked support patterns](references/lane-example-patterns.md).

## Distinguish client guarantees from provider premises

Controlled crashes, failed writes and concurrent calls can expose client
recovery and concurrency defects. A synthetic timeout can reveal duplicate
submission by retry logic; provider-side deduplication instead depends on the
adopted idempotency contract and its scope. Ground modeled provider response
shapes, event ordering and effect guarantees in the adopted specification,
SDK or source, or authorized observations of that path.

When actual behavior contradicts the fixture, correct the mistaken wire
mapping or capability assumption, or expose a genuine provider incompatibility.
Extending the fixture to accept an invented protocol preserves the mismatch
instead of repairing integration.

## Design substitution deliberately

Fallback changes the path; adaptation changes representation on a path.
An adapter that translates a lossless enum mapping preserves meaning. An
adapter that silently drops an unsupported document image does not; it has
degraded the capability even if the request succeeds. Compare semantics,
quality, cost, latency, privacy, residency, attribution and repeatability.

A transport change can leave capability selection unchanged, or activate a
different route. Verify the actual selector rather than inferring one from
a configuration flag. Preserve logical settings separately from provider wire
representations where native mapping is intentional.

Automatic fallback is suitable when the product promise already includes that
substitution and its consequences. It is unsuitable when a named local model
expresses a no-upload choice, or an explicitly selected provider is part of
the result's reproducibility. A visible label after upload cannot repair that
breach. Deny or ask for the real choice before substitution in those cases.

Show users the changed capability or consequence and any choice they need to
make. An equivalent substitution within accepted product-managed routing need
not expose backend selection as a new task; retain requested and effective
paths in diagnostics, and name them in the primary surface when the user's
selection or the consequence makes those identities relevant. Use the
[fallback and operation boundaries](references/fallback-ux-and-operation-boundaries.md)
when making that decision visible in a refusal, a recovery action or a choice.

Timing changes the problem. Before transmission, fallback is a routing choice.
After possible transmission, switching providers can duplicate effects or cost;
reconcile the first operation or preserve its unknown outcome before deciding
whether a distinct attempt is permissible. Provider B cannot deduplicate an
unknown operation at provider A merely by receiving the same request text.
Which risk applies depends on who performs the effect. When the model returns
text, or a tool call the caller executes after the response, a repeat risks
duplicate cost and a different answer. A provider that performs an effect
itself, such as a submitted video job, a sent message, a stored file or a
provider-hosted tool call (remote MCP, code execution) made during the
request, can perform it twice.

Carry the choice into the router, diagnostics and public promise, using the
owning product integration for operations. Useful feedback observes the branch
whose meaning is disputed: an exposed override, quota failure, degraded input
or fallback decision, not a quota of provider calls. A syntactically valid
response with missing capability is evidence against the support promise.
A successful default run does not certify every model, region, account or
override.
