# Frontier Central 4×4 · recovered QA baseline 0.8.1.0

Registro histórico de la snapshot QA anterior: mapa de 176 × 176 m, dividido en 16 sectores. La rama de recuperación ahora amplía el código fuente a 256 × 256 m; esta APK antigua no representa la nueva dimensión. Conserva los cuatro edificios principales y añade cuatro patios y ocho anexos con accesos laterales señalizados.

## Comprobaciones
- `godot --headless --path . --script tests/frontier_expanded.gd`: interiores, colisiones, 16 sectores navegables, entradas de patios, accesos laterales, botín con 128 semillas y reinicio.
- `tests/frontier_real_deployment.gd`, `tests/vehicles.gd` y `tests/lobby_battle_royale.gd`: despliegue y aterrizaje, vehículos y acceso real desde el lobby.
- APK exportada con Godot 4.7.2, comprobada con apksigner y zipalign para ARM64 y ARMv7. Queda pendiente instalación y rendimiento en un Honor X5 Plus.

## Android
El piloto usa el paquete `com.lastimpact.frontier4x4.qa` y no reemplaza una instalación de Last Impact con otro identificador. No se versionan claves privadas ni configuraciones locales de firma.
Si el exportador no-Gradle 4.7.2 escribe dos proveedores con la misma autoridad en el manifiesto, `tools/fix_frontier_android_manifest.py` corrige exclusivamente ese caso: recibe la APK original y una salida por separado. Alinear y firmar la salida con la clave QA después de la corrección y volver a comprobar la firma.


## Estado de la expansión 256 m

El código fuente de la rama `recovery/frontier-central-qa` usa ahora 256 × 256 m. La ejecución CI registrada en este documento es anterior al cambio y no certifica el mapa ampliado. Se debe generar una APK nueva, comprobar ARM64/ARMv7 y ejecutar profiling físico en HONOR X5 Plus antes de aprobarla.

## Actualización 2026-12-03 — minimapa y APK FRONTIER

- El minimapa de la versión ampliada identifica las 16 celdas tácticas A1–D4. Los rótulos se dibujan solo en FRONTIER de supervivencia; el HUD de escenas no supervivencia conserva el comportamiento anterior.
- Commit de corrección: `69253d1b8e78ac6311b7415db92227c30c58b7fd`.
- Regresión CI #36: [run 47162224490](https://github.com/nicolasandinoleites-sketch/Last-impact-battle-royale-/actions/runs/47162224490), **success**.
- Exportación Android: [run 47162223973](https://github.com/nicolasandinoleites-sketch/Last-impact-battle-royale-/actions/runs/47162223973), **success**.
- Artefacto APK QA: `LastImpact_Frontier_QA.apk`, artefacto GitHub Actions `15755255124`, 72,588,531 bytes.
- SHA-256: `9836e5003839724002ae301284dddb572449883720bfc6b5a1e5dc5d436d67f6`.
- Paquete: `com.lastimpact.frontier4x4.qa`; versionCode 82; target SDK 35; ABIs `arm64-v8a` y `armeabi-v7a`.
- La APK es una compilación debug de QA. Instalación, estabilidad y rendimiento físico en HONOR X5 Plus siguen pendientes; CI y presencia de ambas ABIs no sustituyen la prueba en el teléfono.

## Actualización 2026-12-03 — lotes visuales por chunks

- Los lotes estáticos expandidos se agrupan por chunks de render de 128 × 128 m (2 × 2 celdas tácticas). Se eligió este tamaño para evitar la duplicación de draw groups que producía un agrupamiento de 64 m por celda.
- El perímetro expandido se segmentó en tramos de 64 m; conserva sus colisiones y continuidad.
- La fixture comprueba los cuatro chunks, los límites de AABB (máximo 132 m con margen de geometría) y la presencia de metadatos de chunk en instancias únicas y MultiMesh.
- Regresión CI: [run 47163696261](https://github.com/nicolasandinoleites-sketch/Last-impact-battle-royale-/actions/runs/47163696261), **success**. Registro de escena: 265 bloques estáticos agrupados en 84 lotes visuales; la prueba de límites por chunk pasó. Esto valida estructura y límites de culling, no una mejora de FPS medida.
- Exportación Android: [run 47163696236](https://github.com/nicolasandinoleites-sketch/Last-impact-battle-royale-/actions/runs/47163696236), **success**.
- APK QA: artefacto `15755895668`, `LastImpact_Frontier_QA.apk`, 72,589,591 bytes.
- SHA-256: `c0f2a239d0f3b5b2d2df82ba0dc471c25dc299928ea628e56d5e1a5e6991d85e`.
- Paquete `com.lastimpact.frontier4x4.qa`, versionCode 82, target SDK 35, ABIs ARM64 y ARMv7.
- La ganancia real de rendimiento y el coste de draw calls deben medirse en HONOR X5 Plus; todavía no hay benchmark físico ni aprobación de dispositivo.

## Rebuild de referencia de la rama documentada

- Commit de documentación y QA: `c46d13a312b6ba28a629c8bfc0e6ac4631197907`.
- Regresión: [run 47164185271](https://github.com/nicolasandinoleites-sketch/Last-impact-battle-royale-/actions/runs/47164185271), **success**.
- Android QA: [run 47164185262](https://github.com/nicolasandinoleites-sketch/Last-impact-battle-royale-/actions/runs/47164185262), **success**.
- Artefacto: `15753629074`, 72,589,751 bytes. SHA-256: `4b3ea4c0e6a22c128e98cda1587d358fac9a6f9c40510accbf0bfc183ff3ba1d`.
- Confirmados nuevamente package ID, target SDK 35 y ABIs ARM64/ARMv7.
- Auditorías Tripo adicionales: `assets/tripo/community/manifest/futuristic_bike.md` y `assets/tripo/community/manifest/sci_fi_spaceship.md`. Ninguno está integrado: la moto necesita limpieza/escala/optimización; la nave requiere exportación GLB compatible.
- El archivo binario de la ciudad sigue sin estar en el repositorio; solo existe su manifiesto técnico. La integración de edificios de ciudad permanece bloqueada hasta disponer del GLB fuente en el espacio de trabajo.


## Actualización 2026-12-03 — rebuild FRONTIER 0.8.1.0

- Commit probado: `03a9126ef167aabed67025c2bc4dcb1530d67510` (`Name vehicle visual root for GLB lifecycle QA`).
- Regresión completa #56: [run 47175863167](https://github.com/nicolasandinoleites-sketch/Last-impact-battle-royale-/actions/runs/47175863167), **success**. Incluye importación Godot 4.6, fixture FRONTIER ampliada y pruebas de vehículos, lobby, despliegue, clases, armas, botín, rivales, smoke, controles táctiles y clip gameplay.
- Exportación Android #24: [run 47175861658](https://github.com/nicolasandinoleites-sketch/Last-impact-battle-royale-/actions/runs/47175861658), **success**.
- Artefacto QA: `LastImpact_Frontier_QA.apk`, artefacto GitHub Actions `15761340816`, 72,590,781 bytes.
- Paquete comprobado: `com.lastimpact.frontier4x4.qa`; versión `0.8.1.0`, versionCode 82, min SDK 24, target SDK 35.
- ABIs comprobadas dentro del APK: `arm64-v8a` y `armeabi-v7a`. Firma APK verificada por `apksigner`.
- SHA-256 del APK: `e49a39727b6240c7461fa9ac48856b369fde4018b762ca58886f4b02f21108ce`.
- La regresión valida la estructura ampliada de 256 × 256 m y 4 × 4 sectores; la exportación Android se genera desde el mismo commit. El artefacto es debug/QA, no release.
- Pendiente externo: instalación, estabilidad, consumo de memoria, temperatura y FPS medidos en HONOR X5 Plus. La CI no sustituye el perfilado físico.
- Pendiente de contenido: el GLB de ciudad continúa bloqueado por su exportación/buffers; no se ha integrado ni se han reemplazado RAZE o IGNIS X1.


## Actualización 2026-12-05 — recuperación de CI y APK Android QA

- Commit probado: `ed4788049cbb798e02a7822c8ca532be8fe3b408` en `recovery/frontier-central-qa`.
- Regresión FRONTIER: [run 47557609395](https://github.com/nicolasandinoleites-sketch/Last-impact-battle-royale-/actions/runs/47557609395), **success**. Godot 4.6 importó el proyecto y ejecutó la batería completa; pasó `FRONTIER SECTOR BATCHES`, `R0793 EXPANDED`, `R0794 VEHICLES`, lobby, despliegue, clases, arsenal, combate, tácticas, controles táctiles y animaciones.
- Android QA: [run 47557609414](https://github.com/nicolasandinoleites-sketch/Last-impact-battle-royale-/actions/runs/47557609414), **success**. Reimportó el proyecto, repitió las pruebas FRONTIER y exportó/finalizó el APK firmado.
- Artefacto Android: [LastImpact_Frontier_Android_QA](https://github.com/nicolasandinoleites-sketch/Last-impact-battle-royale-/actions/runs/47557609414/artifacts/15947944464), ZIP de 72,590,867 bytes. Incluye APK QA y archivos auxiliares de exportación.
- Paquete: `com.lastimpact.frontier4x4.qa`; versionName `0.8.1.0`; versionCode `82`; target SDK 35.
- ABI comprobadas dentro del APK: `arm64-v8a` y `armeabi-v7a`. Firma debug verificada con APK Signature Scheme V2 y V3. No es una firma de distribución.
- Artefacto de código fuente de la misma regresión: [LastImpact_Frontier_Recovery_Source](https://github.com/nicolasandinoleites-sketch/Last-impact-battle-royale-/actions/runs/47557609395/artifacts/15948437530).
- La advertencia de GLB que aparece en `tests/vehicles.gd` es la fixture negativa que verifica que una escena vacía se rechaza y que el fallback procedural permanece visible; la prueba termina con `R0794 VEHICLES PASS`. No acredita la importación de modelos finales.
- Los artefactos de Actions indican expiración el 2027-03-05. Descárgalos antes de esa fecha si necesitas conservarlos.
- **Pendiente de dispositivo:** instalar y medir FPS, frame time, RAM, temperatura y estabilidad en HONOR X5 Plus. La CI confirma exportación y ABIs, no funcionamiento físico.
- **Pendiente de contenido:** ciudad futurista e interiores todavía no están integrados. El GLB de ciudad sigue bloqueado por su dependencia de `EXT_meshopt_compression` y su estructura monolítica; los GLB finales de vehículos tampoco han sido aceptados. No se modificaron `main`, RAZE ni IGNIS X1.


## Actualización 2026-12-06 — validación reforzada de GLB y export Android

- Commit probado: `f13bfc0d642d6c4337b7bc1d5b369a8f37483a38`, rama `recovery/frontier-central-qa`.
- Regresión FRONTIER #64: [run 47678259777](https://github.com/nicolasandinoleites-sketch/Last-impact-battle-royale-/actions/runs/47678259777), **success**. La importación Godot 4.6 y la batería de regresión finalizaron correctamente.
- Las pruebas `tests/vehicles.gd` ahora rechazan cuatro condiciones inválidas: escena vacía, MeshInstance3D sin malla, malla con bounds cero y raíz no renderizable. En todos esos casos el fallback procedural permanece visible. Una PackedScene válida con BoxMesh se acepta; el ciclo de destrucción y reinicio también pasa. Esto valida el guard de importación, no un GLB comunitario real.
- La regresión confirmó `R0794 VEHICLES PASS`, `FRONTIER SECTOR BATCHES PASS` (84 grupos visuales en cuatro chunks de 128 m), además de terreno, patios, anexos, accesos y colisiones.
- Android QA #32: [run 47678259760](https://github.com/nicolasandinoleites-sketch/Last-impact-battle-royale-/actions/runs/47678259760), **success**. Godot 4.6 reimportó y repitió las pruebas antes de exportar el APK.
- Artefacto APK: [LastImpact_Frontier_Android_QA](https://github.com/nicolasandinoleites-sketch/Last-impact-battle-royale-/actions/runs/47678259760/artifacts/15998779804), 72,590,827 bytes. Artefacto auxiliar de logs: [Android Logs](https://github.com/nicolasandinoleites-sketch/Last-impact-battle-royale-/actions/runs/47678259760/artifacts/15999183042).
- Paquete `com.lastimpact.frontier4x4.qa`, versionName `0.8.1.0`, versionCode `82`, target SDK 35. APK debug firmada; verificación V2 y V3 correcta. Se comprobaron las bibliotecas `arm64-v8a` y `armeabi-v7a`.
- El ZIP del artefacto tiene SHA-256 `7909bb00545dfdb4264150d4674d0f2575fce22331564bc9ba02838a4101c936`. Este hash corresponde al ZIP de Actions, no al APK interno.
- Los artefactos vencen el 2027-03-06.
- **Pendiente de dispositivo:** instalación física, arranque, estabilidad, FPS/frame time, RAM, temperatura y controles táctiles en HONOR X5 Plus.
- **Pendiente de contenido:** la ciudad GLB sigue bloqueada por la estructura de buffers y la dependencia requerida de meshopt; los GLB finales de vehículos/edificios no están aceptados ni integrados. Se necesita un nuevo export GLB estándar de Tripo y las fuentes de edificios transitables. No se modificaron `main`, RAZE ni IGNIS X1.


## Actualización 2026-12-06 — R0794 GLB runtime wiring y rebuild QA

- Commit probado: `d3e921f9e84d650176f1ff93a46932a3f746791d`, rama `recovery/frontier-central-qa`.
- Regresión FRONTIER #68: [run 47678558823](https://github.com/nicolasandinoleites-sketch/Last-impact-battle-royale-/actions/runs/47678558823), **success**. Godot 4.6 importó el proyecto y completó las fixtures; el registro confirma `R0793 EXPANDED PASS` (256 × 256 m, 4 × 4 sectores, 128 seeds, tormenta y reset) y `R0794 VEHICLES PASS` (montaje, aceleración, colisión, freno, salida, destrucción y reset), además de lobby, despliegue, clases, arsenal, combate y controles táctiles.
- La ruta de recursos GLB ahora está conectada desde los exports de `main.gd` al `vehicle_director`, que entrega las escenas asignadas a VELOCITY y BASTION. La fixture verifica que una escena válida se instancia y oculta el fallback procedural. **No significa que haya GLB comunitarios finales asignados**: el proyecto todavía conserva los prototipos hasta recibir y aprobar los archivos.
- Android QA #36: [run 47678558826](https://github.com/nicolasandinoleites-sketch/Last-impact-battle-royale-/actions/runs/47678558826), **success**. Reimportó el proyecto, repitió la batería de regresión y exportó el APK debug firmado.
- Artefacto APK: [LastImpact_Frontier_Android_QA](https://github.com/nicolasandinoleites-sketch/Last-impact-battle-royale-/actions/runs/47678558826/artifacts/15999433394), ZIP 72,591,339 bytes; expira el 2027-03-06. Artefacto de logs: [Android Logs](https://github.com/nicolasandinoleites-sketch/Last-impact-battle-royale-/actions/runs/47678558826/artifacts/15999363775).
- Paquete comprobado: `com.lastimpact.frontier4x4.qa`, versionName `0.8.1.0`, versionCode `82`, target SDK 35. Firma V2/V3 correcta; se verificó la presencia de las bibliotecas ARM64 y ARMv7.
- **Pendiente de dispositivo:** instalación, arranque, estabilidad, FPS/frame time, RAM, temperatura y controles táctiles en HONOR X5 Plus. CI solo certifica importación, regresiones y exportación.
- **Pendiente de contenido:** la ciudad GLB y los interiores transitables siguen bloqueados por la fuente/exportación; faltan los GLB finales de VELOCITY y BASTION. No se modificaron `main`, RAZE ni IGNIS X1.


## Anexo de reproducibilidad — 2026-12-06

Artefactos de la misma revisión `d3e921f9e84d650176f1ff93a46932a3f746791d`:

- Fuente de recuperación: [LastImpact_Frontier_Recovery_Source](https://github.com/nicolasandinoleites-sketch/Last-impact-battle-royale-/actions/runs/47678558823/artifacts/15999498218), ZIP de 31,860,948 bytes; SHA-256 `09327b71e40af9ce1a949be3a23679d2c7af32e249736d496c85d536d6770e5a`.
- Logs de regresión: [LastImpact_Frontier_Recovery_Logs](https://github.com/nicolasandinoleites-sketch/Last-impact-battle-royale-/actions/runs/47678558823/artifacts/15999768446), ZIP de 10,758 bytes; SHA-256 `2fe361313692b6f9fd0201932e22af7d2bcf84946d230f02dc6047d341820850`.
- APK QA: [LastImpact_Frontier_Android_QA](https://github.com/nicolasandinoleites-sketch/Last-impact-battle-royale-/actions/runs/47678558826/artifacts/15999433394), ZIP de 72,591,339 bytes; SHA-256 `5843f5cb5206acf66c7b0f851fcb8e078aa718322cec6bc95499c9d1cec4ba04`.
- Logs Android: [LastImpact_Frontier_Android_Logs](https://github.com/nicolasandinoleites-sketch/Last-impact-battle-royale-/actions/runs/47678558826/artifacts/15999363775), ZIP de 12,161 bytes; SHA-256 `6cf21d0c5aca68d568ebb049de680d195e12ac6c26a70e36a5dcf1d1abf4359e`.

Los hashes anteriores corresponden a los ZIP descargables de GitHub Actions, no al APK interno ni a los archivos extraídos. Los dos jobs terminaron con conclusión `success`. Los avisos de deprecación de Node.js 20 pertenecen a las acciones auxiliares de GitHub Actions y no cambiaron la conclusión de las pruebas. La exportación no sustituye la prueba de instalación y ejecución en hardware real.
