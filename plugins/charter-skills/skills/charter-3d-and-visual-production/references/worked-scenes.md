# Worked scenes: form, place and performance

## Translate evidence into a committed direction

These examples show how evidence changes the choices; none is a look to
transplant to other subjects. The manifold and the bird are hypothetical
briefs. The frontage is a bundled study of two ways to show the same model.

### An unhandled manifold, not distressed machinery

Suppose the drawing and process information distinguish a cast body, a cluster
of bored ports and faced mounting surfaces. Make that relationship the subject:
one continuous mass feeding the precise port group. Preserve port spacing and
fits. Put the camera just high enough to show the port mouths and their depth,
with a broad reflection turning across the cast body and a sharper boundary at
the faced surface. Keep the palette close to the actual substances and markings.
The as-made casting texture and machined finish differ at their own scales;
scratches would add a history this brief does not contain.

In the plan and first rough render, ask whether changing only the label would
make this an unrelated enclosure. If so, check whether the port grouping,
negative spaces and finish boundaries actually carry the reading. When the job
is instead a standardized catalogue comparison, a shared camera and lighting
rig can be the correct way to expose those differences. A cutaway explaining
flow needs a different view and representation from either beauty shot.

### A crowded “SALÓN RECREATIVO” frontage, from the street and in the showroom

The frontage is invented and documents no real place: the arcade, its street
and its history of refits were made up for this study from what seaside
arcades of this kind accumulate. Compare what you notice on the walk to the
door with what you can inspect from above.

![Lit signs reflected in the paving beside a staged showroom view of the same model from above](../assets/arcade-frontage-study/directed-and-default.jpg)

[Arriving on foot at dusk](../assets/arcade-frontage-study/directed.jpg) ·
[staged showroom comparison](../assets/arcade-frontage-study/default.jpg) ·
[native scenes](../assets/arcade-frontage-study/arcade-frontage-study.blend) ·
[build script](../scripts/build_arcade_frontage_study.py) and
[the parts module it imports](../scripts/arcade_frontage_parts.py) ·
[sources, licences and render settings](../assets/arcade-frontage-study/SOURCE.md)

What was collected from the kind of place: sign bands added over decades and
never taken down, each in the lettering and light of its decade; failures
nobody repairs; wet promenade paving after rain; a neighbouring unit closed
with its shutter left half down; balconied flats above the ground floor. The
model carries them as particulars, not texture. A 1958 sign-writer's panel,
BILLARES · FUTBOLINES, still has its gooseneck lamps. A 1972 blade sign spells
JUEGOS in pink tube inside a border of bulbs. A 1986 backlit lightbox,
SALÓN RECREATIVO, is screwed over the lower edge of the painted panel. A 1994
bulb run frames the opening, a 2015 LED board says ABIERTO and a later neon
"Bar" hangs on the far pier. The E of JUEGOS is dead, one gooseneck lamp has
blown, one tube in the lightbox has failed and a few bulbs in every run are
out. The piers keep their 1970s glass mosaic, and the neighbour's shutter
carries a SE ALQUILA bill.

Those particulars decided the street view:

- **Arriving on foot.** The camera stands at 1.5 m, 15 m from the door and 30°
  to the frontage, with a 35 mm lens (54° across), level, with lens shift
  keeping the verticals upright. From there the blade sign, the lightbox and
  the painted panel stack in depth and overlap one another, the half-down
  shutter frames the near side and the promenade recedes beyond.
- **Eras that overlap.** Each layer keeps its own letterform and its own way of
  making light: lamp-lit paint, tube, backlit acrylic, bulbs, dot LEDs. The
  newer layers cover part of the older ones from this viewpoint, and every
  word stays readable, accent included.
- **The signs light the scene.** There is no lamp the place does not own:
  light comes from the signs, the fluorescent interior and its cabinets, a few
  lit windows, the portal's stair light and the dusk sky. The gooseneck lamps
  that light the painted panel belong to the 1958 sign. The value grouping
  follows those sources: warm light pools at the frontage and on the ground in
  front of it, and the street and upper floors fall back to a cool dark.
- **Tubes that hold their colour.** Tubes and printed lettering sit near 1 in
  scene-linear after exposure under AgX, so they stay pink, green and red;
  in the render, before JPEG encoding, none of their pixels reached 255 in any
  channel. The bulbs and the white acrylic are the parts allowed to go to white.
- **A few dead.** The failures are modelled as unlit tubes, a blown lamp and
  dark bulbs, and kept few enough that the lettering still reads.
- **Wet paving taking the colour.** The flags have a thin wet film, water in
  the joints and standing puddles, so the lit opening and the signs reach
  towards the viewer as coloured streaks.
- **Materials that differ.** Glossy mosaic, streaked galvanised shutter, worn
  paint, matte render and a mirror-tiled interior each keep their own response.

The showroom keeps the frontage geometry. It borrows Blender's factory
camera angle and 50 mm lens, pulling back until the frontage fits (about
15 m up and 24 m away). The lighting is staged for the comparison: a broad
warm key and cool fill against a grey sweep. The signs are off and the
materials share a roughness of 0.5. The balcony railings and the depth of
the entrance stand out, but the lettering reads as printed shapes on unlit
boxes. The pools of coloured light no longer lead you across the paving.

The showroom view suits a catalogue comparing the shape of several shopfronts.
To compare their finishes, keep the rig but restore the different surfaces.
A measured elevation of the signs would want a frontal view and even light.
For the street view, ask a different question: could the same scattering of
colour and a warm/cool rig stand in for any night street? If so, recover the
particulars of this frontage, its spacing, depth, sources and failures,
instead of adding more small lit objects.

Rebuild from the package directory with
`blender --background --factory-startup --python-exit-code 1 --python scripts/build_arcade_frontage_study.py -- --output /absolute/path/to/new-frontage --renders`.
The native file opens on the directed scene; the showroom scene links the same
mesh and curve data with object-level material copies, and the directed scene's
`broken` property lists what has failed.

### A boastful folded-paper bird

Suppose a character is made from a printed wrapper whose pattern crosses a
fold, with an unprinted underside visible at the wing. Let that fold logic and
the proud chest-to-beak angle carry its identity. Cut edges stay sharp; creases
turn the planes; the print stays attached across them. Broad light can keep
the paper planes readable without giving every fold a glossy rim. Exaggerate
the chest and held chin-up pose rather than adding skin-like texture.

Block the whole action: the chest leads, the head catches up, a held pose lets
the boast register, then a quick foot stamp breaks it; the tail follows and
stops. Watch the equal-time spacing and support, not only the smoothness of the
curves. Would a hesitant companion receive the same pose and timing with a
different colour? Change the performance if it would. A deliberately rigid
paper automaton can instead move in equal mechanical steps; soft overshoot
would change its chosen substance and character.

For ways to distinguish a weak idea from a strong one lost in translation,
return to [visual diagnosis](art-direction-and-diagnosis.md#read-the-whole-before-diagnosing-the-part).
