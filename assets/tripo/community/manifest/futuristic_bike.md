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
