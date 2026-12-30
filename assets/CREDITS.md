# Character assets

The MakeHuman community's [MPFB data](https://github.com/makehumancommunity/mpfb2/tree/33c2ef9af463d4e3c245026dfb5e27902584102c/src/mpfb/data) is distributed under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). See [MPFB licence, section C](https://github.com/makehumancommunity/mpfb2/blob/33c2ef9af463d4e3c245026dfb5e27902584102c/LICENSE.md).
The base OBJ credits Data Collection AB, Joel Palmius and Jonas Hauquier (2020).

- Head.res derives from 3dobjs/base.obj, targets/macrodetails/caucasian-female-{young,old}.target.gz (55% young and 45% old) and targets/expression/units/caucasian. The head was cropped, triangulated, converted to metres, UV split and baked with vertex occlusion, neutral facial coordinates and relative morphs. Mouth controls were split bilaterally. Cheek, dimple, sneer and jaw offsets were added.
- lips.jpg is textures/mpfb_lips.jpg renamed. It is a mask in the original UV layout.

## Replacing the head in Blender and Godot 4.8

1. Keep the existing gameplay root, collision and camera nodes. In Blender work in metres, apply rotation and scale before adding shape keys. Put the origin between the eyes. After glTF conversion the face should point along Godot −Z, with +Y up. The current eye centres are at (±0.0323, 0, −0.074) m in head space.
2. Start with Basis and create relative keys without changing topology. Use the channel names below or map them in scripts/npc/Performance.gd. Preserve separate sides for asymmetric poses. Check closed eyelids, jaw and lip contact at full and half weights. Export as GLB with shape keys, normals, UVs and vertex colours enabled. Avoid applying modifiers that change vertex order.
3. For the existing Portrait shader, UV uses the MakeHuman lip layout, UV2 is neutral local XY divided by 0.112 and vertex red is ambient occlusion. Disable generated lightmap UVs. For another topology, paint a new mask and reproject these attributes or replace the shader with authored albedo, normal and roughness maps. Use linear data for masks and normals.
4. Import the GLB and save its head mesh as a separate mesh resource. Update Performance.attach to load it and adjust the eyes and mouth inserts. If the GLB supplies these objects remove the procedural duplicates. For a full skeleton, attach the head to the head bone and route body gestures through AnimationTree. Preserve Model.pose and Model.animate for gameplay callers.
5. Run the visual suite and inspect F7 from front and profile for clipping, eyelid contact, texture stretching and highlights. Use F8 to check eyelines and prop contact in context. Profile on target hardware before increasing crowd density.

## Relative shape names

The mesh contains 54 keys. The live controller uses a subset. This is a custom layout, not an ARKit mapping.
- eye-left-closure
- eye-left-opened-up
- eye-left-slit
- eye-right-closure
- eye-right-opened-up
- eye-right-slit
- eyebrows-left-down
- eyebrows-left-extern-up
- eyebrows-left-inner-up
- eyebrows-left-up
- eyebrows-right-down
- eyebrows-right-extern-up
- eyebrows-right-inner-up
- eyebrows-right-up
- mouth-compression-left
- mouth-compression-right
- mouth-corner-puller-left
- mouth-corner-puller-right
- mouth-depression-retraction-left
- mouth-depression-retraction-right
- mouth-depression-left
- mouth-depression-right
- mouth-elevation-left
- mouth-elevation-right
- mouth-eversion-left
- mouth-eversion-right
- mouth-open
- mouth-parling-left
- mouth-parling-right
- mouth-part-later-left
- mouth-part-later-right
- mouth-protusion-left
- mouth-protusion-right
- mouth-pursing-left
- mouth-pursing-right
- mouth-retraction-left
- mouth-retraction-right
- mouth-upward-retraction-left
- mouth-upward-retraction-right
- neck-platysma
- nose-compression
- nose-depression
- nose-left-dilatation
- nose-left-elevation
- nose-right-dilatation
- nose-right-elevation
- cheek-left
- dimple-left
- sneer-left
- jaw-left
- cheek-right
- dimple-right
- sneer-right
- jaw-right
