<div align="center">
  <img src="assets/branding/app_icon_512.png" alt="Icono de Organizador de Horario Escolar" width="88" />
  <h1>Organizador de Horario Escolar (Version Web)</h1>
  <p>
    Version web interactiva con todas las funciones de escritorio: planificacion visual de horarios, comparador lado a lado de borradores, deteccion de empalmes, evaluacion docente, atajos de teclado y exportacion PNG HD / PDF guardada en el navegador.
  </p>

  <p>
    <a href="https://organizador-personal-horario-escola.vercel.app/">
      <img src="https://img.shields.io/badge/Abrir_Web-Version_Funcional-8b5cf6?style=for-the-badge&logo=vercel&logoColor=white" alt="Abrir version web visitable funcional" />
    </a>
    <a href="https://github.com/rafa11512/Organizador-Personal-Horario-Escolar">
      <img src="https://img.shields.io/badge/Repositorio_Principal-Windows_%26_Android-0ea5e9?style=for-the-badge&logo=github&logoColor=white" alt="Repositorio Principal" />
    </a>
    <a href="https://github.com/rafa11512/Organizador-Personal-Horario-Escolar/releases/latest">
      <img src="https://img.shields.io/badge/Releases_Nativos-EXE_%26_APK-3b82f6?style=for-the-badge&logo=windows&logoColor=white" alt="Descargar Versiones Nativas" />
    </a>
  </p>

  <p>
    Version web visitable funcional: <a href="https://organizador-personal-horario-escola.vercel.app/">https://organizador-personal-horario-escola.vercel.app/</a>
  </p>
</div>

---

## Que incluye esta rama (`v1-web`)?

Esta rama adapta todas las herramientas de escritorio del proyecto **Organizador de Horario Escolar** (`HorarioEscolar.app`) directamente para navegador web, reemplazando SQLite local por almacenamiento persistente en el navegador (`window.localStorage`, con migracion automatica de datos guardados previamente en `horarioAppData` de la v1).

### Funcionalidades principales
- **Guia interactiva al primer inicio (3 pantallas):** animacion de bienvenida (`<= 3.5 s`) y recorrido visual rapido por las herramientas clave, reabrible desde **Configuracion -> Guia de Uso**.
- **Comparador lado a lado de borradores:** compara `Opcion A` vs `Opcion B` con horas muertas, ventana de entrada/salida, promedio docente, diferencias por materia y minicuadriculas paralelas.
- **Deteccion visual de empalmes y horas muertas:** columnas paralelas para bloques superpuestos y resaltado de huecos libres al pulsar **Horas muertas**.
- **Vista previa fantasma y barra lateral plegable:** pasa el cursor sobre un grupo para previsualizarlo sin activarlo, pliega el menu izquierdo a modo iconos y despliega el resumen flotante.
- **Atajos de teclado y recuperacion:** `Ctrl+1/2/3` cambia de pestana, `Ctrl+P` abre vista previa PDF, `Ctrl+S` descarga respaldo JSON, `Ctrl+Z` deshace eliminaciones o limpiezas (`Deshacer`), `Ctrl++`/`-`/`0` controla el zoom y `Ctrl+F` enfoca el buscador.
- **Personalizacion completa:** 7 temas visuales (`Oscuro`, `Claro`, `Cyberpunk`, `Dracula`, `Pastel`, `Nordic`, `Retro Sepia`), selector numerico de fuente (`11` a `18`), 4 estilos de cuadricula con vista previa y seccion **Acerca de** integrada en Configuracion.
- **Exportacion y respaldos JSON:** vista previa e impresion/descarga directa de **PNG HD** y **PDF**, importacion/descarga de copias `.json` compatibles con v1/v2 y opcion **Limpiar todo** para empezar desde cero.

---

## Despliegue y compilacion

**Version web visitable funcional en linea:** [https://organizador-personal-horario-escola.vercel.app/](https://organizador-personal-horario-escola.vercel.app/)

La carpeta `public/` contiene la compilacion estatica lista para **Vercel** (configurada en `vercel.json`) o cualquier hosting estatico.

Para ejecutar o recompilar localmente desde codigo fuente Flutter Web:

```powershell
flutter pub get
flutter test
flutter build web --release
```

---

## Estructura de la rama Web

```text
Organizador de Horario Escolar (v1-web)/
├── assets/
│   ├── branding/app_icon_512.png
│   ├── fonts/                       # Fuentes offline PlusJakartaSans y Roboto
│   ├── guide/                       # Imagenes de la guia rapida (slide_1..3)
│   └── initial_data.json            # Datos iniciales de ejemplo
├── lib/
│   ├── core/                        # Constantes, utilidades horarias y 7 temas
│   ├── data/
│   │   ├── backup/                  # Serializacion v1/v2 y descarga JSON en navegador
│   │   ├── export/                  # Descarga PNG HD e impresion/descarga PDF
│   │   ├── repositories/            # Repositorio reactivo respaldado por localStorage
│   │   ├── storage/                 # Adaptador window.localStorage y memoria
│   │   └── web/                     # Descargas Blob en navegador
│   ├── domain/                      # Modelos inmutables y motor de metricas/colisiones
│   ├── presentation/                # Providers, shell desktop, comparador y guia
│   └── main.dart
├── public/                          # Salida compilada lista para Vercel
├── web/                             # Plantilla index.html, manifest.json e iconos
├── vercel.json                      # Configuracion estatica para Vercel
└── pubspec.yaml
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
