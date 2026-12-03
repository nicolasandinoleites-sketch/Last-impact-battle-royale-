# FRONTIER Android QA

This workflow is scoped to `recovery/frontier-central-qa`; it does not publish to or modify `main`.

## Export contract
- Godot 4.6, Android export templates 4.6, Java 17.
- Renderer: Mobile Compatibility (the project currently selects Godot GL Compatibility).
- QA package ID: `com.lastimpact.frontier4x4.qa`.
- Debug-signed APK only; not a store/release signing artifact.
- Both `arm64-v8a` and `armeabi-v7a` libraries must be present.
- The workflow reruns the FRONTIER regression fixtures before export.
- Original RAZE and IGNIS X1 model files are read-only inputs; this workflow must not decode, replace, delete, or rewrite them.

## Acceptance gates
1. CI import and regression fixtures pass.
2. APK export completes and signature verifies.
3. APK contains both required Android ABIs and the expected QA package ID.
4. Install and runtime validation on the HONOR X5 Plus remains a separate device gate. An emulator export is not proof of physical-device compatibility.
5. Only after the device gate passes may Android packaging be considered validated.
