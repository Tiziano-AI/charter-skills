# Safety and space measurement

## Honest macOS and APFS space measurement

Start with physical free space on the affected volume and the local snapshot
count. For the internal Data volume, read `df -k /System/Volumes/Data`
(1024-byte blocks), `tmutil listlocalsnapshots /` and `tmutil status`.
Record the observation time. For a space inquiry alone, inspect the large
holders and stop without cleaning.

Compare like with like before and after a cleanup. Never sum these readings:

| Layer | What it tells you |
| --- | --- |
| Physical APFS free space | The change on the same volume, also affected by concurrent work. Use `diskutil apfs list` for container context. |
| Foundation `volumeAvailableCapacityForImportantUsageKey` | Includes purgeable capacity macOS may reclaim later. Not physical free space. |
| Directory size and allocation | Logical file lengths differ from allocated blocks. `du -sk` or `stat` blocks can help; even a single traversal counting hard links once cannot predict recovery from APFS clones, links elsewhere or blocks retained by snapshots. |
| Engine-reported usage and prune totals | Internal accounting. The host allocation of a sparse disk image can change separately. Measure through the relevant local engine route below. |

When a choice turns on the gain from removing one copy, use passive
evidence of sharing or private size where supported. Identical contents
and distinct inodes don't establish independent storage. On APFS,
`getattrlist(2)`'s `ATTR_CMNEXT_PRIVATESIZE` reports what deleting the file
alone would free now, excluding blocks held by clones or snapshots. Moving
it to Trash on the same volume or removing just one of several hard links
doesn't free those bytes. Without sharing or private-size evidence, leave
the gain unknown rather than substituting allocation.
Don't sum private sizes for a batch: two clones with zero private bytes
each can release shared blocks together if nothing else retains them.

If a large directory disappears but host free space barely moves, check for
shared blocks and retained snapshots. A snapshot list doesn't show which
blocks they hold, predict a later gain or authorize snapshot removal.

## Verify active writers and lazy consumers

For a cleanup request, [resolve the owner](owner-routes.md) and check the
whole set an operation can affect, not just the largest entry. Skip that
operation if it would sweep anything still needed.

1. **Active use.** Filter a fresh `lsof -nP` snapshot locally by canonical
   target or descendant path, respecting path component boundaries. One
   scan is cheaper than traversing many large trees separately. Check
   process names, PIDs and start times, then relevant project activity and
   sessions. Extract only needed non-secret matches from launch records.
   Ordinary-user inspection can miss other users' and root's handles;
   skip foreign-owned or incompletely observed targets. A live writer,
   running test suite, active session or open handle rules out removal.
   Do not kill work, force a lock or escalate privileges to clear it.
2. **Use on demand.** Passively inspect relevant global shims and symlinks
   (`/usr/local/bin`, `/opt/homebrew/bin`, `~/.local/bin`, pipx and uv tool
   installs), editable installs, LaunchAgents, cron, shell startup or
   `.envrc` activation paths, Jupyter kernelspecs and IDE interpreter
   settings. Never execute hooks, scripts or imports to resolve ambiguity.
   A non-editable `direct_url.json` can record provenance only. An editable
   install, `.pth`, symlink or wrapper that loads from the target is a real
   consumer. Check [version pins](owner-routes.md#large-holders-that-need-a-separate-decision)
   for shared dependencies.

Before removal, recheck affected identities and open handles. If the target
changed or became busy, skip it and continue independent work. Confirm the
installed tool supports the intended scope and flags through local help
where that is passive. Unsupported operation? Report it rather than
deleting inside an opaque store.

## Package and tool operations

### npm

Locate the effective store with `npm config get cache`. With no active npm
run, no offline pin and an installed command that clears only `_cacache`
without touching `_npx` or installed tools, use `npm cache clean --force`.
Here `--force` is the owner's confirmation flag, not a way around an active
lock. `npm cache verify` can garbage-collect; it is not a read-only preview.

### pnpm

Resolve the store with `pnpm store path`. Exclude active pnpm and dlx runs,
external launchers and services that name a store path. Check whether the
installed operation also removes expired dlx entries or private manager
and runtime installs; skip if any installed tool or needed entry would go.
For disposable entries use `pnpm store prune`. APFS clones and hard links
can make physical recovery smaller than the store reduction.

### uv

Exclude active uv runs. Check `UV_LINK_MODE`, `link-mode` in applicable
`uv.toml` or `pyproject.toml` files and actual environment links. Symlinked
environments can break when cache targets disappear; copy, clone and
hardlink modes keep the files. Check `UV_PROJECT_ENVIRONMENT` and centralized
environments for anything not rebuildable. Only then use `uv cache prune`
for dangling entries, obsolete cache layouts and unused ephemeral
environments that uv run or uvx can recreate. Never bypass locks with
`--force`; `--ci` is for CI. Do not substitute a whole-cache clean.

### Homebrew

With no active brew process, preview with `brew cleanup -n`. A full
cleanup can remove installed kegs that `pyvenv.cfg` or linked binaries
still name. Keep kegs out of a download cleanup. For a downloads-only
pass, find candidates under `$(brew --cache)/downloads` in two ways: the
preview lists them, or an intact Cellar or Caskroom receipt matches them.
Neither settles it. The preview also lists downloads that are merely older
than 120 days, and it skips the unreferenced ones a real cleanup would
delete. For each candidate resolve the exact archive, establish that it can
be downloaded again, and rule out anyone who would need it offline or on
demand. Keep what stays uncertain. Use [guarded
removal](#safe-filesystem-removal) only for the verified download files.

### Other tool caches

After resolving the effective location and excluding active, offline or
otherwise dependent clients:

- For redownloadable package caches use the applicable owner:
  `pip cache purge`, `yarn cache clean` or `bun pm cache rm`. For Conda
  preview with `conda clean --tarballs --dry-run` and, if the set is
  disposable, use `conda clean --tarballs`. Leave extracted packages alone;
  even an environment missing from `conda info --envs` may link to them.
- For Go, only when both the build cache and downloaded modules can be
  rebuilt, use `go clean -cache -modcache`. Do not change permissions or
  manually delete a read-only module store.
- Limit [direct removal](#safe-filesystem-removal) for Cargo and Gradle to
  verified rebuildable entries within `~/.cargo/registry/cache`,
  `~/.cargo/registry/src`, `~/.cargo/git/db` or `~/.gradle/caches`. Keep
  installed tools in `~/.cargo/bin` and settings in `~/.gradle/gradle.properties`
  untouched.
- For Xcode, isolate unused project outputs in
  `~/Library/Developer/Xcode/DerivedData`; retain `.xcresult`, baselines
  and Archives. Check old `iOS DeviceSupport` against actual device and OS
  needs. A simulator can hold data, not just cache. Only with separate
  authority covering **every** unavailable simulator and after verifying
  that set is disposable and inactive, use `xcrun simctl delete unavailable`.
  Never remove booted simulator data.

## Local container operations

Keep running and stopped containers, volumes and backing images. Do not
sweep uninspected images, force image removal or edit engine disks. Match
image identities and references against **all** containers and project
pins. A dangling image or an imported or committed image can be the only
copy. Remove only verified unused superseded tags or dev builds with a
known pull source or intact build context; keep the newest local build
per repository. Recheck the reference still names that image before removal.

### Apple Container

Establish the local service is already running without starting it. Confirm
with `container system status`, then inspect `container system df`. Select
only IDs, image references, digests and state locally from `container ls -a`
and `container image list`. Match images by digest and reference, including
stopped consumers.

- For an already running idle BuildKit container, check the installed
  container or guest buildctl help and prune only unused private build
  cache. For online trim of eligible writable block mounts in an already
  running container, use `container clean <running-id>` (for example
  `buildkit`); read-only and VirtioFS mounts are not trim targets.
- For a qualified image use `container image rm <ref>` by explicit reference.

### Docker and OrbStack

**Before any daemon or Buildx call**, establish both facts passively:

1. The selected engine is local and already running. Check local process,
   VM and socket state. Do not start a stopped service. An OrbStack
   command can boot the VM; use only a known passive status surface.
2. The effective context resolves to that engine's local Unix socket and
   **every node** of the selected builder is local. Resolve overrides and
   the actual Docker and Buildx config roots. In the default layout inspect
   only the needed context, endpoint and node fields locally in
   `~/.docker/config.json`, `~/.docker/contexts/meta/` and
   `~/.docker/buildx/instances/`. Never dump client configuration or
   credentials. Do not run `docker buildx ls` for discovery: it can contact
   remote builders before it prints anything.

If either fact is uncertain or any selected node is remote, skip Docker.
Otherwise pin every call to the verified context and any build operation
to the verified builder:

- Inspect `docker --context <local> system df`. [List all containers](https://docs.docker.com/reference/cli/docker/container/ls/)
  without command lines: `docker --context <local> ps -a --format '{{.ID}} {{.Image}} {{.State}}'`.
  Compare with `docker --context <local> image ls --digests`; resolve exact
  image IDs where tags can have moved. For a qualified image use
  `docker --context <local> image rm --no-prune <ref>` without force to
  [preserve untagged parents](https://docs.docker.com/reference/cli/docker/image/rm/).
- Only for an already running builder with no active build, inspect the
  [cache records](https://docs.docker.com/reference/cli/docker/buildx/du/)
  with `docker --context <local> buildx du --builder <builder> --filter <selector>`.
  Use a supported filter that selects only the unused private cache you
  intend to remove. A shared record can be reclaimable without freeing
  the image layers. If the selection is verified and stable, use the
  [same filter](https://docs.docker.com/reference/cli/docker/buildx/prune/)
  with `docker --context <local> buildx prune --builder <builder> --filter <selector> -f`.
  Here `-f` skips confirmation; `--all` would also admit internal and
  frontend images, which need their own inspection and scope.
- For OrbStack, measure the shared sparse disk's host allocation separately
  from its logical size. Allow automatic reclamation; no guest trim,
  manual compaction or VM restart.

## Orphaned scratch

For scratch discovered in a cleanup, require **all** of the following
before [direct removal](#safe-filesystem-removal):

- The directory belongs to the current user and you have identified what
  made it, such as a test runner, a headless browser, a sandbox or a render.
  A generic name under `/private/tmp` proves nothing. Leave system and
  launchd sockets, other users' entries and unknown creators alone.
- That job is over, the fresh handle check is clear and no session or
  later work needs the contents. After a crash, that includes whatever
  would be used to resume or explain it.
- You have direct evidence that it ended, such as its exit, crash report or
  closed session. If your evidence is only indirect, the newest `ctime`
  **anywhere in the tree** must also be older than 24 hours. A missing
  process is indirect: a paused job may come back. Age never replaces
  knowing the creator. Use `ctime` because archives and preserved copies can
  carry old `mtime` values into a freshly created tree.

## Idle project outputs

Before [direct removal](#safe-filesystem-removal), check the project
itself for activity and lazy consumers, not just open files in the output.
Require a matching manifest beside the output (`Cargo.toml`, `Package.swift`,
`package.json` or `pyproject.toml`, for example). In Git, confirm a
successful empty `git ls-files -- <dir>` and successful
`git check-ignore -q -- <dir>`. Ignored does not mean disposable.

Verify the toolchain is installed and inputs are sufficient to rebuild.
Use the lockfile or, where sufficient, capture the dependency versions
before removal (for instance via `uv pip freeze` or `npm ls --all`, selecting
only needed non-secret fields). Keep authored or retained material. Record
the exact rebuild command for that project, such as `uv sync`,
`pnpm install`, `cargo build` or `swift build`.

## Safe filesystem removal

Use direct removal only for qualified targets whose owner permits it.
Check the original entries for symlinks **before** resolving paths and
read back the expanded absolute targets. Reject empty or
relative inputs, symlink traversal, unexpected mounts and paths not strictly
inside the intended parent. Never aim recursive deletion at `/`, `$HOME`,
`/Users`, `/tmp`, `/private/tmp`, `$TMPDIR` itself or a repository or workspace
root. Never pass a trailing slash on a symlink.

Inspect hidden children too. Split mixed trees around repositories,
authored files, test results, reports, acceptance evidence, releases,
snapshots and recovery material. Prefer explicit enumeration such as
Python `Path.iterdir()` over shell globs that can omit dotfiles or expand an
empty variable into a different target. For recursive helpers enforce
absolute path, non-symlink and resolved parent containment checks; do not
suppress errors.

When immediate reclamation is authorized, unlink verified disposable items
directly with guarded filesystem operations. Trash on the same volume
retains the blocks until emptied; use it for requested recoverable staging.
Skip a permission failure rather than escalating.

## Local Time Machine snapshots

Local snapshots are recovery material. Act only under explicit authority
for the target or within an applicable standing disk-pressure rule, observing
its threshold and stopping condition. Never touch external backups or a
snapshot in use. Require an idle backup (`Running = 0` in the initial
status check, rechecked before action). Prefer the oldest snapshots before
the last completed backup. If `tmutil latestbackup` is inaccessible, report
external backup age as unverified, not as evidence of a backup.

## Reporting outcomes

Give timestamped physical readings and snapshot counts, each cleaned
target's separate change and exact project rebuild commands. Identify
partial work, unresolved consumers, unsupported operations and skips with
their reasons. For each decision you surface, give the approximate size
at stake and what would be lost, where known. Concurrent work can change
the host reading too; do not claim exclusive attribution.
