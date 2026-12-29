<div align="center">
  <img src="assets/branding/app_icon_512.png" alt="Icono de Organizador de Horario Escolar" width="92" />
  <h1>Organizador de Horario Escolar (v2.0)</h1>
  <p>
    Aplicacion multiplataforma local-first para disenar, comparar y optimizar horarios academicos antes y durante la inscripcion escolar en Windows y Android.
  </p>

  <p>
    <a href="https://organizador-personal-horario-escola.vercel.app/">
      <img src="https://img.shields.io/badge/Abrir_Web-Version_Funcional-8b5cf6?style=for-the-badge&logo=vercel&logoColor=white" alt="Abrir version web visitable funcional" />
    </a>
    <a href="https://github.com/rafa11512/Organizador-Personal-Horario-Escolar/releases/latest">
      <img src="https://img.shields.io/badge/Releases-v2.0.0-0ea5e9?style=for-the-badge&logo=github&logoColor=white" alt="GitHub Releases v2.0.0" />
    </a>
    <a href="https://github.com/rafa11512/Organizador-Personal-Horario-Escolar/releases/latest/download/OrganizadorHorario-v2.0.0-Android.apk">
      <img src="https://img.shields.io/badge/Descargar_APK-Android_7%2B-10b981?style=for-the-badge&logo=android&logoColor=white" alt="Descargar APK para Android" />
    </a>
    <a href="https://github.com/rafa11512/Organizador-Personal-Horario-Escolar/releases/latest/download/OrganizadorHorario-v2.0.0-Win64-Portable.zip">
      <img src="https://img.shields.io/badge/Descargar_Portable-Windows_x64-3b82f6?style=for-the-badge&logo=windows&logoColor=white" alt="Descargar Portable para Windows" />
    </a>
  </p>

  <p>
    <a href="https://organizador-personal-horario-escola.vercel.app/">Version web visitable funcional (Vercel)</a>
    ·
    <a href="https://github.com/rafa11512/Organizador-Personal-Horario-Escolar/releases/latest">Ver todas las descargas y hashes SHA-256</a>
    ·
    <a href="https://github.com/rafa11512/Organizador-Personal-Horario-Escolar/tree/v1-web">Rama v1-web (codigo version web)</a>
  </p>
</div>

---

## Que es y para que sirve?

Planear un semestre implica revisar ofertas de grupos, evaluar profesores, evitar cruces entre materias y reducir horas muertas. Hacerlo manualmente en hojas de calculo vuelve lento probar distintas combinaciones.

**Organizador de Horario Escolar** (`HorarioEscolar.app`) centraliza tus materias, grupos, aulas, docentes y borradores (`Opcion A`, `Opcion B`, etc.) en una base SQLite local. Al activar o alternar cualquier grupo ves el impacto al instante: colisiones en paralelo, horas libres resaltadas, promedio docente, creditos totales y comparativa directa entre propuestas, todo offline en **Windows** y **Android**.

---

## Recorrido visual de la aplicacion

### 1. Guia interactiva inicial y tema Claro en escritorio
Al abrir la aplicacion por primera vez (o al pulsar **Ver guia de uso** en Configuracion), una guia interactiva de 3 pantallas resume el flujo clave. En la vista principal de escritorio, la interfaz se distribuye en barra lateral plegable, cuadricula semanal con zoom persistente y arbol de grupos con vista previa fantasma al pasar el raton.

<p align="center">
  <img src="docs/screenshots/desktop_horario_claro.png" alt="Escritorio con horario limpio en tema claro" width="100%" />
</p>

| Guia interactiva al primer inicio (3 pasos) | Comparador de borradores lado a lado |
| :---: | :---: |
| <img src="docs/screenshots/desktop_guia_inicio.png" alt="Guia interactiva inicial" width="100%" /> | <img src="docs/screenshots/desktop_comparador_borradores.png" alt="Comparador de borradores lado a lado" width="100%" /> |

### 2. Comparacion de borradores y deteccion de empalmes
Cuando dos grupos se cruzan en el mismo dia y rango horario, la grilla divide los bloques en columnas paralelas con borde de alerta. Con **Comparar**, visualizas frente a frente dos propuestas (`Opcion A` vs `Opcion B`) con horas muertas, horario de entrada/salida, promedio de profesores, diferencias exactas por materia y activacion con un clic.

<p align="center">
  <img src="docs/screenshots/desktop_horario_empalmes.png" alt="Deteccion visual de empalmes en modo oscuro" width="100%" />
</p>

### 3. Gestor de Materias, Ranking de Profesores y Configuracion
- **Gestor de Materias:** encabezado fijo superior durante el desplazamiento, indicador lateral de color por materia y CRUD completo en cascada.
- **Ranking de Profesores:** alterna entre **Lista** o cuadricula (**Grande**, **Mediana**, **Chica**), destacando con borde dorado a los docentes con **5.0 estrellas**.
- **Configuracion:** ventana flotante con periodo, dias activos, rango horario, 7 temas visuales, tamano numerico de letra (`11` a `18`), 4 estilos de cuadricula con vista previa en vivo, acceso a la guia de uso, estado de base SQLite local y **Acerca de**.

| Gestor de Materias | Ranking de Profesores |
| :---: | :---: |
| <img src="docs/screenshots/desktop_gestor_materias.png" alt="Gestor de materias con barra de color lateral" width="100%" /> | <img src="docs/screenshots/desktop_ranking_profesores.png" alt="Ranking de profesores" width="100%" /> |

<p align="center">
  <img src="docs/screenshots/desktop_configuracion_modal.png" alt="Ventana flotante de configuracion" width="82%" />
</p>

### 4. Experiencia movil en Android y Widget de inicio
La app movil reorganiza la navegacion en **3 pestanas limpias** (**Horario**, **Profes**, **Materias**), mueve **Configuracion** y **Acerca de** al encabezado superior e incorpora **gestos nativos**: pellizco para hacer zoom en la vista semanal, pulsacion larga en vista diaria para acciones rapidas y un **Widget nativo de Android** sincronizado automaticamente con tu borrador activo.

| Vista diaria con tarjetas y acciones | Vista semanal con zoom por pellizco |
| :---: | :---: |
| <img src="docs/screenshots/mobile_horario_dia.png" alt="Vista diaria en Android" width="320" /> | <img src="docs/screenshots/mobile_horario_semana.png" alt="Vista semanal en Android" width="320" /> |

---

## Funcionalidades destacadas (v2.0)

### Planificacion y comparacion
- **Comparador lado a lado de borradores (PC / Tableta):** contrasta horas muertas, ventana de entrada/salida, promedio docente, carga total y grupos distintos con activacion directa.
- **Resaltado de horas muertas:** al pulsar **Horas muertas** en el resumen, la grilla destaca los huecos libres entre clases del dia.
- **Deteccion visual de empalmes:** columnas paralelas automaticas, indicador en barra lateral y alerta en tarjetas moviles.
- **Vista previa fantasma al pasar el raton (Windows):** posiciona el puntero sobre un grupo en *Materias y Grupos* para previsualizar sus bloques en la grilla sin activarlo.

### Flujo agil, seguridad y recuperacion
- **Deshacer (`Undo`) inmediato:** tras eliminar una materia, grupo o borrador, recargar respaldo o limpiar todo, una notificacion ofrece **Deshacer** para restaurar el estado exacto.
- **Limpiar todo (Empezar en blanco):** vacia las materias de ejemplo conservando tema, idioma visual y preferencias para capturar tu semestre real desde cero.
- **Guia rapida de 3 pantallas:** se muestra al primer arranque justo despues de la animacion inicial (`<= 3.5 s`) y puede reabrirse desde *Configuracion*.

### Experiencia nativa en Windows y Android
- **Atajos de teclado en Windows:** `Ctrl+1/2/3` cambia de vista, `Ctrl+P` abre vista previa PDF, `Ctrl+S` guarda respaldo JSON, `Ctrl+Z` deshace la ultima accion, `Ctrl++` / `Ctrl+-` / `Ctrl+0` ajusta zoom y `Ctrl+F` enfoca el buscador.
- **Ventana persistente en Windows:** recuerda posicion, tamano y estado maximizado entre sesiones con tamano minimo seguro.
- **Widget nativo en Android (`Horario Escolar`):** muestra las clases de hoy desde la pantalla de inicio, distingue empalmes, permite navegar entre dias y abrir la app al instante.

### Personalizacion y exportacion
- **7 temas completos y 4 estilos de cuadricula:** alternancia rapida Claro/Oscuro en cabecera y ajuste fino en Configuracion (`Estandar`, `Glassmorphism`, `Redondeado`, `Puntos Minimalistas`).
- **Base de datos SQLite local (`Drift`):** en Windows portable guarda junto al `.exe` con respaldo automatico a `%APPDATA%` si la ruta es de solo lectura.
- **Exportacion unificada HD:** menu **Exportar** con vista previa antes de guardar **Imagen PNG** o **PDF** (horario + catalogo completo), y menu **Respaldo** compatible con JSON de `v1` y `v2`.

---

## Version Web en linea (`v1-web`)

Prefieres usar el organizador sin instalar nada en tu computadora? La version web (`v1-web`) esta desplegada y lista para usarse directamente desde el navegador:

<div align="center">
  <p>
    <a href="https://organizador-personal-horario-escola.vercel.app/">
      <img src="https://img.shields.io/badge/Abrir_Version_Web-Visitable_Funcional-8b5cf6?style=for-the-badge&logo=vercel&logoColor=white" alt="Abrir Version Web Funcional en Vercel" />
    </a>
  </p>
  <p>
    <strong>URL directa:</strong> <a href="https://organizador-personal-horario-escola.vercel.app/">https://organizador-personal-horario-escola.vercel.app/</a>
  </p>
</div>

- **Que incluye:** todas las herramientas de la version de escritorio (comparador de borradores lado a lado, vista previa fantasma, horas muertas, atajos de teclado, guia rapida de 3 pantallas, 7 temas, estilos de cuadricula, ranking docente y exportacion PNG HD / PDF).
- **Guardado automatico en navegador:** persiste tus horarios de forma local en `localStorage` y conserva compatibilidad total mediante respaldo `.json` con las apps nativas de **Windows** y **Android**.
- **Codigo fuente web:** disponible en la rama [v1-web](https://github.com/rafa11512/Organizador-Personal-Horario-Escolar/tree/v1-web).

---

## Descarga e instalacion

### Opcion 1: Descargar compilados oficiales (GitHub Releases)

| Plataforma | Archivo | Descarga directa | Notas |
| :--- | :--- | :--- | :--- |
| **Web (Navegador en linea)** | Version web visitable funcional (`v1-web`) | [Abrir en Vercel](https://organizador-personal-horario-escola.vercel.app/) | Funciona directo en el navegador guardando tus datos en `localStorage` |
| **Android (7.0+ / minSdk 24)** | `OrganizadorHorario-v2.0.0-Android.apk` | [Descargar APK](https://github.com/rafa11512/Organizador-Personal-Horario-Escolar/releases/latest/download/OrganizadorHorario-v2.0.0-Android.apk) | Habilita instalar apps de origen desconocido si Android lo solicita |
| **Windows x64 (Portable)** | `OrganizadorHorario-v2.0.0-Win64-Portable.zip` | [Descargar ZIP Portable](https://github.com/rafa11512/Organizador-Personal-Horario-Escolar/releases/latest/download/OrganizadorHorario-v2.0.0-Win64-Portable.zip) | Descomprime toda la carpeta y ejecuta `horario_escolar.exe` |
| **Verificacion de integridad** | `SHA256SUMS.txt` | [Ver en Releases](https://github.com/rafa11512/Organizador-Personal-Horario-Escolar/releases/latest) | Permite comprobar hashes SHA-256 locales |

### Opcion 2: Compilar desde codigo fuente

Requisitos: **Flutter SDK**, **Android SDK** (para `.apk`) y **Visual Studio** con herramientas C++ + Modo de desarrollador activo en Windows (para `.exe`).

```powershell
flutter pub get
flutter test
flutter build apk --release
flutter build windows --release
```

Para empaquetar ambos instalables y calcular `SHA256SUMS.txt` dentro de `dist/`:

```powershell
.\scripts\package_releases.ps1
```

---

## Arquitectura y tecnologias

- **Framework:** Flutter (Dart) para Android y Windows
- **Estado y reactividad:** Riverpod (`flutter_riverpod`)
- **Persistencia offline:** SQLite mediante Drift (`drift` + `sqlite3`) con migraciones versionadas (`schemaVersion: 3`)
- **Nativo plataforma:** Kotlin (`AppWidgetProvider` + `RemoteViewsService` + `MethodChannel`) en Android y C++ Win32 en Windows
- **Exportacion:** `pdf`, `printing`, `file_picker`, `share_plus`

```text
Organizador de Horario Escolar/
├── assets/
│   ├── branding/app_icon_512.png
│   ├── fonts/                       # Fuentes offline PlusJakartaSans y Roboto
│   ├── guide/                       # Imagenes de la guia inicial (slide_1..3)
│   └── initial_data.json            # Datos iniciales de ejemplo
├── docs/
│   └── screenshots/                 # Capturas reales de escritorio y movil
├── lib/
│   ├── core/                        # Constantes, utilidades horarias y 7 temas
│   ├── data/                        # Drift SQLite, canal widget Android, JSON y PDF
│   ├── domain/                      # Modelos inmutables y motor de metricas/colisiones
│   ├── presentation/                # Providers, shell responsivo, comparador y guia
│   └── main.dart
├── android/                         # Runner Android y widget nativo de inicio
├── windows/                         # Runner Win32 con persistencia de ventana
├── scripts/package_releases.ps1     # Empaquetado release (.apk y portable .zip)
└── test/                            # Pruebas unitarias, widget, PDF y repositorio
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
