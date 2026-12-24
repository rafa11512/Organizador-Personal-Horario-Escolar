<div align="center">
  <img src="assets/branding/app_icon_512.png" alt="Icono de Organizador de Horario Escolar" width="88" />
  <h1>Organizador de Horario Escolar (v2.0)</h1>
  <p>
    Aplicacion multiplataforma para planificar, comparar y optimizar horarios academicos de forma visual antes y durante la inscripcion escolar.
  </p>

  <p>
    <a href="https://github.com/rafa11512/Organizador-Personal-Horario-Escolar-v1/releases/latest">
      <img src="https://img.shields.io/badge/Releases-v2.0.0-0ea5e9?style=for-the-badge&logo=github&logoColor=white" alt="GitHub Releases v2.0.0" />
    </a>
    <a href="https://github.com/rafa11512/Organizador-Personal-Horario-Escolar-v1/releases/latest/download/OrganizadorHorario-v2.0.0-Android.apk">
      <img src="https://img.shields.io/badge/Descargar_APK-Android_7%2B-10b981?style=for-the-badge&logo=android&logoColor=white" alt="Descargar APK para Android" />
    </a>
    <a href="https://github.com/rafa11512/Organizador-Personal-Horario-Escolar-v1/releases/latest/download/OrganizadorHorario-v2.0.0-Win64-Portable.zip">
      <img src="https://img.shields.io/badge/Descargar_Portable-Windows_x64-3b82f6?style=for-the-badge&logo=windows&logoColor=white" alt="Descargar Portable para Windows" />
    </a>
  </p>

  <p>
    <a href="https://github.com/rafa11512/Organizador-Personal-Horario-Escolar-v1/releases/latest">Ver todas las descargas y hashes SHA-256</a>
    ·
    <a href="https://github.com/rafa11512/Organizador-Personal-Horario-Escolar-v1/tree/v1-web">Rama v1-web (version web estatica)</a>
  </p>
</div>

---

## Que es y para que sirve?

Armar un horario escolar implica revisar listas de materias, comparar grupos y docentes, evitar cruces de horarios y reducir huecos innecesarios entre clases. Hacerlo en hojas de calculo vuelve lento detectar empalmes y comparar distintas alternativas.

**Organizador de Horario Escolar** (`HorarioEscolar.app`) ofrece un entorno visual local-first donde registras tus materias, grupos, aulas y docentes una sola vez, y activas o desactivas opciones con un toque para comparar propuestas en tiempo real, tanto en computadora Windows como en telefono o tableta Android.

---

## Capturas reales de la aplicacion

### Escritorio (Windows) — Deteccion visual de empalmes y multiples materias
Cuando dos grupos seleccionados se cruzan en el mismo dia y rango horario, la cuadricula divide las columnas en paralelo, marca el borde de alerta y actualiza el indicador **Con empalmes** en el resumen lateral.

![Escritorio con varias materias y empalme detectado](docs/screenshots/desktop_horario_empalmes.png)

---

### Escritorio (Windows) — Propuesta limpia en tema Claro
Al elegir otra combinacion o cambiar de borrador, los colores por materia facilitan identificar bloques libres, aulas y carga total **Sin empalmes**.

![Escritorio con horario definitivo sin empalmes en tema claro](docs/screenshots/desktop_horario_claro.png)

---

### Configuracion flotante, Gestor de Materias y Ranking de Profesores
El boton **Configuracion** abre una ventana flotante sobre la vista actual para ajustar periodo, dias visibles, rango de horas, 7 temas completos, tamano numerico de letra (`11` a `18`), 4 estilos de cuadricula con vista previa en vivo (`Estandar` por defecto) y respaldos. **Acerca de** tambien se abre como ventana flotante con acceso al repositorio.

| Ventana flotante de Configuracion | Gestor de Materias (encabezado fijo) |
| :---: | :---: |
| ![Ventana flotante de configuracion](docs/screenshots/desktop_configuracion_modal.png) | ![Gestor de materias y grupos](docs/screenshots/desktop_gestor_materias.png) |

Desde **Ranking de Profesores** puedes alternar entre **Lista** estructurada o cuadricula (**Grande**, **Mediana**, **Chica**), destacando con borde dorado a los docentes calificados con **5.0 estrellas**.

![Ranking de profesores en vista lista con docentes de 5 estrellas destacados](docs/screenshots/desktop_ranking_profesores.png)

---

### Version movil y tableta (Android)
La interfaz se adapta automaticamente con barra de navegacion inferior, interruptor entre **Vista por Dia** (tarjetas detalladas con alerta de empalmes) y **Vista Semanal**, ademas de selector deslizable de grupos.

| Vista diaria movil | Cuadricula semanal movil |
| :---: | :---: |
| <img src="docs/screenshots/mobile_horario_dia.png" alt="Vista diaria en Android" width="290" /> | <img src="docs/screenshots/mobile_horario_semana.png" alt="Vista semanal en Android" width="290" /> |

---

## Publico objetivo

- **Estudiantes universitarios:** quienes eligen materias por creditos, arman su carga academica semestral y comparan multiples escenarios de reinscripcion.
- **Estudiantes de bachillerato o posgrado:** con bloques optativos, laboratorios o turnos mixtos.
- **Cualquier estudiante** que busque evaluar profesores, evitar cruces y exportar su horario definitivo en imagen HD o PDF sin depender de internet.

---

## Funcionalidades principales (v2.0)

### Planificacion y control visual
- **Interfaz responsiva multiplataforma:** barra lateral izquierda plegable (modo completo o compacto solo con iconos y tarjeta flotante de `Resumen de Carga`), arbol de grupos en escritorio; `NavigationRail` en tableta; barra inferior, vista diaria o semanal y panel deslizable en Android.
- **Deteccion automatica de empalmes:** identifica colisiones entre horarios seleccionados y divide visualmente los bloques superpuestos en columnas paralelas.
- **Metricas en tiempo real y zoom persistente:** materias activas, horas por semana, creditos totales, promedio de profesores, horas muertas, estado de empalmes y nivel de zoom calibrado guardado en la base de datos.

### Gestion academica y comparacion
- **Gestor de Materias y Grupos:** barra superior estatica al desplazarse, alta, edicion y borrado en cascada de materias (codigo, paleta de 30 colores, creditos, horas/semana) y grupos (clave, aula, docente y multiples bloques horarios).
- **Ranking de Profesores:** selector de vista (**Lista**, **Cuadricula grande**, **Cuadricula mediana**, **Cuadricula chica**), resaltado dorado para docentes de 5.0 estrellas, evaluacion de dificultad, etiquetas y resenas.
- **Gestor de Borradores:** selector en lista estructurada, creacion (con o sin copia de seleccion), renombrado, cambio rapido y eliminacion protegida.

### Personalizacion, respaldos y exportacion nativa
- **Temas, tipografia y estilos de cuadricula:** alternancia rapida Oscuro/Claro en cabecera, 7 temas completos en Configuracion (`Oscuro`, `Claro`, `Cyberpunk`, `Dracula`, `Pastel`, `Nordic`, `Retro Sepia`), selector numerico de tamano de letra para la vista principal (`11` a `18`, normal `14`) y 4 estilos de cuadricula (`Estandar` por defecto, `Glassmorphism`, `Redondeado`, `Puntos Minimalistas`) con recuadro de vista previa.
- **Base de datos SQLite local (`Drift`):** guardado automatico en `horario.db`. En Windows portable intenta guardar junto al `.exe` y usa `%APPDATA%` como respaldo automatico si la carpeta es de solo lectura.
- **Vista previa flotante de exportacion PNG HD y PDF:** previsualizacion interactiva antes de guardar imagen PNG o documento PDF (1 hoja y catalogo de materias), impresion directa y notificacion verde de confirmacion al guardar.
- **Copias de seguridad JSON:** exportacion e importacion compatible con respaldos de la version web `v1` (incluyendo limpieza de BOM UTF-8).

---

## Descarga e instalacion

### Opcion 1: Descargar compilados oficiales (GitHub Releases)

| Plataforma | Archivo | Descarga directa | Notas |
| :--- | :--- | :--- | :--- |
| **Android (7.0+ / minSdk 24)** | `OrganizadorHorario-v2.0.0-Android.apk` | [Descargar APK](https://github.com/rafa11512/Organizador-Personal-Horario-Escolar-v1/releases/latest/download/OrganizadorHorario-v2.0.0-Android.apk) | Habilita instalar apps de origen desconocido si Android lo solicita |
| **Windows x64 (Portable)** | `OrganizadorHorario-v2.0.0-Win64-Portable.zip` | [Descargar ZIP Portable](https://github.com/rafa11512/Organizador-Personal-Horario-Escolar-v1/releases/latest/download/OrganizadorHorario-v2.0.0-Win64-Portable.zip) | Descomprime toda la carpeta y ejecuta `horario_escolar.exe` |
| **Verificacion de integridad** | `SHA256SUMS.txt` | [Ver en Releases](https://github.com/rafa11512/Organizador-Personal-Horario-Escolar-v1/releases/latest) | Permite comprobar hashes SHA-256 locales |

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
├── docs/
│   └── screenshots/             # Capturas reales de escritorio y movil
├── lib/
│   ├── core/                    # Constantes, utilidades de tiempo y 7 temas
│   ├── data/                    # Drift SQLite, resolvedor portable, JSON y PDF
│   ├── domain/                  # Modelos inmutables y motor de colisiones/metricas
│   ├── presentation/            # Providers Riverpod, shell responsivo y vistas
│   └── main.dart
├── android/                     # Configuracion nativa Android (minSdk 24)
├── windows/                     # Runner nativo Windows C++
├── scripts/package_releases.ps1 # Empaquetado release (.apk y portable .zip)
└── test/                        # Pruebas unitarias, de repositorio, PDF y widgets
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
