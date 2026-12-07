# Coconia

Juego de mundo abierto hecho en **Godot 4.7.2** sobre Camuñas (Toledo), en La Mancha. Es hermano de [Matritellus](https://github.com/LomoXSoft/Matritellus) (Madridejos) y comparte con él motor, vehículos, vecinos genéricos, creador de personaje, HUD y radio. Las calles y las casas salen de datos reales (OpenStreetMap, Catastro, IGN). Los textos van en manchego, con su traducción al inglés en `godot/scripts/loc.gd`.

Repositorio privado: https://github.com/LomoXSoft/Coconia

El estado del proyecto, el reparto de ficheros entre sesiones y lo pendiente están en `PROJECT_STATE.md`; las normas de trabajo, en `CLAUDE.md`.

## Carpetas

| Carpeta | Qué hay |
|---|---|
| `godot/` | El proyecto de Godot: `scripts/` (todo el código), `assets/`, `data/camunas/` (el pueblo horneado), `radio/` (emisoras) |
| `tools/` | Scripts de Python que hornean el pueblo, el escudo y los instaladores, y el que lanza las pruebas |
| `referencias/` | Material de referencia (no va en el juego) |
| `dist/` | Lo que se construye (instaladores). **No se sube al repo**: va como descarga de cada versión |

## Jugar y probar

- Jugar desde el proyecto: `play.bat`. Usa Godot en `C:\Users\luis_\Fable\tools\godot\`.
- Pruebas: siempre con `python tools/run_tests.py`, que espera al final con un límite de tiempo, guarda el registro en `logs/` y saca un resumen corto.
  - `python tools/run_tests.py`: la batería (todos los modos de `BATTERY`, uno por Godot, sin ventana).
  - `python tools/run_tests.py coconia`: las comprobaciones del pueblo.
  - `python tools/run_tests.py --boot`: carga el juego como un jugador, con el tiempo de cada paso.
  - `python tools/run_tests.py bench tam=1920x1080 --window`: rendimiento (sin ningún otro Godot abierto).
- Rehacer el mapa (solo Python): ver «Mapa de Camuñas» en `PROJECT_STATE.md`.

## Instaladores (siempre los tres)

| Plataforma | Comando | Sale en |
|---|---|---|
| Android | `python tools/make_apk.py X.Y.Z` | `dist/Coconia.apk`, firmado y con su versión |
| Windows | `python tools/make_installer.py` | `dist/Coconia-Instalador.exe` |
| Linux / Steam Machine | `python tools/make_linux.py` | `dist/Coconia-Linux.tar.gz` |

- **Primero el de Android**: escribe la versión en `godot/project.godot` y en el preset de Android (código de versión `X*10000 + Y*100 + Z`), y los otros dos la llevan desde ahí.
- **Firma de Android:** Coconia tiene clave propia, `coconia-release.keystore` (alias `coconia`), **fuera del repo**, en `C:/Users/luis_/Fable/tools/android`; su contraseña está en `coconia_keystore_pass.txt` al lado y nunca se escribe en ningún archivo del proyecto. Sin esos dos ficheros no se puede actualizar el juego en los móviles: guarda copia. El APK de 0.0.1 se firmó con la clave de Matritellus: quien lo tenga instalado debe desinstalarlo una vez.
- **Probar en el móvil por USB:** `MATRI_PRUEBA=1 python tools/make_apk.py` hace `dist/Coconia-prueba.apk`, que escribe su registro en `/sdcard/Android/data/com.lomoxgames.coconia/files/godot.log` (se lee con `adb pull`).
- **Windows:** el instalador acepta `/silent`, `/dir=<carpeta>` y `/nodesktop`; `Desinstalar.exe /silent` lo quita sin preguntar. Las partidas quedan en `%APPDATA%\Godot\app_userdata\Coconia`.
- **Linux:** el paquete lleva `instalar.sh`, `desinstalar.sh` y un `LEEME.txt`.

## Cómo se publica una versión

1. La batería de pruebas en verde: `python tools/run_tests.py`.
2. Los tres instaladores desde ese mismo estado, el de Android primero.
3. Commit y etiqueta anotada `vX.Y.Z`; `git push origin main vX.Y.Z`.
4. Release en GitHub con los tres ficheros, nombrados `Coconia-X.Y.Z-Windows.exe`, `Coconia-X.Y.Z-Android.apk` y `Coconia-X.Y.Z-Linux.tar.gz`, más `SHA256SUMS.txt` (hash, **dos espacios**, nombre) y las notas.
5. Un fallo encontrado después de publicar va en una versión nueva: los ficheros de una versión publicada no se cambian.
