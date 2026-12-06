---
name: charter-macos-cleanup
description: 'Mac disk cleanup and housekeeping: reclaim space from package and build
  caches, superseded unused dev container images, orphaned temp scratch, and idle
  rebuildable build outputs without breaking active or lazy consumers. Not duplicates,
  models, histories, volumes, installed tools, or data retirement.'
metadata:
  content_version: charter-macos-cleanup@2026.12.06.0
---
# Charter · macOS Cleanup

Reclaim real Mac disk space safely instead of clearing trivial caches and
handing back a list of bloat. **Delete only when cleanup was actually
requested** — if the user only asked what is using disk space, inspect and
report without removing anything. Measure physical free space first, find where
the gigabytes actually sit, verify live safety on each target, clean everything
you can qualify as safe and rebuildable, and report real before/after recovery
alongside only the remaining space holders that need an owner decision.

## Start from real space and top consumers

1. **Read physical APFS free space first:** check `df -k /System/Volumes/Data`,
   `tmutil listlocalsnapshots /`, and `tmutil status`. Do not trust `du` alone
   — APFS clones, hard links, and snapshots decouple directory size from
   reclaimable blocks.
2. **Locate the largest actual consumers:** reuse an existing workstation
   storage inventory when available instead of rescanning the whole home, then
   inspect high-yield native areas (running container engines, package caches,
   `$TMPDIR`, `/private/tmp`, Xcode/simulator caches, and large idle project
   build folders). Spend effort where the gigabytes are rather than clearing
   megabytes while tens of gigabytes sit unchecked.

Route memory/thermal pressure to `charter-system-and-mac-diagnosis`, and
duplicate collections or file organization to `charter-archive-reorganization`.

## Qualify what to clean vs. keep

Judge every candidate on live evidence — never repeat an earlier session's skip
without re-verifying it, and never delete blindly on size, age, or unreferenced
status alone. Open [owner routes](references/owner-routes.md) for exact native
commands, local-builder checks, and gotchas, and
[safety and measurement](references/safety-and-measurement.md) for consumer
checks, shell/APFS traps, and safe removal rules. Check unfamiliar engine flags
with `--help`; if an operation is unsupported, record it as a finding rather
than guessing a raw fallback.

### Clean directly once qualified

Within a Mac cleanup request, verify active writers, lazy consumers, and
rebuildability, then act directly on:

- **Package and tool caches via native owner commands** (never raw deletion
  inside opaque managed stores like npm, pnpm, or uv): `npm cache clean --force`
  (cleans `_cacache`, preserves `~/.npm/_npx` and installed tools),
  `pnpm store prune`, `uv cache prune` (after confirming no active `uv` process
  and no `UV_LINK_MODE=symlink` or unrebuildable centralized env), Homebrew
  downloads (after `brew cleanup -n` so needed Cellar kegs stay intact),
  BuildKit / Docker / Apple Container unused build cache on verified local
  running daemons only, online `container clean <running-id>` block trim,
  `go clean -cache -modcache`, `pip`/`yarn`/`bun`/`conda` caches, exact
  Cargo/Gradle cache subpaths, and rebuildable tool caches (`__pycache__`,
  `.pytest_cache`, `.mypy_cache`, `.ruff_cache`, unused Xcode `DerivedData`).
- **Superseded, unused local dev container images:** inspect all containers
  (`container ls -a`, `docker ps -a`) and images first. Keep every image
  backing a running or stopped container, any pinned image, and any image whose
  build source is gone (`docker commit`/`docker load` or missing build context).
  Remove verified unused superseded base tags and superseded local dev builds
  (keeping the newest tag per local repo when its build context exists) by
  explicit reference — never via blind prunes that sweep stopped containers,
  volumes, or uninspected images.
- **Orphaned temporary and test scratch (`$TMPDIR`, `/private/tmp`):** group by
  prefix and owner, check newest `ctime` across each tree (not just `mtime`,
  which archives preserve), and check `lsof` and running processes. Remove
  directories owned by your user with positive evidence of a finished test
  runner, headless browser, or ephemeral sandbox, `ctime >24h`, and zero open
  handles. Be extra conservative in `/private/tmp`; skip recent (`<24h`),
  open-handle, root/other-user, or unknown-owner entries.
- **Idle project build outputs and dependencies:** `.build`, `target`, `dist`,
  `.next`, `node_modules`, and `.venv` in inactive repos only when: (1) the
  matching manifest sits beside it and in Git repos `git ls-files <dir>` is
  empty and `git check-ignore` matches, (2) no active process/writer in the
  repo, (3) no lazy consumer points into it (editable install, global shim,
  LaunchAgent, kernelspec, shell/IDE config), and (4) a lockfile (or captured
  freeze output) plus toolchain can rebuild it and no authored files or
  retained test evidence live inside. Record the rebuild command.

### Keep untouched without separate target-specific authority

- Active working directories or scratch with live processes, sessions, or open
  handles (skip rather than killing work or forcing locks).
- Source code, Git repositories, all Git worktrees (active or idle), running
  and stopped containers (and their backing images), container volumes, virtual
  machines, user documents, correspondence, databases, agent session histories
  and runtime DBs, downloaded model weights, installed apps/tools/runtimes
  (including `~/.npm/_npx` and Cellar kegs), retained test/release evidence,
  and recovery material.
- Local Time Machine snapshots unless explicitly authorized in the current
  request or covered by the user's standing disk-pressure rule (never touch
  external backups or an active backup's snapshot).
- Duplicates and unknown-owner files.

Contrast nearby cases instead of applying blanket bans:
- `~/.npm/_cacache` is redownloadable cache; `~/.npm/_npx` holds installed
  executables. Clean `_cacache` via `npm cache clean --force`; keep `_npx`.
- Active project scratch with running processes stays untouched; a 5-day-old
  tool-owned browser/test dir in `$TMPDIR` (`ctime >24h`, zero open handles) is
  dead scratch to remove.
- A container image backing a running/stopped container or lacking source
  stays untouched; superseded `localhost/*` builds from a live repo referencing
  zero containers are clutter to remove.

## Execute safely and report honest recovery

- **Remove cleanly:** resolve canonical paths, never target `/`, `$HOME`,
  `/tmp`, `$TMPDIR`, or a workspace root, never follow symlinks or pass
  trailing slashes on symlinks, never escalate with `sudo`, and re-check open
  handles before removal. Unlink directly (safe Python removal or guarded
  `/bin/rm`), not Trash (which keeps APFS blocks allocated until emptied).
- **Separate measurement layers:** report physical APFS free space before and
  after (`df -k /System/Volumes/Data`) and snapshot count. Keep logical `du`,
  inode-deduplicated allocation, engine prune bytes, and APFS free-space delta
  distinct — never sum them or claim exclusive host attribution during
  concurrent work.
- **Report concisely:** state before/after physical free space, what was
  cleaned (with rebuild commands for removed project outputs/dependencies),
  anything skipped and why, and only the remaining large space holders that
  genuinely need an owner decision. Suggest removing app or project data,
  archives, or backups only after the owning project's docs or owner confirm
  what they hold, when they can be deleted, and what removal would lose —
  names, age, and zero open handles do not show that (app data is open only
  while its app runs); otherwise report the holder and route retirement to its
  owner.
