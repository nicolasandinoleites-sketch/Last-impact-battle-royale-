# Frontier Central 4×4 · QA 0.8.1.0

Mapa Battle Royale de 176 × 176 m, dividido en 16 sectores. Conserva los cuatro edificios principales y añade cuatro patios y ocho anexos con accesos laterales señalizados.

## Comprobaciones
- `godot --headless --path . --script tests/frontier_expanded.gd`: interiores, colisiones, 16 sectores navegables, entradas de patios, accesos laterales, botín con 128 semillas y reinicio.
- `tests/frontier_real_deployment.gd`, `tests/vehicles.gd` y `tests/lobby_battle_royale.gd`: despliegue y aterrizaje, vehículos y acceso real desde el lobby.
- APK exportada con Godot 4.7.2, comprobada con apksigner y zipalign para ARM64 y ARMv7. Queda pendiente instalación y rendimiento en un Honor X5 Plus.

## Android
El piloto usa el paquete `com.lastimpact.frontier4x4.qa` y no reemplaza una instalación de Last Impact con otro identificador. No se versionan claves privadas ni configuraciones locales de firma.
Si el exportador no-Gradle 4.7.2 escribe dos proveedores con la misma autoridad en el manifiesto, `tools/fix_frontier_android_manifest.py` corrige exclusivamente ese caso: recibe la APK original y una salida por separado. Alinear y firmar la salida con la clave QA después de la corrección y volver a comprobar la firma.
