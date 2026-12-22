# What owns the space?

Start with the candidate from the storage inventory. Who put it there,
who can recreate it and who still names it? A directory called `Caches`
can hold an installed browser; a working environment can be an on-demand
service. Choose the owner here. For a requested cleanup, apply the
[consumer checks](safety-and-measurement.md#verify-active-writers-and-lazy-consumers)
and the conditions for the linked operation before acting.

## Package and tool caches

- **npm:** distinguish the effective `_cacache` download store from
  `_npx` executables and globally installed tools. Keeping the latter need
  not block [cleaning the former](safety-and-measurement.md#npm).
- **pnpm:** store entries can share blocks with projects. Even an
  unreferenced package may have an external launcher. Resolve the
  [store and its consumers](safety-and-measurement.md#pnpm).
- **uv:** distinguish old cache layouts and ephemeral runs from a
  [linked or centralized environment](safety-and-measurement.md#uv).
  A project environment can depend on cached files even when idle.
- **Homebrew:** outdated downloads are the first candidates, then those with a
  matching installed receipt. Either can still be someone's offline copy. An
  older Cellar keg may still be the interpreter a virtual environment starts.
  Use the [downloads-only route](safety-and-measurement.md#homebrew).
- **Other language, IDE and app caches:** distinguish the owner's
  [regenerable subpaths](safety-and-measurement.md#other-tool-caches)
  from binaries, configuration, simulator data, archives and test evidence.
  Check the app that owns a large `~/Library/Caches` entry; the parent
  directory alone classifies nothing.

## Container engines and BuildKit

Do not contact a daemon to find out whether it is local and running.
A host disk image can back several containers or VMs. The engine owns its
contents; neither the image itself nor a stopped container's writable layer
is a cache.

- [Apple Container](safety-and-measurement.md#apple-container): distinguish
  private build cache, blocks eligible for online trim on a running mount
  and superseded image references.
- [Docker and OrbStack](safety-and-measurement.md#docker-and-orbstack):
  identify the daemon and the selected builder separately. A local context
  can still point a build at remote nodes.

## Temporary trees and project outputs

- [Orphaned scratch](safety-and-measurement.md#orphaned-scratch): group
  candidates in `$TMPDIR` and `/private/tmp` by prefix, owner, size and
  entry count. Find the creator and establish that the work ended. A
  freshly unpacked browser profile can carry very old modification times.
- [Idle builds and dependencies](safety-and-measurement.md#idle-project-outputs):
  identify the project and its rebuild inputs. Typical candidates are
  Swift `.build`, Rust `target`, JS/TS `dist`, `.next` or `node_modules`,
  Python `.venv` and tool outputs such as `__pycache__`, `.pytest_cache`,
  `.mypy_cache` and `.ruff_cache`. A directory called `dist` may instead
  be the repository's published source.

## Large holders that need a separate decision

Look here when substantial space remains tied up or you encounter an older
shared version. Don't start a separate hunt for duplicates. Report the
holder and what a decision would affect, not a deletion recommendation
based only on size or age.

- **Recovery and private state:** Trash, iOS backups
  (`~/Library/Application Support/MobileSync/Backup`), Xcode Archives,
  container volumes, session histories and runtime databases. Treat
  identity material, registrations, keys and only copies as
  irreplaceable. [Local Time Machine snapshots](safety-and-measurement.md#local-time-machine-snapshots)
  have a separate authority boundary.
- **App or project data:** for `~/Library/Application Support` and
  `~/.local/state`, find the path in relevant workspace docs or source.
  Use directory listings rather than opening a live database, which can
  create sidecars. Before suggesting retirement, establish from the owner
  or its documentation what the data holds, when it can go and what
  deletion would lose. No open files while an app is closed is expected.
- **Models:** stores such as `~/.ollama`, `~/.cache/huggingface` and
  LM Studio's model directory need a model-retirement decision.
- **Shared versions:** resolve actual pins before calling an older browser,
  SDK, language runtime, dependency or keg spare. Distinguish what keeps a
  copy installed from what can load it on demand. A Playwright manifest
  lists possible revisions. A registration can retain a browser the project
  never launches. Conversely, store cleanup can miss an unregistered user
  and remove a browser it needs. Match the client to the actual store,
  platform and launch settings from passive evidence. It may use a
  project-local browser instead. A newer browser running now says nothing
  about another client's next launch. Protect unresolved copies; don't
  report possible users as confirmed blockers.

Recommend upgrading a live outdated client or retiring an abandoned
installation only in an order that keeps remaining consumers working.
If a client cannot upgrade, describe the compatibility requirement that
still justifies parallel versions.
Upgrading a consumer, rewriting its lockfile or removing a runtime is
not cache housekeeping. Before recommending the owner's native cleanup,
account for both remaining consumers and what the store would keep or
remove. Run it only under the relevant grant.
