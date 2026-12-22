---
name: charter-macos-cleanup
description: 'Mac disk cleanup and housekeeping: reclaim space from package and build
  caches, superseded unused dev container images, orphaned temp scratch, and idle
  rebuildable build outputs without breaking active or lazy consumers. Not duplicates,
  models, histories, volumes, installed tools, or data retirement.'
metadata:
  content_version: charter-macos-cleanup@2026.12.22.0
---
# Charter · macOS Cleanup

“What’s taking up space?” calls for inspection, not removal. For a cleanup
request, find the large consumers and reclaim what you can establish is
disposable. A cache entry you can download again and a browser a launcher
loads on demand may sit side by side. Size, age and no open handles do not
tell them apart.

## Start with the space the Mac can actually use

Measure physical free space on the affected APFS volume and count local
snapshots **before** cleaning. Use [safety and measurement](references/safety-and-measurement.md)
for those readings, the consumer checks and the operations below. Reuse an
existing workstation inventory when available, then investigate the large
stores it identifies. A directory can shrink by gigabytes while shared
blocks or snapshots keep host free space nearly unchanged.

Resolve [what owns the bytes](references/owner-routes.md) before choosing a
tool. For containers, establish from local evidence that the engine is
already running here and every selected builder node is local **before**
contacting Docker or Buildx. Even discovery can contact remote builders or
start a VM. Skip ambiguous targets and continue with independent ones.

## What qualifies for cleanup

Check current evidence for each target, including ones an earlier pass
skipped. A live writer, open file or session still using a tree rules it
out. Also check for **lazy consumers**: a global shim, editable install,
LaunchAgent, notebook or IDE may load an idle environment tomorrow. Do
not run project hooks, kill work or force a lock to settle the question.

Within the requested scope, use the matching operation in the safety
reference once its conditions hold:

- **Package, tool and build caches** that the owner can recreate without
  breaking an installed tool or offline consumer. Use the native route,
  not manual surgery in a managed store.
- **Unused, superseded local dev images** with a rebuild or pull source.
  Keep pinned images, every running or stopped container and its backing
  images, and the newest local build per repository. Inspect the whole
  affected set; a dangling tag does not make an image disposable.
- **Orphaned test or temporary scratch** owned by the current user, with no
  live process or handles. Identify what made it and establish that the job is
  over, with nothing kept for use, recovery or evidence. With direct evidence
  that it ended, its age doesn't matter. With only indirect evidence, the newest
  `ctime` across the tree must also be older than 24 hours. Age alone never
  proves that a job is over.
- **Idle project builds and dependencies** with a matching manifest, no
  tracked or authored material, no active or lazy consumer and a verified
  rebuild path. Preserve baselines, results and recovery files even in
  an ignored directory. Record the rebuild command.

## What stays

Leave source, repositories and worktrees, documents and correspondence,
databases, agent histories, retained test or release evidence, recovery
material, volumes, VMs, downloaded model weights, installed apps, tools
and runtimes, duplicate collections and unknown owners out of housekeeping.

Before recommending a pin change, distinguish what keeps a copy installed
from what still needs it. A store can discard a browser when its last
registration goes, even if an unregistered project launches it on demand.
Recommend that the project's owner secure continued access or switch to
a tested replacement before the registration goes. Keep parallel versions
for a real compatibility requirement and say what it is. Data retirement
and changes to other projects need their own authority.

Local Time Machine snapshots need specific approval or an applicable
standing disk-pressure rule. Never touch external backups or a snapshot in
use. For a collection that needs organizing, use `charter-archive-reorganization`;
for swap, heat or memory pressure use `charter-system-and-mac-diagnosis`.

## Report actual recovery

For a mixed folder, name what would go and what stays. Size the proposed
removal from the inventory or a simple measurement where practical. If
only the whole folder was measured, say the removable amount is unknown.
The size of the files isn't a prediction of space recovered.

After cleanup, compare physical free space on the same volume before and
after. Keep that net change separate from file, folder and tool totals.
Say what you cleaned, how to rebuild removed outputs, what you skipped
and why.

Surface large remaining decisions. Also report confirmed, avoidable pins
you find, even for a small copy. Name the project, the upgrade or
retirement that would release its pin and who owns that change. Group
related pins. Another registration can keep a copy installed after its
last user moves on.
