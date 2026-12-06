# Tripo community asset audit — futuristic bike

- Source file: `futuristic bike 3d model.glb`
- Source SHA-256: `c964264dd2ca714f1f541de474c5631bc05b28971ac24e410f6b25766061e5cb`
- Size: 4,469,788 bytes
- glTF: 2.0; generator: Tripo
- Scene / node / mesh / primitive / material: 1 / 1 / 1 / 1 / 1
- Geometry: 29,568 vertices, 18,820 triangles
- Embedded texture: JPEG, 4096 × 4096
- Source bounds: approximately 0.998 × 0.404 × 0.998 source units; real vehicle scale and forward axis are not established.
- No separate wheel/body meshes, rig, or animation tracks are present.

## Decision

**Not integrated.** Keep as a candidate only. A multi-view inspection shows a highly faceted/fragmented silhouette; the single-mesh structure also prevents independent wheel animation and clean damage states. Before gameplay use, it needs a geometry review/cleanup, forward-axis and real-world scale calibration, 1K/2K mobile texture variant, simplified vehicle collision, and a Godot 4.6 import plus in-game handling test.

License: not recorded for this individual asset yet. Do not ship it until the source license is documented.

Original Library file remains unchanged.


## Re-upload verification — 2026-12-06

The owner reattached the same source file. Its SHA-256 is still `c964264dd2ca714f1f541de474c5631bc05b28971ac24e410f6b25766061e5cb`, so this is byte-for-byte the already audited source, not a new revision. A fresh GLB 2.0 container parse confirms one JSON chunk and one embedded BIN chunk, no required extensions, one scene/node/mesh/primitive/material, 29,568 vertices, 56,460 indices (18,820 triangles), and one embedded 4096 × 4096 JPEG base-color texture. It remains a static single-mesh asset with no wheel/body separation or animation tracks. This recheck does not change the previous decision: candidate only, not integrated; scale/axis, collision, mobile texture reduction, license record and Godot gameplay validation remain open.
