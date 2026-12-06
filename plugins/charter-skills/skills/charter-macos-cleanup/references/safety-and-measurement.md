# Safety verification and space measurement

## Verify active writers and lazy consumers

Before removing any project output, dependency tree, cache, or temp scratch,
verify two distinct risks:

1. **Active writers and open handles:**
   - Take one `lsof -nP` snapshot and filter by canonical path prefix (much
     faster than running `lsof +D` over large trees like `node_modules`), plus
     a `ps` check for active processes referencing the target or its project
     root.
   - Remember that running `lsof` as an ordinary user cannot see root-owned or
     other users' open file descriptors; treat entries owned by another user as
     unknown and skip them.
   - A live writer, running test suite, active agent session, or open file
     descriptor means **skip that candidate** — never kill processes, stop
     services, or force locks to make a cleanup succeed.
2. **Lazy installed consumers:**
   - A checkout or virtual environment can look idle while a launcher or tool
     loads it on demand. Passively inspect relevant registration locations when
     qualifying a project `.venv`, `node_modules`, or build output:
     - global shims and symlinks (`/usr/local/bin`, `/opt/homebrew/bin`,
       `~/.local/bin`, `pipx` / `uv tool` installations);
     - editable Python installs (`.pth` files or editable `direct_url.json`);
     - `~/Library/LaunchAgents`, `crontab`, shell startup / `.envrc`
       activation paths, Jupyter kernelspecs
       (`~/Library/Jupyter/kernels/*/kernel.json`), and IDE interpreter configs.
   - Never execute project hooks, scripts, or imports to resolve ambiguity.
   - Distinguish **provenance** from a **runtime link**: a non-editable
     `direct_url.json` records where a package came from, not an active runtime
     dependency; an editable install, symlink, `.pth` file, or wrapper script
     pointing into a target is a real consumer.

## Safe filesystem removal

- Resolve every target to an absolute canonical path and read the expanded
  target list back before deleting. Never aim recursive deletion at `/`,
  `$HOME`, `/Users`, `/tmp`, `/private/tmp`, `$TMPDIR` itself, or a
  repository/workspace root.
- **Avoid shell and symlink traps:**
  - Never pass a trailing slash on a symlink (`rm -rf link/` empties the
    symlink's target!). Verify each candidate is not a symlink before recursing.
  - Never expand unguarded variables into `rm` (`rm -rf "$d"/*` with empty `$d`
    becomes `/*`; use `"${d:?}"` or enumerate and delete in Python with
    explicit `is_absolute()`, `not is_symlink()`, and parent-containment checks
    and no `ignore_errors=True`).
  - Avoid mutating shell-wide glob options; prefer Python `Path.iterdir()` (which
    also sees dotfiles cleanly when splitting mixed trees, unlike default globs)
    and do not rely on zsh glob qualifiers like `*(N)` in environments that
    disable them.
  - Never escalate with `sudo` on `Permission denied` — skip and report.
  - For read-only caches such as Go's module cache, use the owner command
    (`go clean -modcache`) instead of `chmod -R` + `rm`.
- **Direct unlink vs. Trash:** on macOS, moving files to Trash on the same APFS
  volume keeps their blocks allocated until emptied. For verified, qualified
  cleanup meant to reclaim disk space, unlink directly (`/bin/rm` or safe
  Python unlink) rather than moving to Trash. Use Trash only when the user
  wants recoverable staging rather than immediate space recovery.
- **Mixed folders:** check for retained material inside a parent directory
  before removing it (`.git`, authored files, `test-results`,
  `playwright-report`, `*.xcresult`, `evidence`, `acceptance`, `releases`,
  `snapshots`). Split mixed trees and delete only qualified disposable children.
- If a target changes or becomes busy mid-cleanup, skip that candidate,
  continue independent targets, and report the partial state plainly.

## Honest macOS and APFS space measurement

Always keep these four measurement layers separate — never add them together:

| Layer | How to read | What it does and does not prove |
| --- | --- | --- |
| **Physical APFS free space** | `df -k /System/Volumes/Data` (1024-byte blocks) or `diskutil apfs list` | Real free space on the internal container. Compare before and after on the same volume; concurrent Mac activity affects the delta, so do not claim exclusive attribution. |
| **Foundation "important usage"** | macOS `volumeAvailableCapacityForImportantUsageKey` | Includes purgeable OS caches macOS *may* reclaim later — higher than physical free space and not interchangeable with it. |
| **Inode-deduplicated / logical tree size** | `du -sh` / `du -sk` or `stat` blocks | Shows bytes under a directory (deduplicating hardlinks within one `du` run), not guaranteed SSD recovery when APFS clones, cross-tree hardlinks, or local Time Machine snapshots pin those blocks. |
| **Engine-reported prune size** | `container system df`, `docker system df`, BuildKit prune output | Internal engine accounting; host disk-image allocation (for example OrbStack `data.img.raw` or `com.apple.container`) moves separately. |

If physical free space barely moves after removing gigabytes of files, check
`tmutil listlocalsnapshots /`: local APFS snapshots pin deleted blocks until
they expire or are deleted under proper authority.

## Common large holders to report, not delete

When disk space remains tight after safe housekeeping, check and report (do not
delete without separate owner decision) common high-volume Mac stores:
`~/.Trash` (blocks stay allocated until the user empties Trash),
`~/Library/Application Support/MobileSync/Backup` (iOS backups),
`~/Library/Developer/Xcode/Archives`, local AI model stores (`~/.ollama`,
`~/.cache/huggingface`, LM Studio models), downloaded browser runtimes
(`~/Library/Caches/ms-playwright`), container volumes, and agent session
histories or runtime databases.

**Versioned runtimes, toolchains, and shared dependencies** (for example
downloaded browser runtimes in `~/Library/Caches/ms-playwright`, language
runtimes, SDKs, or older Cellar kegs):

- **Verify real consumer pins before calling an older version spare:** a newer
  running instance and zero open handles on the older copy do not prove no
  installed client still requires it (for example, Playwright clients can pin
  different browser revisions in the same shared store; inspect what registered
  or installed consumers actually require, and prefer native stale-version
  cleanup once pins are cleared).
- **Converge instead of hoarding parallel versions:** when an older version is
  still pinned, do not treat keeping duplicate older copies as the default
  steady state:
  - *Abandoned, scratch, or unused consumer:* recommend retiring the stale
    consumer first, then reclaiming the old runtime.
  - *Live consumer on an outdated version:* recommend upgrading and converging
    the consumer onto the current shared version (or routing that upgrade to
    its owner) so the older copy can be removed.
  - *Genuine compatibility constraint* (a repository or tool that truly cannot
    upgrade yet): the only justified reason to keep an older version beside the
    current one — document it explicitly as an exception.
- **Keep the cleanup safety boundary intact:** a disk-cleanup pass still does
  not silently delete a version out from under a live consumer, remove
  installed tools, or rewrite another repository's lockfiles without authority.
  Name the exact pinning consumer and recommend retiring or upgrading it rather
  than silently breaking it or silently preserving bloat.

App or project data under `~/Library/Application Support/` or `~/.local/state/`
often belongs to a repository in the workspace: search workspace repositories
and docs for the path to locate its owner and retirement plan, checking
directory listings plus docs or owner confirmation rather than opening live
databases (which can create `-wal`/`-shm` sidecars). Treat identity material
(device registrations, keys, only copies) as unrecoverable.

## Reporting outcomes

Keep the final report focused on what changed and what still matters:

- Physical APFS free space before and after (with observation timestamp) and
  local snapshot count.
- Concise summary of each cleaned target, its separate before/after reading,
  and exact rebuild commands for any removed project outputs or dependencies.
- Anything skipped because of live activity, unsupported tool flags, or
  unresolved consumers, with the exact reason.
- Only the remaining large space holders that genuinely need an owner decision
  (why each was left untouched and roughly how much space it holds) — omit
  minor or already-clean areas.
