# Native owner routes

Use each tool's native route rather than deleting files inside its managed
store. Inspect live configuration and running state before cleaning, verify
unfamiliar subcommands with `--help`, and never start a stopped container
daemon or contact a remote builder during a local Mac cleanup. If an installed
tool does not support an operation, record it as a finding and continue the
other families rather than guessing a raw fallback.

## Package and tool caches

### npm
- **Route:** `npm cache clean --force` (native `--force` is npm's required
  confirmation flag; `npm cache verify` runs GC without emptying `_cacache`).
- **What it affects:** clears the effective `_cacache` directory (verify with
  `npm config get cache`). Preserves `~/.npm/_npx` and globally installed tools.
- **Check first:** confirm no active `npm` process is running. Skip `_cacache`
  only if an active `npm` run is in progress or a project explicitly pins
  `_cacache` as an offline cache; never skip `_cacache` merely because
  `~/.npm/_npx` exists beside it.

### pnpm
- **Route:** `pnpm store prune`
- **What it affects:** removes expired `dlx` cache entries, unreferenced
  packages in the content-addressable store (`pnpm store path`), and abandoned
  private package-manager/runtime installs. Referenced project files stay
  intact.
- **Check first:** confirm no active `pnpm` or `pnpm dlx` process is running
  and no external launcher or service relies on an unreferenced store path. On
  APFS, pnpm commonly uses clones or hard links, so physical SSD recovery can
  be much smaller than the store size drop.

### uv
- **Route:** `uv cache prune` (never pass `--force` to bypass in-use locks;
  reserve `--ci` for CI environments; do not substitute `uv cache clean` unless
  explicitly emptying the whole cache).
- **What it affects:** removes dangling cache entries, obsolete older cache
  schema directories (for example superseded `sdists-v*`, `simple-v*`,
  `wheels-v*`, `interpreter-v*` folders left across `uv` upgrades), and unused
  ephemeral cached environments (`environments-v2`, `builds-v0`) that `uv run`
  and `uvx` recreate automatically on demand. Standard project `.venv`
  directories using copy, clone, or hardlink mode keep their files intact.
- **Check first:** confirm no active `uv` process is running, check for
  `UV_LINK_MODE=symlink` or `link-mode = "symlink"` in `uv.toml` /
  `pyproject.toml` (pruning can break symlink-mode `.venv`s!), and check
  whether `UV_PROJECT_ENVIRONMENT` or centralized cached environments hold an
  environment that cannot be rebuilt. Never hand-delete subdirectories inside
  `~/.cache/uv` when `uv cache prune` is available.

### Homebrew
- **Route:** always preview with `brew cleanup -n` first.
  - Because `brew cleanup --prune=all` also removes older installed Cellar
    kegs (which a `.venv`'s `pyvenv.cfg` or linked binary may still point to),
    run `brew cleanup -n` and verify whether any listed keg is still referenced
    before removing old kegs.
  - To clean only redownloadable bottle/cask archives without removing older
    kegs, verify `$(brew --cache)/downloads` entries against intact Cellar or
    Caskroom receipts (keeping any unmatched archive whose origin is unclear)
    and confirm no `brew` process is running.

### Other language, package, and IDE caches
- **Python / JS / Conda / Go:** `pip cache purge`, `yarn cache clean`,
  `bun pm cache rm`, `conda clean --tarballs` (preview with `--dry-run`; leave
  extracted `--packages` caches alone unless you have ruled out symlinked
  environments missing from `conda info --envs`), and `go clean -cache -modcache`
  (never `chmod -R` + `rm` a read-only Go module cache).
- **Cargo & Gradle (exact cache subpaths only):** clean only
  `~/.cargo/registry/cache`, `~/.cargo/registry/src`, `~/.cargo/git/db`, and
  `~/.gradle/caches` — never touch `~/.cargo/bin` (installed tools) or
  `~/.gradle/gradle.properties` (credentials/config).
- **Other `~/Library/Caches`:** clean only directories whose owner and
  redownload route you recognize; arbitrary `~/Library/Caches` entries are not
  automatically disposable.
- **Xcode & Simulators:** check `~/Library/Developer/Xcode/DerivedData` (older
  inactive projects; split mixed trees to keep `.xcresult` or accepted
  baselines), old `~/Library/Developer/Xcode/iOS DeviceSupport` for OS versions
  no longer connected, and `xcrun simctl delete unavailable` for dead
  simulators. Never delete active booted simulator data or `Xcode/Archives`.

## Container engines and BuildKit

Never run `docker system prune`, `docker container prune`, `container prune`,
or any command that removes stopped containers or volumes, never use
`image rm -f`, and never edit engine disk images by hand.

### Apple Container (`container`)
- **Inspect first:** verify the service is already running (`container system status`),
  then read `container system df`, `container ls -a`, and `container image list`.
  Verify subcommand flags with `--help` on the installed release.
- **BuildKit cache & online block trim:** when the `buildkit` container is
  already running, check the installed `container` / guest `buildctl` prune
  command with `--help` to prune unused private BuildKit cache, and run
  `container clean buildkit` to trim writable root/block mounts online (skips
  read-only and VirtioFS mounts; never starts stopped containers).
- **Unused dev images:** match every image in `container image list` by digest
  and reference against **all** containers in `container ls -a` (running and
  stopped). Keep every image backing any container, any image referenced by
  project config or a user hold, and any image with no rebuild source
  (`RepoDigests` empty and build context absent). For verified unused
  superseded base tags and superseded local dev builds (keeping the newest tag
  per local repository when its Dockerfile/context exists), remove by explicit
  reference with `container image rm <ref>...`. Keep stopped containers and
  volumes untouched.

### Docker and OrbStack (`docker`)
- **Establish locality from local metadata BEFORE any daemon or Buildx call:**
  - Never run `docker buildx ls` to discover builders — `buildx ls` contacts
    every configured builder (including remote ones) before printing.
  - Check whether the local daemon is already running without starting it (for
    OrbStack, check `orb status` or local socket state rather than invoking
    `docker` commands that auto-boot the VM).
  - Read local Docker/Buildx metadata first (`~/.docker/config.json`,
    `~/.docker/contexts/meta/`, `~/.docker/buildx/instances/`) to resolve the
    active context, confirm it targets a local Unix socket on this Mac, and
    confirm every node of the selected Buildx builder is local. If locality
    cannot be established or a builder includes remote nodes, skip Docker and
    continue the other families.
- **Build cache:** once a local running builder is verified, inspect
  `docker system df` and prune unused private cache on that exact builder
  (`docker --context <local> buildx prune --builder <local> -f`; `-f` is
  permitted only after inspection; add `--all` only if no build is active and
  clearing all unused build layers is warranted).
- **Unused dev images:** inspect `docker --context <local> ps -a` and
  `docker --context <local> image ls --digests`. Keep every image backing a
  running or stopped container, any pinned image, and any `docker commit` /
  `docker load` image without a local Dockerfile/context. Remove verified
  dangling (`<none>`) and superseded local dev images by explicit ID/reference
  with `docker --context <local> image rm <id>...` (never `-f`). Keep stopped
  containers and volumes (`docker volume ls`) untouched.
- **OrbStack sparse storage:** OrbStack shares one sparse disk image across
  containers/VMs and reclaims freed space automatically. Measure host block
  allocation (`stat` / `du`) separately from logical size; do not invent guest
  `fstrim`, manual compaction, or VM restarts.

## Orphaned temporary and test scratch

- **Inspect first:** inspect `$TMPDIR` (typically `/private/var/folders/.../T`)
  and `/private/tmp` grouped by directory prefix, owner (`uid`), total size,
  entry count, and **newest `ctime` anywhere inside each directory tree**
  (archives and `cp -p` preserve old `mtime`s, so `mtime` alone can misclassify
  a freshly unpacked folder as old).
- **Qualify:** remove only directories that satisfy **all** of:
  1. Owned by your current user (non-root `lsof` cannot see root or other
     users' open handles — treat other-owned entries as unknown and skip).
  2. Positive evidence linking the prefix to a finished test runner, headless
     browser profile, or ephemeral sandbox (do not assume generic names in
     `/private/tmp` are junk without confirming their creator).
  3. Newest `ctime` in the tree is older than 24 hours.
  4. Zero open handles in a fresh `lsof -nP` check and no running owning
     process.
- **Keep:** anything `<24h` by `ctime`, anything with open handles or active
  processes, OS/launchd sockets, root/other-user entries, and unknown-owner
  directories.

## Idle project build outputs and dependencies

- **Common targets:** `.build` (Swift), `target` (Rust/Cargo), `dist` / `.next`
  / `node_modules` (JS/TS), `.venv` (Python), `__pycache__`, `.pytest_cache`,
  `.mypy_cache`, `.ruff_cache`.
- **Qualify before removing:** confirm all four:
  1. The matching project manifest sits beside it (`Cargo.toml` for `target`,
     `Package.swift` for `.build`, `package.json` for `dist`/`.next`/`node_modules`,
     `pyproject.toml` for `.venv`), and inside a Git repo `git ls-files <dir>`
     is empty and `git check-ignore -q <dir>` succeeds (never delete a tracked
     `dist/` or source directory).
  2. No active process or open writer in that project root.
  3. No lazy installed consumer points into it (see
     [safety and measurement](safety-and-measurement.md)).
  4. A lockfile exists (or capture `uv pip freeze` / `npm ls --all` in the
     report before removing), the required toolchain is installed, and no
     authored files or retained baselines/test evidence live inside the output
     directory.
- Always include the exact rebuild command (`uv sync`, `pnpm install`,
  `cargo build`, `swift build`, etc.) in the final report.

## Local Time Machine snapshots

- Local snapshots are recovery material. Delete them **only** when explicitly
  authorized in the current request or covered by the user's own standing
  disk-pressure rule. Never touch external backups.
- Check `tmutil status` (`Running = 0`) and `tmutil listlocalsnapshots /`.
  Prefer deleting oldest-first snapshots older than `tmutil latestbackup` when
  readable; if Full Disk Access blocks `tmutil latestbackup`, state that
  external backup age was not verified rather than assuming one exists.
