# Configuration Diagnosis

A setting is an input to a computation, not a property of the file displaying
it. The same bytes can produce different behavior in two processes because
their reachable inputs, resolver or capture time differ. Start at the reader
performing the disputed behavior: which process or request, launched how,
consumes which setting? This makes the visible file a hypothesis rather than
the assumed repair target.

If the reader shows which inputs determined the value for that action,
say what it captured, when and how you know, without exposing secrets.
Give the change that would produce the intended result. If the same value
could come from different layers, the useful answer is what to do either
way and which observation would point to one repair over another.
Explaining the selection doesn't require making a change.

## Configuration is a computation over time

The effective value depends on more than precedence:

```text
reachable inputs -> merge/replace -> normalization -> selection -> captured value
```

Identify the executable, launcher, working directory and configuration root
for this process or request. Trace back only through defaults, files,
environment, flags, profiles, generated layers and request overrides it can
reach. A service can give a daemon a different environment from a shell.
A child can inherit a snapshot rather than reread the file. Build-time
substitution cannot be repaired by changing a runtime environment variable.

The reader defines the order and whether each layer replaces, merges,
appends, inherits or deletes. A deep merge can preserve a nested default
that replacing the whole section would drop. Null may be a deletion
marker. Absent, empty, null, invalid and unreadable need not be equivalent.

Presence is often the hidden branch. A fallback written as `value or default`
can erase an intentional false, zero or empty string. Conversely, treating an
invalid explicit path as absence can silently select a different account or
profile. Correct resolution preserves the product's meaning of presence,
validity and omission rather than imposing one convenient truthiness rule.

Follow the selected value through expansion, path resolution, enum or
alias mapping, provider selection and feature activation. If the reader
resolves paths against its working directory, a systemd system service
can resolve them from `/` while a shell resolves them from the project.
Distinguish what was requested, what the resolver selected, what reached
the wire or runtime and what the consumer did with it.

Normalization can lose information without being wrong. Python's `logging`
accepts both `WARN` and `WARNING` and reports `WARNING` for either. That
readback establishes the level, not the original spelling. If the spelling
matters, observe the input as well; don't invent a reverse lookup. An
undocumented mismatch still needs investigation.

## Diagnose the contrast

| What differs | What would separate the explanations? |
| --- | --- |
| Shell works, service does not | Compare selected executable, config root and launch environment. |
| File changed, behavior did not | Did this reader open that file? Compare its captured value and capture time with the edit. |
| Status says A, request uses B | Compare the status resolver with the normalized request and its downstream interpretation. |
| Explicit override ignored | Did parsing preserve it, did it win, and did the launcher pass it on? |
| Only one profile works | Compare reachable inputs and normalization under each profile. |
| An edit disappears | Identify the generator that writes the field and when it reruns. |

Prefer the actual resolver's readback with provenance and capture time.
For a known non-secret Git setting, for instance, use
`git config --show-origin --show-scope --get <key>` in the relevant context.
For broad diagnostics such as `pip config debug`, `npm config ls -l` or a job's
environment, select only the needed non-secret fields locally **before**
displaying anything. For credentials, check presence or source, not contents.

These observations refer to different moments:

- `systemctl cat <unit>` reflects unit files on disk; for loaded properties
  such as `Environment` and `EnvironmentFiles`, filter the corresponding
  `systemctl show` fields locally. `EnvironmentFiles` names files whose
  contents are read at each start, not the values a running job received.
  On macOS, the job's `launchctl print gui/$(id -u)/<label>` record can
  identify the configured program and environment.
- On Linux, `/proc/<pid>/environ` describes the environment supplied at exec,
  not subsequent changes inside the process. A startup snapshot can separate
  a stale daemon from a wrong file; a request override can still change
  what this call uses.

Probing another executable or reading resolver source can show how that
copy works, not which value the process under investigation holds. Even
the same reader can take different inputs on the next call.

Suppose an export stops at 500 of the 800 rows you need. Don't use it as
the complete list. Look at that export's request and response. If the
saved report limited the request to 500 and the service would accept 800,
raise the report limit. If the exporter asked for 800 but stopped at the
first page of 500 despite a continuation link, fix pagination, not the
report. A complete export today doesn't tell you which happened yesterday.

## Repair the owner, not the display

For a requested fix, change the responsible input or reader through its
owner. Follow the broken dependency: remove an unintended shadowing
override, align divergent readers, propagate a lost value across a launch seam,
repair normalization, regenerate a projection or reload a stale consumer.
Restart changes captured state, not precedence. It can repair a daemon holding
old values but cannot repair a launcher that supplies the wrong environment;
the next start will reproduce that defect.

Preserve deliberately different profiles and sources owned by other products.
When several programs write one file, change each field through the program
that writes it; a hand edit to a generated field is reverted at its next run.

Repeat the original contrast. Does the setting now reach the
consumer, and does an intentional neighboring override still win? Identical
profiles are not the goal; intelligible differences are. Say what changed,
which other consumers share that layer and whether the reader needs a
restart to pick it up. If the repair changes the public schema, give
`charter-codebase-analysis-and-change` the affected readers, writers and
stored values. If the expected reader never ran, trace [the build the
launcher or route actually selects](release-engineering.md) before editing
another setting.
