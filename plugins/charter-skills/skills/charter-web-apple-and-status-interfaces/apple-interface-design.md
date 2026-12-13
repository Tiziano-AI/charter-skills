# Apple Interface Design

Native quality comes from making the platform's structures serve the person's
work. Windows, navigation, commands, focus and material teach people where they
are and what an action will affect, and people expect them to behave the same
in every app. System components carry that learned behavior, so an app's
character comes first from its content and from the interactions particular
to its work; a familiar control is customized where the work gains something
and its meaning, placement and behavior stay recognizable. Apple styling cannot
rescue the wrong container, and a distinctive app need not abandon native
behavior.

This chapter covers iOS, iPadOS, macOS, watchOS, tvOS and windowed visionOS.
For an Apple-inspired web page, use [browser interaction](references/web-interface-design-workflow.md)
for history and focus, [web design](web-interface-design.md) for composition.

A question about one API needs no container analysis. Start with the
[framework](#let-lifecycle-choose-the-framework-seam) and the
[selected SDK](#take-api-names-and-availability-from-apple-and-the-sdk).
A repair keeps the established type, color and voice unless the defect
concerns those choices.

For a custom instrument, start with [how it works](references/native-identity.md#building-the-custom-moment-so-it-stays-native).
Can the person reach the scrubber, hear its current value, change it by
one step and continue past it? The choice of material won't answer that.

## Choose a place that preserves the relationship

Choose [structure](references/design-principles.md) and
[input](references/platform-adaptation.md) together. A comparison needs its
reference in view; a TV remote needs a predictable focus path between the
items, including where focus returns after a choice.

Look at how the person's objects relate. Peer destinations suggest tabs;
hierarchical browse and detail suggest a stack or split view; independent
documents may benefit from simultaneous windows. An inspector follows a selected
object's properties. A sheet concentrates a bounded dependent task, but is a poor
home for work requiring continuing access to what it covers.

The structure has a cost as well as a benefit. A permanent sidebar spends space
and attention when the task has no meaningful hierarchy. A menu-bar popover is
excellent for a glance or quick capture, but sustained editing needs a place
that stays open. Choose the native container from the relationship, not from
the product category or a familiar screenshot.

Shared data and scene-local selection, drafts, navigation and focus have
different lifetimes. Two windows can show the same document without sharing a
cursor. Menu commands must act on the intended active object. Restoration
reconstructs a useful place in the work; appearing again must not repeat the
operation that brought the person there. Closing a window, quitting an app and
stopping background work are separate choices whenever the implementation
makes them separate.

For a [Mac companion](references/macos-companion.md), separate quick capture
from the work that needs a persistent window. For an [assistant workbench](references/assistant-workbench.md),
give the artifact a place to edit outside the chat. Stopping speech needn't
stop the job, any more than closing the window does.

Touch, pointer, keyboard, Pencil, crown, remote and spatial input change reach,
precision, focus and available attention. A device label or orientation is only
a proxy for the actual scene geometry. Desktop comparison can need dense
simultaneous panes; a watch interaction can need glanceable completion; TV
navigation is organized around focus rather than touch.

Accessibility changes the viable structure, not just final styling. Text
enlargement may turn a toolbar into overflow; keyboard traversal needs a stable
order and destination; nonvisual names and values must carry the distinction
the pixels communicate. An automation snapshot does not establish the assistive
interaction. Workarounds that change accessibility semantics also change what
assistive technologies receive, so preserve the person's ability to navigate,
act and copy where the task needs it. Reduced motion should preserve continuity
without requiring the animation. A clipped action under larger text is lost
capability, not cosmetic variance.

Search is also structural: corpus, scope, suggestions, result destination and
return path determine where the field belongs. Combining search and commands
can be efficient when finding an object remains distinguishable from acting
on it.

## Make hierarchy tangible

Content, controls and temporary presentations need recognizable relationships.
Placement, typography, spacing and grouping establish them before tint, glass
or motion. A compact symbol works when its meaning is familiar; text is better
when a mode, scope or consequence would otherwise be guessed.

For a concrete browse–act–return construction, the
[order counter](references/order-counter.md) contains an offline SwiftUI app,
native renders and an exercised status change. Its wide split view and compact
stack keep the same order identity while changing what is visible together.
Use it to follow state ownership, routing and command scope. The
[crate library](references/crate-library.md) is its dense counterpart: a
sortable table read against a reference track and designed for keyboard use.
Both are small fixtures exercised through their own menus; they demonstrate
those relationships, not every production density, appearance or assistive
interaction.

When a surface feels detached, examine placement and grouping before adding
blur. Standard bars and presentations already coordinate material and
accessibility. Use [Liquid Glass composition](references/liquid-glass-composition.md)
when an elevated group needs its own material over moving content. A frame
of that content can suggest a direction; it cannot tell you whether the
label stays legible when the picture changes.

## Spend identity in the content

Look at what people already read and handle, what they call it and what
their hands and eyes are doing. A sailor can scrub a tide curve to see how
high the water will be at a particular hour. A handwriting lesson needs
the learner's actual stroke and its correction under the Pencil. Drawing
either inside familiar navigation leaves the system's Back, search and
settings doing what people expect.

For an open direction, use [native identity](references/native-identity.md)
to choose what to draw or let people manipulate. Compare its
[defaults and alternatives](references/native-identity.md#defaults-and-the-move-each-displaces)
if the result could serve any app in the category. [Visual references](references/visual-reference.md)
can settle an appearance question, not how the interaction behaves.
A camera may put its character into the controls themselves. A library
may put it all into the precision of the table.

On the plan and again in the running build, ask what a sibling brief would
change, and what would feel foreign to someone at home on this platform.
Keep conventions that serve both briefs; keep a departure where it improves
how this subject is handled. A repair needs only the affected interaction,
not a new direction.

Where the person is choosing the look, show distinct treatments of the
key screen before building on that choice. For generated takes, give
`charter-3d-and-visual-production` the real content, its placement and the
interaction it must leave legible. Take type, color, imagery, material and
the way content is drawn from the chosen take. Navigation and controls come
from the object relationships above, which a generated screen does not know.
Where the choice is yours, commit to a direction and say which and why.

## Craft that carries the identity

[Native craft](references/native-craft.md) gives the platform scales, API
mappings and conventions for type, color, density, copy and feedback.
Choose the type role for the task: a condensed width saves space but
doesn't align figures; `monospacedDigit()` keeps a changing number from
jittering. A resizable table can serve keyboard comparison better than
touch-sized rows. Keep frequent commands discoverable in menus and preserve
standard shortcuts.

The product supplies the action's verb. Carry it through the button, menu
and Undo title: **Mark as Ready**, **Undo Mark as Ready**. See
[icons and symbols](references/icons-and-symbols.md) for familiar metaphors
and optical weight; keep words where a symbol could conceal the consequence.

Use the [screen checks](references/native-craft.md#checking-a-native-screen)
that can reveal a problem. The primary action should still read as primary
when its tint disappears in an inactive window. A custom accent has to
carry the text on it in dark mode and Increase Contrast too. Check the key
figure and action at the largest supported text size and in compact and wide
layouts. Judge material with Reduce Transparency as well as over live
content; an app's own bitmap render can substitute flat fallbacks.

## Let lifecycle choose the framework seam

[SwiftUI](references/swiftui.md) can route commands through the focused
scene. [UIKit](references/uikit.md) ties geometry to the active scene and
window. [AppKit](references/appkit.md) covers responder behavior and
window restoration. [Windowed visionOS](references/visionos.md) has its own
spatial input and placement. Start with the framework that owns the
capability. Bridge a specific gap without creating two owners of the same
state; hosting a view does not erase the host's lifecycle responsibilities.

A UI object's callback is not necessarily delivered in UI isolation. Delivery
queue, actor isolation, cancellation and resource lifetime can decide whether
the design works; for speech, audio capture or another realtime callback, read
[callbacks and audio](references/callback-and-realtime-contracts.md) before
wiring results into the interface.

## Take API names and availability from Apple and the SDK

Interaction guidance does not establish the current API surface. When
Apple's agent skills are available for the framework and task, use their
applicable API guidance. Check a symbol you recalled rather than read against
the selected SDK before depending on it:
`xcrun --sdk <iphoneos|macosx|xros> --show-sdk-path` locates the SDK, and its
frameworks' `.swiftinterface` files or headers give each declaration with its
availability; when the project builds, a build or typecheck is that check.
Related frameworks can expose the same idea through different declarations;
a plausible spelling borrowed from one is not an API in another. HIG informs
interaction; SDK declarations and applicable release notes govern
implementation.
[Official sources](references/official-sources.md) shows where to search and
how to typecheck a snippet. Its bundled verifier checks links, session titles
and asset presence, not the API or the running interaction.
