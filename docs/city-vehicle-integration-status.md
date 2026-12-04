# LAST IMPACT — city and vehicle asset integration status

Branch: `recovery/frontier-central-qa`  
Target: Godot 4.6 GL Compatibility, Android ARM64/ARMv7, 256 × 256 m FRONTIER map.

## City source: futuristic city 3D model

Owner-confirmed reuse permission is recorded in `assets/tripo/community/manifest/futuristic_city_3d_model.md`. The supplied source is approximately 35.1 MiB, with one node / one mesh / one primitive, approximately 4.90 million triangles and three 4096 × 4096 textures.

**Current gate: blocked before Godot import acceptance.** The GLB declares a second buffer without a URI, while the container has one BIN chunk; required `EXT_meshopt_compression` is used by buffer views referencing that buffer. An independent Trimesh load cannot resolve buffer index 1. This is not proof that every importer rejects the file, but Godot 4.6 acceptance is unverified.

### Required owner export

Re-export the same city from Tripo as:
- Standard glTF 2.0 GLB, self-contained with one embedded BIN buffer.
- No required `EXT_meshopt_compression` dependency.
- Preserve PBR materials and UVs; include textures in the GLB.
- Do not decimate or flatten the only source copy; keep the original export unchanged.

### Runtime processing after a valid export

1. Import in Godot 4.6 headless and editor; inspect all mesh nodes, materials, bounds and transforms.
2. Inspect disconnected islands in Blender; split by spatial building/district clusters rather than one monolithic city mesh.
3. Produce a skyline HLOD and separately culled gameplay building chunks.
4. Create simplified collision proxies; never use the 4.9 M-triangle render mesh as collision.
5. Verify doors, stairs, floor continuity and a 1.8 m player capsule; create NavigationRegion3D only where the scene supports it.
6. Generate LODs and mobile texture variants (test 2K/1K), then profile memory, draw calls and frame time on the target Android device.
7. Register only validated chunks in the actual FRONTIER scene. Do not claim interiors are playable until traversal tests pass.

The tentative uniform scale 163 from the original manifest is only a first inspection hypothesis; normalized source bounds do not establish metres. Calibrate against player capsule, vehicle dimensions and road widths before final placement.

## Vehicle intake

### Existing code path

`scripts/frontier_vehicle.gd` supports separate optional PackedScene GLB slots for VELOCITY and BASTION, independent scale and rotation settings, and procedural fallback geometry. The fallback remains the active visual until a candidate scene is accepted.

The current change adds a minimum acceptance gate: a candidate must have a Node3D root and at least one MeshInstance3D with a mesh surface and non-zero finite bounds. Empty/non-renderable scenes are rejected and the procedural fallback stays visible. The regression fixture checks both invalid and valid PackedScene cases. This validates the loader guard, not any particular community GLB.

### Community candidates

- `futuristic bike 3d model.glb`: approximately 18,820 triangles, one mesh, faceted/fragmented silhouette, 4K texture, no rig or animation. Scale/forward axis need calibration; geometry needs cleanup and 1K/2K texture variant. Individual reuse license is not recorded. **Not integrated; do not ship yet.**
- `sci-fi spaceship 3d model.glb`: currently blocked by the same unresolved second-buffer / required meshopt export structure. Individual reuse license is not recorded. **Not integrated; do not ship yet.**

### Vehicle acceptance before replacing prototypes

1. Record source URL/model ID, creator and reuse license.
2. Re-export a standard self-contained GLB without required meshopt compression if applicable.
3. Confirm root, mesh hierarchy, forward axis, pivot, real dimensions, transforms, materials and texture sizes.
4. Produce a mobile mesh/texture version and simplified collision shape.
5. Verify mount/dismount, steering, acceleration, braking, wall collision, damage, destruction and reset with the imported asset present.
6. Profile on Android; only then replace the prototype in the gameplay scene.

## Protected scope

- Work only on `recovery/frontier-central-qa`; `main` remains untouched.
- Do not modify RAZE or IGNIS X1.
- Runway is not used.
- No source asset is considered integrated merely because its manifest or loader hook exists.
