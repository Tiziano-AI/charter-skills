# Move State and Recovery

A missing source is not proof of a move. A destination with the right
bytes can still be missing its resource fork, or the source may have
changed since the copy. Resume from what happened to each object, not
from the last line of the plan.

## Useful states

- **inventoried:** a current source inventory exists; nothing has moved.
- **classified:** taxonomy, naming, bundle, and review-queue decisions exist.
- **planned:** a root-relative move plan exists against a known inventory.
- **dry-run checked:** sources, destinations, root bounds, and collisions were evaluated without
  mutation.
- **partially applied:** some rows changed the filesystem before interruption or failure.
- **applied:** every reviewed row has a corresponding successful effect.
- **duplicate reviewed:** exact groups and survivors were decided; no removal is implied.
- **duplicate removed:** selected redundant paths were removed with a survivor mapping.
- **inspected:** structure, retrieval journeys, review queues, and affected dependencies were
  checked after movement.

Name the current state precisely. “Reorganization complete” is unsafe when the filesystem is only
inventoried or partially applied.

## Before movement

Before a substantial batch, record the intent **outside the moved tree**:

- resolved root and exclusions;
- inventory and taxonomy version used to generate the plan;
- root-relative operations, expected source identities and destinations;
- dry-run results and unresolved collisions;
- intended review queues;
- recovery location, snapshot, backup, or trash behavior if applicable.

## Record the actual move

Recheck sources, destinations, root bounds and link boundaries before each
batch. A dry run reserves nothing. Use a route that cannot overwrite an
unexpected arrival. Resolve an [occupied destination](duplicate-and-collision-policy.md)
before moving, not by guessing a suffix. Record each effect as it happens
alongside the intent, including intermediate paths and partial copies.

Within one volume a rename can preserve the object while changing its path.
Across volumes the copy and removal are distinct effects:

1. Establish the source identity and required metadata. Hash regular file
   contents before copying. For a bundle include the members and links the
   owning application needs.
2. Verify the destination against that original state. Check content digests
   separately from required extended attributes, ACLs, resource forks and
   bundle relationships. If the destination cannot preserve them, the copy
   cannot replace the original.
3. Only if the move includes source removal, exclude competing writers
   through removal and recheck both objects while they are protected.
   A last read followed by a delete is not an atomic conditional delete.
   If either object changed, verification is incomplete or a writer cannot
   be excluded, keep both and reconcile. An older verified copy is no
   reason to remove a newer original.

## Interrupted apply

First account for any mover or sync operation that could still finish.
Reconcile each planned row against the current tree and recorded effects.
Treat an unavailable volume as unknown, not empty.

- `moved`: source absent and intended destination contains the expected object;
- `still_at_source`: expected source remains unchanged and destination is absent;
- `collision`: intended destination is occupied by another object;
- `both_present`: inspect both objects; a copy may be partial, a new edit or an intentional replica;
- `missing`: both locations were inspected and neither contains the object;
- `changed`: source or destination exists but no longer matches the planned object;
- `unknown`: links, bundles, placeholders, or unavailable volumes prevent classification.

Continue only `still_at_source` rows whose dependencies and destinations
remain valid. Count established moves once. Reconcile other states separately:
when both paths exist after a copy, determine which step committed before
considering removal under the same conditions above. Never rerun the
original plan wholesale.

## Rollback

Build the reverse operation from the successful apply records and current filesystem, not by
swapping every row in the original plan. Process in reverse order when parent directories or name
reuse make order significant. Stop if:

- the old source path is now occupied;
- the moved file was edited or replaced;
- a bundle acquired new linked members;
- an application or sync service changed identity or metadata;
- content was permanently deleted without a recoverable copy.

When the old taxonomy itself caused the retrieval failure, rollback may restore bytes safely while
restoring a poor organization. Decide whether forward repair is less disruptive.

## Review queue lifecycle

Each queued item keeps its original identity, unresolved decision, observed signals, and possible
destinations. Close it through one explicit outcome: place, rename, relate to another artifact,
retain in a deliberate unresolved collection, exclude from this archive, or remove through a
separate disposition.

Track queue size and age. Repeated ambiguity of the same kind is feedback that the taxonomy or
inventory signals need revision.

## Duplicate removal recovery

The removal record should identify hash, kept path, removed path, and recovery location if one
exists. Recheck the kept copy before removing another path and after the batch. If the survivor is
wrong or damaged, restore from trash, backup, replica, or holding area. When none exists, the loss is
not reconstructable merely because the files once shared a hash.
