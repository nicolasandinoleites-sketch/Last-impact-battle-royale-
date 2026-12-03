# LAST IMPACT — GLB handoff checklist

This workflow accepts assets exported by the project owner from Tripo AI. Runway is not part of this project workflow.

## Upload handoff

Attach the original `.glb` file in the LAST IMPACT conversation. If Tripo exports textures separately, attach the texture files and the matching GLB together. Do not send account passwords, session cookies, private tokens or API keys.

For each asset, include:
- Tripo community/project URL or model ID, if available
- Creator and reuse/license information
- Intended role: landmark, modular building, prop, vehicle, weapon or environment
- Whether the model is static or animated
- Any required scale/dimensions, if known

## Suggested first batch

1. One modular futuristic building shell with a traversable interior, doors and stairs
2. One medium-sized industrial/urban landmark for HELIX, NEXUS, FORGE or HARBOR
3. One cover/prop kit (crates, barriers, generators, consoles)
4. One vehicle or vehicle wreck

Prefer one well-made representative model per category before importing large batches.

## Import gates

- Confirm file opens and has valid geometry.
- Confirm reuse rights before committing it to the repository.
- Inspect dimensions, pivot, forward axis, transforms, normals, UVs, materials and embedded textures.
- Make a mobile runtime copy; preserve the untouched source export.
- Add simplified collision geometry and LODs where appropriate.
- Check doorway width, stair traversal, cover height and navigation.
- Import in Godot 4.6 GL Compatibility and check draw calls, texture memory, frame time and Android compatibility.
- Keep RAZE and IGNIS X1 source/runtime assets and references unchanged.

## Repository destinations

- Original handoff: `assets/tripo/community/source/`
- Optimized game asset: `assets/tripo/community/runtime/`
- Import metadata and license notes: `assets/tripo/community/manifest/`

No GLB is considered integrated merely because it was uploaded. It must pass the gates above and be referenced by an actual game scene or asset registry.
