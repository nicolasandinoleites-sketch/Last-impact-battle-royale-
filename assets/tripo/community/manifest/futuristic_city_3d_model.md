# Asset intake — futuristic city 3D model

Status: **reuse license confirmed by the project owner; technical evaluation pending**.

## Source handoff

- Original filename: `futuristic city 3d model.glb`
- Source: GLB attached by the project owner in the LAST IMPACT conversation
- SHA-256: `1c85c1f12f743efada845dc60c93d41319ae61ffbba7e36a3c9f52fe2fe753fc`
- File size: 36,756,280 bytes (about 35.1 MiB)
- glTF: 2.0; exporter metadata reports gltfpack 1.2
- Reuse license: **confirmed by the project owner in conversation on 2026-12-03**.
- Creator / Tripo project URL: not supplied in the handoff; record attribution if available.
- Permission status records the owner's confirmation; it is not an independent legal review.

The original binary is not copied into this repository by this manifest commit. Keep the uploaded original unchanged as the source handoff.

## Structural inspection

- 1 scene, 1 node, 1 mesh, 1 primitive
- 2,628,927 position vertices
- 14,707,416 indices (approximately 4,902,472 triangles)
- 1 PBR material
- 3 embedded 4096 × 4096 textures: base color JPEG, metallic/roughness JPEG, normal PNG
- Accessor bounds: X 0.889206, Y 0.500931, Z 0.981506 source units
- No separate building nodes or per-building meshes are exposed in this export

The source units are normalized and do not establish real-world metres. The dimensions below are therefore a proposed uniform scale for a first in-engine inspection, not verified architectural dimensions.

## Proposed first scale for the 256 × 256 m map

Using glTF's Y-up convention and a uniform scale of 163:

- X footprint: approximately 144.9 m
- Y height: approximately 81.7 m
- Z footprint: approximately 160.0 m

This keeps the city within the 256 m world bounds with room for a perimeter, but it does not prove that doorways, roads, stairs or building proportions are human-scale. Validate against a 1.8 m player capsule and vehicle reference before locking the scale.

## Acceptance decision

**Suitable as a visual city-block / skyline source candidate; not yet suitable as a gameplay-ready city asset.**

Blocking issues:
1. The mesh is monolithic. It must be inspected for disconnected islands and spatially partitioned into independently streamed / culled building chunks where feasible.
2. No independent building interiors or traversable entrances are confirmed by the GLB structure. Do not advertise interiors as playable until tested.
3. Approximately 4.9 M triangles and three 4K textures are too heavy to accept unchanged for the Android target.
4. The export needs mobile LODs/HLOD, simplified collision, reduced texture variants, and draw-call/memory profiling in Godot 4.6 GL Compatibility.
5. Reuse permission is confirmed by the project owner. Creator attribution / Tripo project URL remains useful provenance metadata, but is not being treated as a blocker to technical processing.

## Processing plan

1. Preserve the original source unchanged under `assets/tripo/community/source/`; reuse permission has been confirmed by the project owner.
2. Open in Blender or another GLB-capable DCC and inspect disconnected components, normals, UVs, transforms, and hidden geometry.
3. Partition the city by spatial district/building clusters; retain a separate low-cost skyline shell for distant views.
4. Create gameplay collision only for intended walkable surfaces and blockers; do not use the render mesh as collision.
5. Generate LOD0/LOD1/LOD2 or HLOD and mobile texture variants (initially test 2K/1K; preserve detail only where visible).
6. Import into Godot 4.6 GL Compatibility, check navigation and player/vehicle scale, then profile on the HONOR X5 Plus.
7. Only after the above gates pass, register the optimized asset in an actual gameplay scene.

## Protected assets and workflow

- Do not alter RAZE or IGNIS X1.
- Do not modify `main`; this work targets `recovery/frontier-central-qa`.
- Runway is not part of the LAST IMPACT workflow.
- This intake record does not claim that the GLB has been imported into Godot, optimized, or tested on Android.


## Follow-up binary validation — 2026-12-03

The owner reattached the source GLB and its SHA-256 matches the handoff above. A local structural parse confirms the single-mesh / single-node structure and 2,628,927 position vertices. A second independent mesh load (Trimesh 4.11.1) fails while resolving buffer index 1: the GLB JSON declares a second buffer without a URI, while the GLB container has only one BIN chunk. The JSON also marks `EXT_meshopt_compression` as required and uses it for buffer views referencing that second buffer.

**Import status: blocked pending a clean export.** Godot 4.6 import compatibility has not been established; do not infer that the model is corrupt in every importer, but do not integrate it based on the current evidence. Re-export from Tripo as a self-contained standard GLB with one embedded BIN buffer and no required `EXT_meshopt_compression` / meshopt dependency, or provide a validated decompressed glTF 2.0 export. Then rerun structural parsing, Godot headless import, and scene inspection before partitioning or optimizing.


## Re-upload verification — 2026-12-06

The owner reattached the city source. SHA-256 remains `1c85c1f12f743efada845dc60c93d41319ae61ffbba7e36a3c9f52fe2fe753fc`, matching the previously audited source byte-for-byte. Fresh parsing confirms GLB 2.0 with one JSON and one BIN chunk, but the JSON still declares two buffers and requires `EXT_meshopt_compression` plus `KHR_mesh_quantization`; three embedded 4096 × 4096 textures remain. Geometry remains 2,628,927 vertices and 14,707,416 indices (approximately 4,902,472 triangles) in one mesh/primitive. This re-upload does not resolve the prior import blocker or make the asset gameplay-ready. Request a self-contained standard GLB export with meshopt decompressed / no required meshopt extension before Godot import qualification.
