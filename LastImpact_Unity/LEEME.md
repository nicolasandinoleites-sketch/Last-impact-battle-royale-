# LAST IMPACT · Piloto de Frontier

Proyecto independiente en Unity 6 LTS con URP. Esta escena concentra los modelos y controles que se probarán antes de migrar el resto del juego. La compilación de producción R0805 sigue disponible para comparar.

## Abrir y jugar

1. Descomprime el ZIP completo y añade la carpeta `LastImpact_Unity` en Unity Hub. El proyecto indica Unity `6000.0.63f1`. Unity necesita acceso a su registro de paquetes para descargar URP y glTFast la primera vez.
2. Cuando termine la importación, selecciona **Last Impact → Abrir piloto de Frontier**. El menú crea y abre la escena, configura URP y registra la escena para compilaciones.
3. Pulsa **Play** y haz clic dentro de la vista del juego para capturar el ratón. Ve a los pedestales para recoger armas, a la moto para conducirla o usa **T** para iniciar el despliegue. **E** salta de la nave y permite dirigir el descenso con la mochila.

| Acción | Escritorio | Android |
| --- | --- | --- |
| Mover o dirigir el descenso | WASD | Arrastrar desde la zona izquierda |
| Mirar | Ratón | Arrastrar en la zona derecha |
| Usar arma del pedestal, moto o salto | E | Usar |
| Cambiar entre dos ranuras | Q | Ranura |
| Apuntar y probar un disparo en las dianas | Clic derecho y clic izquierdo | Mira y Fuego |
| Explorar con cámara libre | Mantener Alt izquierdo y mover el ratón | Mantener y arrastrar Cámara |
| Inclinarse | Mantener Z o C | Mantener ‹ o › |
| Alternar operador | V | Operador |
| Iniciar vuelo | T | Nave |
| Cambiar calidad gráfica | G | Botón de calidad |
| Liberar el ratón | Esc | — |

Los perfiles guardan tu elección y modifican la escala de renderizado, sombras, antialiasing y objetivo de FPS. El contador del HUD mide los fotogramas reales durante el juego.

## Modelos incorporados

| Archivo de origen | Integración | Triángulos |
| --- | --- | ---: |
| sci-fi warrior 3d model.glb | Operador original | 13.298 |
| sci-fi warrior 3d model(1).glb | Operador con variante de color sobre el mismo modelo | 13.298 compartidos |
| mechanical jetpack 3d model.glb | Mochila de descenso | 10.754 |
| sci-fi spaceship 3d model.glb | Nave de despliegue | 27.277 |
| futuristic bike 3d model.glb | Moto de prueba | 18.820 |
| futuristic gun 3d model.glb | Vanguard | 18.999 |
| futuristic gun 3d model(1).glb | Ion | 12.309 |
| futuristic gun 3d model(2).glb | Helix | 19.000 |
| futuristic gun 3d model(3).glb | Nova | 19.000 |
| Reaper Assault Rifle.glb | Reaper | 9.137 |

Los GLB del operador eran idénticos byte a byte. Las dos apariencias comparten malla, textura y rig de 78 huesos. El clip original `dance_05` queda en el GLB. El piloto usa poses procedurales para marcha, apuntado, moto y caída. Se conservaron los mapas de material y UV. Las texturas del personaje y la nave se limitaron a 2048 px, y las demás a 1024 px.

## Estado de pruebas y Android

Se reimportaron en Blender los nueve GLB únicos y se comprobaron sus mallas, UV, texturas, materiales y el rig y clip del operador. El ZIP contiene el proyecto fuente. La compilación, la ejecución de la escena en Unity y la medición en el Honor X5 Plus quedan pendientes.

El perfil de Android está preparado para IL2CPP y ARM64. Para una compilación de prueba, instala **Android Build Support**, **SDK & NDK Tools** y **OpenJDK** desde Unity Hub. Genera la escena con el menú del proyecto, selecciona Android en **File → Build Profiles** y compila. El piloto usa el identificador `com.lastimpact.unitypilot`. Una futura actualización de producción debe usar `com.lastimpact.game`, la firma de la versión instalada, un código de versión superior y una estrategia de migración de datos.

El alcance actual es un campo de pruebas local. El mapa completo, el multijugador y la migración de progreso requieren trabajo adicional.

## Modo supervivencia local

Inicia el vuelo y salta. La ronda comienza al tocar suelo, dura 2:35 y tiene tres fases de zona. El anillo se cierra hacia el noreste e inflige daño creciente fuera de su límite. El airdrop aparece a los 45 segundos en el centro final de la zona y aterriza siete segundos después. **Usar** entrega Reaper y restaura hasta 40 puntos de vida. Si terminas la ronda o la zona te elimina, pulsa **Usar** para reiniciar el despliegue. El campo de tiro sigue disponible antes de iniciar el vuelo.

## Prueba automatizada dentro del juego

En la escena generada selecciona el objeto **Frontier · piloto** y activa **Run Play Mode Smoke** en el inspector antes de pulsar Play. En una compilación independiente también puedes pasar el argumento `-lastImpactSmoke`. La prueba controla la partida y escribe `[LAST IMPACT SMOKE] PASS` si pasan todos los pasos o `FAIL` con la acción que falló. El vuelo y el aterrizaje usan las transiciones normales. La prueba mueve al jugador a puntos conocidos y adelanta el reloj de la ronda para comprobar los eventos sin esperar los 155 segundos completos. Desactiva la casilla para probar manualmente.
