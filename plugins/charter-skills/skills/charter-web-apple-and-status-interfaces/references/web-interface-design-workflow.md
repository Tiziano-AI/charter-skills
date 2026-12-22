# Browser interaction

## Navigation and history

Keep scope, location and selected object apparent when they change an action's
meaning. Separate navigation, view switching, filtering, selection and mutation
even when the controls look similar.

Component memory suits temporary disclosure or hover; the URL suits durable
locations and query state worth sharing or reloading. Decide explicitly which
state should survive back/forward, a new tab and a return after interruption.

Prefer a real link for navigation so open-in-new-tab, copy-link and ordinary
browser behavior work. A client router should preserve those semantics.
Choose push versus replacement history according to whether the user expects
to revisit the previous state, not merely what avoids an extra entry.
Opening a result can push a new entry so Back returns to the filtered list
and its place. Refining a query can replace the current entry so Back
doesn't undo one keystroke at a time. Restore controls and results from
the same entry; keep private drafts out of URLs and referrers.

## Semantics and custom interaction

Use elements for their meaning: persistent labels for fields, descriptions for
help, associated errors for correction, headings for structure, tables for
row-column relationships and lists for collections. Placeholder text is not a
persistent field label.

Prefer native elements when they fit, and implement the applicable interaction
pattern when they do not: ARIA supplies no keyboard handling, focus management
or styling. The W3C
[ARIA practices introduction](https://www.w3.org/WAI/ARIA/apg/practices/read-me-first/)
explains this distinction and why examples still need browser and assistive-
technology testing.

For dialogs, choose modal versus nonmodal intentionally. Manage initial focus,
keyboard traversal, dismissal and a sensible destination afterward. That
destination may differ from the trigger if the trigger was removed or the
workflow advanced. Do not trap focus in content that is not modal.

Focus order must preserve meaning and operability; it need not mechanically
match pixel order when several logical orders work. Avoid CSS rearrangements
that make keyboard navigation jump between unrelated groups. See W3C's
[focus-order explanation](https://www.w3.org/WAI/WCAG22/Understanding/focus-order.html).

Provide alternatives to drag-only and gesture-only actions. Icon-only controls
need meaningful accessible names, and visible text when the action would
otherwise be guessed. Do not add a role that obscures useful native semantics.

## State ownership and concurrency

| State | Required design choice |
| --- | --- |
| Server data | Snapshot identity, freshness, invalidation and permission scope |
| Form draft | Dirty fields, validation, persistence and conflict behavior |
| Optimistic mutation | Operation identity, pending representation and reconciliation |
| Selection | Local versus cross-page scope, hidden selections and bulk-action meaning |
| Stream or background job | Durable identity, partial output, terminal result and return path |
| Route | Shareable meaning, history behavior and restoration |

Do not make a copied server object a second source of truth without a reason.
When a newer remote version arrives while a draft is open, decide how it is
compared or merged with the user's edits rather than which one silently wins.

**A late search and a late save need different treatment.** Associate a
search with its query and request generation. An older response must not
replace newer results, even if the visitor typed the same query again.
Aborting the obsolete request can save work; check its identity before
publishing either results or errors.

Now save draft A, open B, then let the save finish. Attach the receipt to
A's operation and the revision submitted, even though A is off screen.
B must not acquire a “Saved” label. Go Back and edit A before the response
arrives: the receipt still confirms only the submitted version. Keep later
edits dirty. A failed write likewise belongs to that attempt; roll back
only its optimistic changes, without discarding subsequent edits.

Optimism can help a recoverable preference toggle. For a payment,
publication or permission change, wait for the responsible system to
confirm the effect before presenting it as settled.
Client abort stops the corresponding browser operation; it is not proof that a
server-side effect was canceled. The browser contract is described by
[AbortController.abort](https://developer.mozilla.org/en-US/docs/Web/API/AbortController/abort).
After a lost reply, repeat a write that carries a key the server still honours,
or a `PUT` of the same whole record that nobody has edited since.
[Idempotent](https://www.rfc-editor.org/rfc/rfc9110.html#section-9.2.2) means
that repeating it alone adds nothing. It doesn't stop a delayed original from
landing after a newer version, even when the repeat got a reply. Send a
revision or [`If-Match`](https://www.rfc-editor.org/rfc/rfc9110.html#section-13.1.1)
so the server can refuse the older one. A 412 after a lost reply can mean your
own first write landed: read the record before reporting a conflict. For a
write that would take effect again, look up the original by its operation ID
instead of sending another to find out whether the first one worked.
Use [status design](../status-interface-design.md) to decide what a pending,
lost or confirmed receipt lets the person do, independent of whether the
starting page is still open.

## The interaction around a transition

A background refresh need not blank a usable page. Keep correct form values
after validation or service failure. Show actionable field errors, and a
summary when the form's size makes locating them difficult. Do not rely on
color alone.

Disabled, hidden and unavailable have different meanings. Withhold irrelevant
actions; explain unavailable actions when the reason helps users proceed.
Remember which operation failed, not which advice to display. In the
[room comparison](authored-compositions.md#fieldwork-identity-inside-a-working-comparison),
Download can preserve a selection after a failed save, but not after the
visitor clears it. Derive the advice and button availability together as
the selection changes.

Navigation or reload during background work requires a product decision: does
the work continue, where is its result, and how does the user find it again?
A spinner disappearing is not a terminal state.

## Responsive and inclusive behavior

Preserve content hierarchy when text wraps or a value needs truncation. If
truncation is necessary, give the complete value an accessible route.

Reorder by task priority, not loyalty to desktop columns. For a table on a
narrow screen, choose explicitly between scrolling comparison, priority
columns, row detail or another representation; do not discard the relationship
people need to inspect.

Keep fixed or sticky regions from occluding content and focus. Account for
zoom, text enlargement, safe areas and software keyboards where applicable.
Test text enlargement by raising the browser's default font size, which also
moves breakpoints written in em; overriding the root size in the page does
not. A display line with a rem minimum can break inside its words at a large
text setting: cap that minimum by the viewport so the line still fits.
Pointer-dense controls and touch targets have different costs; support the
actual input context rather than adding empty space everywhere.

Exercise the affected keyboard path. Inspect accessible names, roles, values,
focus and announcements for custom or asynchronous interaction. Automated
accessibility checks find some defects, not complete usability or conformance,
and the browser and assistive-technology combination matters.

## Performance at the point of use

Preserve useful content during refetch, reserve media dimensions to avoid
layout shift, and defer work that is not yet needed. Virtualization complicates
focus, measurement, find-in-page and nonvisual traversal; use it for an actual
scale problem and keep access to the collection's meaning. Debounce
queries where appropriate; do not debounce a consequential action into
ambiguous delivery.

Measure the affected interaction with representative data. A fast initial page
can still have a slow first action, and a development preview's timing may not
represent a production build.

## Rendered checks

Inspect the real route and the transitions that changed. Choose the viewport,
input, content and failure cases that can expose a defect rather than a generic
matrix, and look for occlusion, layout shift, unexpected scroll regions,
clipped content, focus loss, stale state and broken history.

If the problem is how the screen is arranged, see [web composition](../web-interface-design.md#composition-follows-the-work).
If unrelated screens keep getting the same look, compare the
[treatment with the subject](visual-character.md#when-a-familiar-treatment-fits).
