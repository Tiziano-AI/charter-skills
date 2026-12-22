---
name: charter-3d-and-visual-production
description: Build or repair a 3D model or scene, produce an image or texture, or
  make and finish a still or film for its placement. Includes art direction, animation,
  cuts, render cost, crops, transparent assets, and playback. Not engine setup, gameplay
  rules, or designing the interface around the art.
metadata:
  content_version: charter-3d-and-visual-production@2026.12.22.0
---
# Charter · 3D Art & Visual Production

Look at the material at the distance, size and speed at which it will be
seen. What must the viewer be able to discover by moving, what must read in
a single frame, and what must unfold over time? Build the part that carries
that relationship.

None of the pages below is a step, and an idea doesn't need them. Open one
when the work raises its question. They explain how things look, move and
sound to a viewer, so you can use an effect, or break it, on purpose.

**An open direction.** Start with what you notice in the subject, the
brief or the medium. Use [directing a look](references/directing-a-look.md)
to turn it into choices you can test in the frame and, for motion, in time
and sound. If the person kept the choice, show genuinely different
possibilities at delivery framing before building expensively on one.
If they entrusted you with it, try what will distinguish the possibilities
and choose. Three grades of one shot show one picture idea; if the grade
alone is open, holding the shot constant is exactly right. A local repair
keeps the settled direction.

**A result that could belong to any brief.** Was the decisive relationship
missing in the plan or lost on the way to the viewer? Use
[scene diagnosis](references/art-direction-and-diagnosis.md) to isolate the
cause. A concept can settle a direction; a fragment in the target renderer
shows whether it survives construction.

**A model or scene.** Before choosing mesh, material, rig or camera, read the
[scene craft chapter](3d-art.md). Work from how the subject is made, moves or
is performed. The hole in a pump handle must stay open against the background
when it turns; a normal map can describe a shallow stamp, not that hole. A
weld and a cast junction meet the housing differently before either needs
scratches. In a fixed shot build the projected silhouette, overlaps and dark
and light masses against the chosen frame. A replica or a freely handled
model must also hold up from the other permitted views; a convincing hero
shot cannot hide a wrong fit. Use the [worked vessel](references/form-construction-study.md)
when two joined shapes need to read as one continuous surface. Open
[construction and interchange](references/construction-and-materials.md)
before choosing how to carry shape, finishes or motion into the target. If a
model stutters when visitors turn it, identify what costs frame time *in that
view* before reducing it. Retain the casting and the movement that explain
the mechanism; compare like views in the actual viewer, not just file size.
[Light, motion and runtime cost](references/light-motion-and-runtime.md)
separates costs that call for a different mesh from those that call for a
different material, light or pass.

**An image or a surface that needs new pixels.** Before making or deriving
the image, use [image and motion production](visual-asset-production.md) to
choose the medium, framing and source. A report documenting a damaged pump
needs a faithful capture; an illustration can cut through the casing to
explain an otherwise hidden stroke. A photograph of enamel includes the
reflection of the room. Project that reflection as base color and it will
travel with the paint as the object turns. For a relit surface, produce the
properties the material needs, then see them on the object under moving
light. For painted illumination, a shader that keeps the artist's painted
light may be exactly right. If the pixels are settled and a finish reads
wrong, change the surface response or reflection environment; no new image
is implied.

A masthead needs its real crop, copy area and background, not a 3D scene.
Select at placement size. Recompose when cropping breaks the relationship;
derive related variants from the chosen source when identity matters. For a
transparent edge inspect decoded alpha against light and dark: a checkerboard
can be part of the picture. Use the [production method](references/workflow.md)
when choosing between a local edit and a new source; for a difficult aspect
change the [derivation study](references/composition-and-derivation.md) shows
what rearranging the drawing can preserve that a crop loses. Compare
the [visual fault lines](references/visual-qa-rubric.md) across variants
before selecting what ships. A one-off illustration need not become a bundle.
When imagery will be published or reused, consult [provenance and labelling](references/provenance-and-labelling.md)
before choosing the source and check what rights, disclosures and credentials
travel with the delivered file.

**A film.** Some doubts need the whole and some need one shot. Stills and grey
shapes cut to the real length show the order, the pace and whether anyone
already knows the ending. They can't show a performance, a texture or the
frame a joke turns on; a finished second can. Start with the doubt that could
change the film. [Directing motion](references/directing-a-look.md#directing-motion)
says what a gesture, a camera move and [a cut](references/directing-a-look.md#what-a-cut-changes)
each do to a viewer.

**It looks fake, and more detail doesn't help.** Ask what light does inside
the material, what pushes the movement, how big the thing is and what changes
where it touches something else. [Light and motion](references/light-motion-and-runtime.md)
gives the reasons.

**A render, still or moving.** Read
[rendered stills and films](references/rendered-stills-and-films.md) before the
first render in the final type of process. Carry a short, difficult span
through render, master, grade and encode before the long one. Keep a
scene-linear floating-point master while the grade still needs its range.
For a supplied film that only needs a new delivery, start at its master.
[Watch and listen](visual-asset-production.md#motion-is-composition-through-time)
to the decoded work at its intended pace, and in the receiving player.

For generated takes, edits or finished media, consult the selected
generator's operating guide before calling it; supported source controls,
transparency and output vary.

**When a worked comparison helps.** For the reasoning behind particular
pictures and shots, see [worked directions](references/worked-directions.md);
for how construction and staging change the reading of a model,
[worked scenes](references/worked-scenes.md). To see different pictures
beside different treatments of one picture, use the [direction study](references/direction-study.md).
For matching a chosen frame in space, use the
[reference-to-scene study](references/reference-to-scene-study.md).

When an interface determines where artwork can sit, take the placements and
occlusion from `charter-web-apple-and-status-interfaces` and return the
finished variants at the sizes it uses. When the silhouette of a landing
craft is a cue, `charter-game-design` settles what the player must know and
at what distance or moment. Realize that reading in the scene and inspect it
in play. A standalone model needs neither an interface nor a game.
