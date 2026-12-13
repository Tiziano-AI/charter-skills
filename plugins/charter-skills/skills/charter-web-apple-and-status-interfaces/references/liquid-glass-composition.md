# Liquid Glass composition

Use material to clarify controls and their relation to content. A request for
richer translucency does not imply that every surface should become glass.
For a custom instrument's keys, focus and nonvisual actions, start with
[the interaction](native-identity.md#building-the-custom-moment-so-it-stays-native).

## Material and sampling

Start with the system component that owns the interaction. Standard bars and
presentations already coordinate appearance, geometry and accessibility.
Custom glass is useful for an elevated control or group not served by them.
Apple's HIG places Liquid Glass in the functional layer of controls and
navigation above content; standard materials differentiate within content.
That distinction does not require a task-focused content surface to become
translucent.

Consider what the material samples, not just the foreground color. Dynamic
media, text behind controls and adjacent glass can change legibility. Related
custom elements may need a shared container so sampling and merging are
coherent; unrelated actions should not become one visual group merely because
morphing is possible.

- Regular glass suits ordinary elevated controls.
- Clear glass can keep media visible behind a compact overlay, but needs
  inspection against the actual range of content.
- Tint can signal emphasis or state. Choose emphasis by meaning; there is no
  universal numerical quota for tinted controls.

Avoid stacking independent blur and glass layers to imitate a native material.
When content or grouping is unclear, another effect usually amplifies the
problem. A stable contrasting support may be more useful than maximum
transparency.

## Grouping and continuity

Keep persistent commands, contextual actions and transient presentations
distinguishable. Shape, spacing and placement should establish the relationship
before motion does. Container-relative corners can preserve nesting as sizes
change.

Choose motion for the transition: appearing, expanding, replacing or moving.
Source-anchored motion helps when the origin explains the destination.
A detached presentation can still be appropriate when it has no meaningful
source control. Avoid motion chains that compete with the work.

Custom interaction needs visible rest, focus, activation and disabled states
where applicable, but not an identical four-state animation protocol for every
control. Reduced motion and transparency should preserve meaning rather than
become a degraded afterthought.

## Three ways to group elevated controls

These [SwiftUI fragments](swiftui.md#custom-liquid-glass) illustrate material
and placement, not complete controls. The app supplies the views and actions.
Check availability in the selected SDK.

**A floating cluster.** If the actions apply to the nearby object and no
standard bar or menu fits, keep them close to it. In this example the
toggle stays in place as Edit and Share appear above it. The containing
layout needs to anchor the stack at its bottom edge.

```swift
@Namespace private var glassNamespace
@State private var expanded = false
@Environment(\.accessibilityReduceMotion) private var reduceMotion

GlassEffectContainer(spacing: 28) {
    VStack(spacing: 12) {
        if expanded {
            Button("Edit", systemImage: "pencil", action: edit)
                .buttonStyle(.glass)
                .glassEffectID("edit", in: glassNamespace)
                .glassEffectTransition(.materialize)

            Button("Share", systemImage: "square.and.arrow.up", action: share)
                .buttonStyle(.glass)
                .glassEffectID("share", in: glassNamespace)
                .glassEffectTransition(.materialize)
        }

        Button(
            expanded ? "Hide actions" : "Show actions",
            systemImage: expanded ? "xmark" : "plus"
        ) {
            withAnimation(reduceMotion ? nil : .bouncy) { expanded.toggle() }
        }
        .labelStyle(.iconOnly)
        .buttonStyle(.glassProminent)
        .buttonBorderShape(.circle)
        .glassEffectID("toggle", in: glassNamespace)
    }
}
```

If the expanded cluster covers the work or hides the primary action, move
secondary choices into a menu. Global actions belong in a toolbar rather
than beside one object.

**An overlay on media.** For photos, video or maps, keep controls compact.
Use clear glass only if the labels remain legible across the actual media.

```swift
ZStack {
    mediaView

    controls
        .padding()
        .glassEffect(.clear, in: .capsule)
}
```

**Related controls farther apart.** When spacing prevents controls that
belong together from reading as one family, consider
`glassEffectUnion(id:namespace:)`. If they act on different objects, the
gap may be telling the truth; keep the separation.

## Reading the result

Inspect light, dark and colorful frames of moving content. Check whether
focus, press, selection and disabled states remain distinct, whether opening
the controls obscures the work, and whether the grouping holds with larger
text, Reduce Transparency, Increase Contrast and Reduce Motion. A still
frame can calibrate appearance, not show whether controls stay legible in use.

If the design feels detached, fix placement and grouping. If contrast fails,
fix foreground/background separation. If motion disorients, simplify the
transition. Do not keep adjusting tint to compensate for the wrong hierarchy.

## Official foundations

- <https://developer.apple.com/design/human-interface-guidelines/materials>
- <https://developer.apple.com/videos/play/wwdc2025/219/>
- <https://developer.apple.com/videos/play/wwdc2025/356/>
- <https://developer.apple.com/videos/play/wwdc2025/323/>
- <https://developer.apple.com/videos/play/wwdc2025/284/>
- <https://developer.apple.com/videos/play/wwdc2025/310/>
- <https://developer.apple.com/design/human-interface-guidelines/accessibility>

Consult the current framework authority in [official sources](official-sources.md)
for implementation and availability. The [linked official examples](visual-reference.md)
illustrate older material examples, not current API behavior.
