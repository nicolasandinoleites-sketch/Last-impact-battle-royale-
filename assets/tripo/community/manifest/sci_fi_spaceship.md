# Tripo/community asset audit — sci-fi spaceship

- Source file: `sci-fi spaceship 3d model.glb`
- Source SHA-256: `635f3b6d40a06aeb250059f2fe4e82e75135ebece60a6a0a0bf6efc004f80d58`
- Size: 3,602,520 bytes
- glTF: 2.0; generator: gltfpack 1.2
- Scene / node / mesh / primitive / material / texture: 1 / 1 / 1 / 1 / 1 / 1
- The document declares `EXT_meshopt_compression` as required and `KHR_mesh_quantization`.
- The JSON declares two buffers, but the GLB contains only one BIN chunk; the meshopt extension references compressed data stored in that first buffer.

## Decision

**Blocked; not integrated.** The current local GLB inspection fails while resolving the second buffer. Do not assume Godot 4.6 can import it. Request a standard glTF 2.0 export without required meshopt compression (or a validated compatible export), then run a headless Godot import test before adding it to the aircraft/deployment scene.

License: not recorded for this individual asset yet. Do not ship it until the source license is documented.

Original Library file remains unchanged.
