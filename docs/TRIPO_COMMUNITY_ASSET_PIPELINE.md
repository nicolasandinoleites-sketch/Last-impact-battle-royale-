# Tripo AI community asset intake — LAST IMPACT

Status: pipeline specification only; no Tripo account session is currently exposed to this workspace, and no community model has been downloaded or imported by this commit.

## Target asset families

Prioritize assets that materially improve the 256 m FRONTIER map:
1. Four district landmark kits: HELIX research complex, NEXUS futuristic tower, FORGE industrial foundry, HARBOR logistics terminal.
2. Modular architecture: wall/floor/roof panels, doors, windows, stairs, ramps, railings, vents and pipes.
3. Gameplay props: cover barricades, crates, containers, generators, antennae, street furniture and signs.
4. Vehicles and wrecks: grounded military transport, utility buggy, light tactical truck and static wreck variants.
5. Environment props: rocks, scrub vegetation, debris, lamps, cables and shoreline/industrial clutter.

Keep RAZE and IGNIS X1 unchanged.

## Community asset acceptance

For every candidate, record its Tripo project URL/ID, creator, source URL, license/permission evidence, export format, model version, face count, texture dimensions, file size and intended in-game role. Do not import assets whose reuse rights are unclear.

Preferred handoff: GLB with embedded PBR textures. Keep source exports in `assets/tripo/community/source/` and optimized runtime copies in `assets/tripo/community/runtime/`; do not overwrite existing RAZE/IGNIS files.

Before acceptance:
- normalize scale to metres and apply transforms;
- check pivot/origin, orientation, normals, UVs, material count and texture packing;
- remove hidden/internal geometry and non-gameplay detail;
- create separate simplified collision meshes;
- create LOD0/LOD1/LOD2 or HLOD for large structures;
- target shared materials and mobile-friendly texture sizes; use platform-supported compression;
- verify doorways, stairs, ramps, windows, interior traversal and cover height;
- run import, scene, collision, navigation, draw-call and memory tests in Godot 4.6 Compatibility;
- test the same map seed before/after and compare screenshots and frame-time metrics.

## Tripo account access

The current tool session has GitHub access but does not expose an authenticated Tripo Studio account or Tripo Studio MCP tools. Do not request or commit an API key in chat or GitHub. Connect the official Tripo Studio MCP/account integration in the ChatGPT app if available, or export selected community models from Tripo as GLB and attach them here. Once the account connection or GLB files are available, select and import actual assets rather than placeholder geometry.

Tripo Studio documents GLB/GLTF export and its MCP workflow for geometry, retopology, PBR texturing and export. See the official links:
- https://www.tripo3d.ai/help/mcp/how-to-use-tripo-studio-mcp
- https://www.tripo3d.ai/product-doc/support/faq
