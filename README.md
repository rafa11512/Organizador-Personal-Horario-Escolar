# Organizador de Horario Escolar (v2.0)

Herramienta multiplataforma para planificar, comparar y optimizar horarios academicos de forma visual antes y durante los procesos de inscripcion o reinscripcion escolar.

Descargas oficiales: [GitHub Releases](https://github.com/rafa11512/Organizador-Personal-Horario-Escolar-v1/releases/latest)  
*(La version web estatica clasica se conserva en la rama `v1-web`).*

---

## Que es y para que sirve?

Armar un horario escolar suele implicar revisar listas largas de materias, comparar distintos grupos y profesores, evitar cruces de horas y cuidar no dejar huecos innecesarios entre clases. Hacer esto manualmente en hojas de calculo vuelve lento detectar empalmes y comparar alternativas.

**Organizador de Horario Escolar** (`HorarioEscolar.app`) resuelve este problema ofreciendo un entorno visual donde registras tus materias, grupos y docentes una sola vez, y luego activas o desactivas opciones con un toque para ver tu semana armada en tiempo real.

---

## Publico objetivo

- **Estudiantes universitarios:** quienes eligen materias por creditos, arman su carga academica semestral o compiten por cupos durante la reinscripcion.
- **Estudiantes de bachillerato o posgrado:** con horarios flexibles, bloques optativos o turnos mixtos.
- **Cualquier estudiante** que desee comparar multiples propuestas de horario, evaluar docentes y exportar su horario final en imagen o PDF.

---

## Funcionalidades principales (v2.0)

### Planificacion y control visual
- **Interfaz responsiva multiplataforma:** barra lateral y arbol de grupos en escritorio; navegacion inferior, vista diaria o semanal y panel deslizable en celulares y tabletas.
- **Deteccion automatica de empalmes:** identifica colisiones entre horarios seleccionados y divide visualmente los bloques superpuestos en columnas paralelas.
- **Metricas en tiempo real:** materias activas, horas por semana, creditos totales, promedio de profesores, horas muertas y estado de empalmes.

### Gestion academica y comparacion
- **Gestor de Materias y Grupos:** alta, edicion y borrado en cascada de materias (codigo, color de 30 tonos, creditos, horas/semana) y grupos (clave, aula, docente, bloques horarios).
- **Ranking de Profesores:** evaluacion de docentes con calificacion de 1 a 5 estrellas, nivel de dificultad, etiquetas y resenas.
- **Gestor de Borradores:** creacion (con o sin copia de seleccion), renombrado, cambio rapido y eliminacion de propuestas de horario.

### Personalizacion, respaldos y exportacion nativa
- **Temas y estilos de cuadricula:** alternancia rapida Oscuro/Claro en cabecera, 7 temas completos en Configuracion (`Oscuro`, `Claro`, `Cyberpunk`, `Dracula`, `Pastel`, `Nordic`, `Retro Sepia`) y 4 estilos de cuadricula (`Estandar`, `Glassmorphism`, `Redondeado`, `Puntos Minimalistas`).
- **Base de datos SQLite local (`Drift`):** guardado automatico en `horario.db`. En Windows portable intenta guardar junto al `.exe` y usa `%APPDATA%` como respaldo automatico si la carpeta es de solo lectura.
- **Exportacion PNG HD:** captura completa del horario fuera de scroll lista para compartir o guardar.
- **Exportacion PDF (1 hoja y catalogo):** impresion o guardado directo en PDF del horario semanal y del catalogo completo de materias, con fuentes Roboto integradas sin conexion.
- **Copias de seguridad JSON:** exportacion e importacion compatible con respaldos de la version web `v1`.

---

## Tecnologias y estructura del proyecto

- **Framework:** Flutter (Dart) para Android y Windows
- **Estado:** Riverpod (`flutter_riverpod`)
- **Base de datos:** SQLite local mediante Drift (`drift` + `sqlite3`)
- **Exportacion y archivos:** `pdf`, `printing`, `file_picker`, `share_plus`

```text
Organizador de Horario Escolar/
├── assets/
│   ├── branding/app_icon_512.png
│   ├── fonts/                   # Fuentes Roboto offline para PDF
│   └── initial_data.json        # Datos de ejemplo iniciales
├── lib/
│   ├── core/                    # Constantes, utilidades de tiempo y 7 temas
│   ├── data/                    # Drift SQLite, resolvedor portable, JSON y PDF
│   ├── domain/                  # Modelos inmutables y motor de colisiones/metricas
│   ├── presentation/            # Providers Riverpod, shell responsivo y vistas
│   └── main.dart
├── android/                     # Configuracion nativa Android (minSdk 24)
├── windows/                     # Runner nativo Windows C++
├── scripts/package_releases.ps1 # Empaquetado release (.apk y portable .zip)
└── test/                        # Pruebas unitarias y de widget
```

---

## Instalacion y compilacion

### Opcion 1: Descargar version compilada (Releases)
1. Entra a [GitHub Releases](https://github.com/rafa11512/Organizador-Personal-Horario-Escolar-v1/releases/latest).
2. Descarga segun tu dispositivo:
   - **Android:** `OrganizadorHorario-v2.0.0-Android.apk`
   - **Windows portable:** `OrganizadorHorario-v2.0.0-Win64-Portable.zip` (descomprime y ejecuta `horario_escolar.exe`).
3. Opcionalmente verifica la integridad con el archivo `SHA256SUMS.txt` del mismo release.

### Opcion 2: Compilar desde codigo fuente
Requisitos: Flutter SDK, Android SDK (para `.apk`) y Visual Studio con herramientas C++ + Modo de desarrollador activo en Windows (para `.exe`).

```powershell
flutter pub get
flutter test
flutter build apk --release
flutter build windows --release
```

Tambien puedes generar ambos entregables y sus hashes SHA-256 en `dist/` ejecutando:

```powershell
.\scripts\package_releases.ps1
```

---

## Autor

Desarrollado y disenado por **Rafael Piedra S.**  
GitHub: [rafa11512](https://github.com/rafa11512)

<br>

<div align="center" style="font-family: monospace; white-space: pre; line-height: 1.2; letter-spacing: 0px;">
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠠⢤⣤⡀⠀⠀⠀⠀⠀⠀⢀⣤⠶⠦⡀⠀⠀⠀⠀⠀⠀⠀⠀<br />
⠀⠀⠀⠀⠀⠀⠀⢀⠴⡟⠛⠂⣼⠟⠸⠿⣷⣿⣷⡒⢿⡃⠘⣛⠾⣤⠀⠀⠀⠀⠀⠀⠀<br />
⠀⠀⠀⠀⠀⠀⡠⣥⢿⠟⣠⡾⠁⢘⣻⠿⠈⣯⣍⠻⡀⢿⣦⠹⡻⡌⢱⠀⠀⠀⠀⠀⠀<br />
⠀⠀⠀⠀⠀⡰⢻⡇⡞⣼⡟⢡⡾⣻⠏⢠⣶⡙⠻⡛⢿⡸⣿⡄⠁⢻⡘⣦⡀⠀⠀⠀⠀<br />
⠀⠀⠀⠀⢀⡇⣿⢸⢳⣿⢡⠏⡴⢋⣴⣿⣿⣿⣦⡈⢶⣧⢻⣧⠀⠘⡇⣀⢷⠀⠀⠀⠀<br />
⢀⡤⣠⠤⠼⠡⠏⣾⢸⣿⠘⣪⣥⣉⣩⣿⣿⣿⣦⣶⣶⡝⢸⣿⠀⠇⢃⣟⣸⠤⠤⢤⡤<br />
⠀⠙⢖⣬⣅⢠⢀⠐⢸⣏⠘⡗⠒⠚⣿⣿⣿⣿⡟⠒⠚⡏⡼⣿⠀⢺⠃⣀⣾⢠⠟⠋⠀<br />
⠀⠀⠀⠁⡜⣿⣺⣧⡀⠻⡀⢹⣿⣿⣿⣿⣿⣿⣿⣿⣿⣏⢽⡟⠰⠬⠾⠗⠐⠍⠀⠀⠀<br />
⠀⠀⠀⣸⠃⡇⢺⡆⣠⣄⠁⠈⣿⣿⣏⠿⡻⢏⣿⣿⣿⣿⢘⣡⡆⡄⣾⡌⠷⠅⠀⠀⠀<br />
⠀⠀⠀⢁⢰⣇⢸⡃⣿⢉⣡⣤⣬⠙⠻⠿⠿⠿⠿⢛⣋⣀⡈⢩⣥⣅⠙⢓⣬⣇⡀⠀⠀<br />
⠀⠀⠀⡌⢸⣿⢸⣇⢰⣿⣿⡏⣴⣦⣤⣤⣶⣶⡆⣿⣿⣿⣿⢸⣿⣿⠸⣿⡿⢖⢺⠀⠀<br />
⠀⠀⢠⠁⣿⢿⡆⣿⠀⢻⣿⡇⣿⣿⣿⣿⣿⣿⡇⢸⣿⣿⡟⠸⣿⣿⠀⣿⣿⠯⡽⠀⠀<br />
⠀⢠⢱⣧⣿⢸⣧⢻⡇⠈⣻⣷⢸⣿⣿⣿⣿⣷⡶⣼⣿⠏⢁⣄⣼⡏⢠⣿⡧⢵⠃⠀⠀<br />
⠀⣸⣾⢻⢹⡈⣿⡘⣷⢸⣛⣛⠸⣿⣿⣿⣿⡿⠇⠟⡁⣠⣬⢉⡛⢁⣼⣿⡯⠭⠆⠀⠀
</div>
