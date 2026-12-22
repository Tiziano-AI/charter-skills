---
name: charter-web-apple-and-status-interfaces
description: Design or repair a website, web app or native Apple interface, or fix
  misleading progress, outcomes and controls in a GUI or CLI. Covers browser history,
  drafts and focus, accessible input, responsive composition, Apple windows and commands,
  and terminal-only status. Reporting a stuck operation is not recovering it.
metadata:
  content_version: charter-web-apple-and-status-interfaces@2026.12.22.0
---
# Charter · Web, Apple & Status Interfaces

Start where the person acts. A page that looks like a Mac window still has
browser history. A terminal watcher needs neither platform's layout advice.
One control can raise two questions: where does an edit go when the visitor
leaves the page, and what would justify telling them it was saved?

## Browser interaction

For Back, lost drafts, late replies, keyboard input or dialog focus, go
straight to [browser interaction](references/web-interface-design-workflow.md).
A link gives a place an address people can copy, revisit and open elsewhere;
a button acts. Put shareable filters in the URL and keep private inputs out.
Keep a pending edit with the object and version it belongs to. Follow the
affected route with the real input method: a screenshot can establish the
crop, not that Back restores the work. A history repair needs no art direction.

## Web composition

For a new arrangement, use [web interface design](web-interface-design.md).
A printmaker's portfolio might put an impression beside its inked block.
An edition comparison needs dimensions and prices aligned *across* works.
A grid of handsome cards can serve the first and destroy the second.

Where the look is open, compare materially different first views rendered
with real content. Look at what leads and what survives a narrow screen,
long labels and zoom. Use [visual character](references/visual-character.md)
to translate the subject into type, colour, imagery and motion. For buttons
that disagree despite sharing a component, trace the geometry through the
[visual system](references/visual-system.md), including the parent layout.
The [composition studies](references/composition-contrasts.md) show how a
change in purpose reverses a choice. The [working examples](references/authored-compositions.md)
show how to build a spread or table and adapt it when it no longer fits.

## Native Apple interaction and appearance

When choosing a scene or container, use [native interface design](apple-interface-design.md)
to match [object relationships](references/design-principles.md) to
[platform input](references/platform-adaptation.md). A sheet can hide the
reference needed for a comparison. Two windows can share a manuscript
without sharing its insertion point. A command acts on the active object,
not the last one a background task touched.

Keep system behavior where people rely on it. For a custom instrument,
start with [focus, keys and VoiceOver](references/native-identity.md#building-the-custom-moment-so-it-stays-native):
can someone adjust the same value without dragging? Exercise the interaction
on its platform, including its nonvisual names and actions. If larger text
pushes a command out of a toolbar, give it a reachable home.

- For work split between quick capture and sustained editing, use the
  [Mac companion](references/macos-companion.md); for a conversation, its
  artifacts and jobs that outlive a turn, the [assistant workbench](references/assistant-workbench.md).
- For implementation, see [SwiftUI](references/swiftui.md) for command
  targets and scene state, [UIKit](references/uikit.md) for the active scene,
  [AppKit](references/appkit.md) for responders and restoration, and
  [windowed visionOS](references/visionos.md) for spatial input and placement.
  Before wiring speech or realtime capture to a view, read
  [callback and teardown contracts](references/callback-and-realtime-contracts.md).
  Confirm unfamiliar declarations against the [target SDK](references/official-sources.md).
- For an open look, [native identity](references/native-identity.md) and
  [visual references](references/visual-reference.md) show what the app
  can draw for itself. Compare the [order counter's](references/order-counter.md)
  single ticket read at arm's length with the [crate library's](references/crate-library.md)
  dense table read against a reference track. Use [native craft](references/native-craft.md)
  for type, density and words, [symbols](references/icons-and-symbols.md)
  for optical weight and meaning, and [glass composition](references/liquid-glass-composition.md)
  for elevated controls over changing content.

## Status on screen or in a terminal

When a label, progress indicator or control might make someone wait, cancel
or retry, use [status design](status-interface-design.md). Which attempt,
observed by whom and when? If the print monitor disconnects, “10 sheets
confirmed; current progress unavailable” preserves what was counted without
claiming the press stopped. A percentage also needs a known total.

For stale results, cancellation races, partial failures and announcements,
use [state reasoning](references/status-interface-design-workflow.md).
Announce a completion once, without stealing focus or relying on colour.
When a reply is lost, keep the draft and let what a repeat would do decide the
screen. Repeat without asking when that can neither act twice nor overwrite a
later edit. A message or payment may already have gone out: find out about the
first one before sending a second. The executor must enforce the same limits
as the view.

In a pipe emit complete records without animation or colour. A requested
status report goes to stdout; incidental progress goes to stderr. The report
can succeed even when the job failed. Follow the command's exit contract.

## Where the job changes

Recovering the effect of an interrupted operation belongs to
`charter-workflow-recovery`; designing a machine schema or exit contract to
`charter-agent-tool-design`. For a status report on projects across agent
sessions, use `charter-session-status-coordination-and-wind-down` to find
the evidence. Give `charter-3d-and-visual-production` the crop, safe area
and receiving sizes for new imagery; judge the result in the layout.
`charter-game-design` owns the player decision a cue must support; focus in
the pause menu belongs here.
