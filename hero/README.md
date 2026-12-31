# Karen • head study

Open Studio.tscn and press F6 in Godot 4.8. The standalone download runs this scene with F5. In the game repository this is an isolated study. It does not replace the live character or change the game's main scene. The scene instantiates the chosen GLB and applies the shaders at runtime. A raw GLB viewer shows material slots without the studio shading.

## Inspection

- Drag left to orbit, wheel to zoom, drag right to aim the eyes. Right drag also changes convergence. B toggles automatic blink, small gaze shifts and pupil changes.
- Left and right arrows select one of 20 poses. Up and down change its intensity. Hold Space to blink or J to open the jaw. R resets everything.
- Comma and period step through individual morphs. Square brackets isolate a component and centre the camera. Step past the last object to restore all. Names and intensity appear in the Godot output panel.
- V cycles through textured, wireframe, UV, view normals, clay and exploded views. Zoom close for wireframe. A/D rotate the key light, W/S change its intensity. L switches LOD manually.
- From the project root run `godot --headless --import` then `godot --headless --quit-after 80 -s hero/Validate.gd`. Look for PASS and check for script errors.

## Animation

Instantiate Head.gd as a child of a Node3D, call build(0) or build(1) once inside the tree, and call advance(delta) every frame. Units are metres. The forward face is +Z, Y up. The origin is at eye height inside the cranium. Align the eye centres before attaching to a different character.

Use pose(index, intensity) for the pose library. Use capture({"jawOpen": 0.3, "mouthSmileLeft": 0.55}) for complete frames of named coefficients in the range 0–1. Missing values relax. The 52 ARKit names are present. This does not connect to a phone or calibrate live capture. Rotating the jaw pivot moves the lower dental arch and tongue. The skin uses jaw morphs only. EyeLook drives both pivots and lid follow. Tongue movement has its own six targets. Blink/smile correctives are derived automatically. Apply bounded combinations, especially jawOpen with mouthClose and tongueOut.

The separate Karen_Head.blend contains a 4,344-vertex, 4,318-quad skin cage, 60 skin keys plus Basis, a subdivision modifier, five bones, jaw driver and linked brow/lash/tear controls. Unhide Head_Armature in the Outliner. Blender materials are for authoring. Godot supplies the final iris, hair and skin shaders. The hidden Skull_Reference is an inner volume guide only. Karen_Relief.blend is a separate neutral surface with procedural folds and lines, 4,422,433 vertices and 4,421,632 quads. It has no rig. The GLBs are parallel exports from the cage with Catmull-Clark stencils shared by all shapes, triangulation, UV seam duplication and sparse morph attributes. Their runtime rig uses node pivots and morphs. The separate relief master was not baked back into the GLBs.

## Assets and measurements

| Level | Objects | GLB vertices | Godot vertices | Triangles | Software ms/frame |
|---|---:|---:|---:|---:|---:|
| 0 | 29 | 210,041 | 211,441 | 300,484 | 3,441 |
| 1 | 25 | 101,719 | 103,126 | 144,646 | 2,755 |

Per-object JSON entries list GLB vertex, triangle and morph counts. LOD0 skin has 138,176 triangles. The meshes share 66 named channels, including 14 additional controls. Repeated attachment keys do not count as additional controls.

Godot 4.8 stable on Linux, Compatibility renderer, 720 × 720, Mesa llvmpipe CPU rasterizer, shadows enabled, 3 warm-up frames then 10 frame-post-draw intervals per LOD with changing morph weights. Other cloud tasks overlapped portions of this run. Both levels were too slow for interactive use on this software renderer. No hardware GPU, Forward+ frame rate, SSS appearance or VRAM residency was verified.

Nine decoded maps with mipmaps took 201,326,582 bytes (about 192 MiB) via Image.get_data_size. Actual GPU allocation depends on import options and backend. Complexion is 4096² RGB. Strands is 1024² RGBA with value gradient, roughness, normal detail and coverage. Other maps are 2048². Dermis stores occlusion, roughness, scattering and specular. Depth stores thickness, cavity and detail. SkinNormal, Pores and Contraction hold tangent-space relief. CreaseZones and MouthZones control wrinkle response. These maps are generated procedurally. The skin uses a cylindrical unwrap with distortion near the crown and neck. The lip mask is carried in vertex colour.

## Validation and remaining work

Checked neutral and expression renders, closed eyes, jaw opening, isolated parts, UV and normal views, import counts, morph array lengths, control response and reset. The skin cage has an intentional open neck boundary. No zero-area triangles were found on the exported neutral LOD0 skin before import. This is not exhaustive collision or manifold certification. Eyelids appear shut in the front blink render. Oblique gaze and combined extreme poses need corrective sculpting. Hair cards and temple edges, coarse dental contacts, lash roots, neck transition and the stylized eye highlights remain visible. The corneas use a reflection approximation. The tongue, gums and oral lining are simplified. Full refraction, scan-quality skin, individually groomed hair and a hand-finished likeness remain open. Next fit the jaw and inner lips in motion, groom the fringe against both profiles and profile Forward+ on target hardware.

## Provenance

Derived from [MakeHuman Community MPFB2 data](https://github.com/makehumancommunity/mpfb2/tree/33c2ef9af463d4e3c245026dfb5e27902584102c/src/mpfb/data), [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) under [section C](https://github.com/makehumancommunity/mpfb2/blob/33c2ef9af463d4e3c245026dfb5e27902584102c/LICENSE.md). The base OBJ credits Data Collection AB, Joel Palmius and Jonas Hauquier. Used base.obj, young and old female targets, facial expression units and the lips mask. Adaptations include the cropped and reshaped cage, asymmetry, regional relief, split and custom morphs, eyelid attachments, separate anatomy, hair layers, studio materials and control mapping.
