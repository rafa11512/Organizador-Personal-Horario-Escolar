# Organizador de Horario Escolar

Herramienta interactiva para planificar, comparar y optimizar horarios académicos de forma visual antes y durante los procesos de inscripción o reinscripción escolar.

---

## ¿Qué es y para qué sirve?

Armar un horario escolar suele implicar revisar listas largas de materias, comparar distintos grupos y profesores, evitar cruces de horas y tratar de no dejar huecos innecesarios entre clases. Hacer esto en hojas de cálculo o en papel vuelve lento detectar empalmes y comparar alternativas.

**Organizador de Horario Escolar** (`HorarioEscolar.app`) resuelve este problema ofreciendo un entorno visual donde registras tus materias, grupos y docentes una sola vez, y luego activas o desactivas opciones con un clic para ver cómo se arma tu semana en tiempo real.

---

## Público objetivo

- **Estudiantes universitarios:** especialmente quienes eligen materias por créditos, arman su carga académica semestral o compiten por cupos durante la reinscripción.
- **Estudiantes de bachillerato o posgrado:** con horarios flexibles, bloques optativos o turnos mixtos.
- **Cualquier estudiante** que desee comparar múltiples propuestas de horario, evaluar docentes y exportar su horario final en imagen o PDF.

---

## ¿Qué busca el proyecto?

1. **Claridad visual inmediata:** detectar conflictos de horario y tiempos muertos al instante sin cálculos manuales.
2. **Comparación sin riesgo:** permitir probar varias combinaciones de horario mediante borradores antes de tomar una decisión definitiva.
3. **Independencia y portabilidad:** funcionar sin depender de servicios externos obligatorios ni bases de datos complejas, manteniendo los respaldos en manos del usuario.
4. **Evolución multiplataforma:** usar esta versión web (`v1.x`) como base funcional y prototipo para dar el salto a una aplicación nativa multiplataforma (`v2.0`) en escritorio, celulares y tabletas.

---

## Funcionalidades principales (v1.1)

### Planificación y control visual
- **Cuadrícula semanal interactiva:** visualización por días y bloques horarios con control de zoom.
- **Panel lateral de Materias y Grupos:** menú tipo árbol para encender o apagar grupos al instante desde la misma vista del horario.
- **Detección automática de empalmes:** identifica colisiones entre horarios seleccionados y divide visualmente los bloques superpuestos en columnas para distinguir el conflicto.

### Métricas en tiempo real
El panel de resumen lateral calcula automáticamente con base en los grupos activos:
- Número de materias seleccionadas.
- Horas totales por semana.
- Créditos totales acumulados.
- Promedio de calificación de los docentes seleccionados.
- Horas muertas (tiempos libres entre clases dentro de un mismo día).
- Indicador de estado (sin empalmes o con empalmes detectados).

### Gestión académica y comparación
- **Gestor de Materias y Grupos:** alta, edición y eliminación de materias (código, nombre, color, créditos, horas/semana) y de múltiples grupos por materia (clave, aula, profesor, etiquetas y bloques de horario).
- **Ranking de Profesores:** vista dedicada para consultar y evaluar docentes con calificación de 1 a 5 estrellas, nivel de dificultad y reseñas.
- **Gestor de Borradores:** creación, renombrado, cambio rápido y eliminación de distintas propuestas de horario (por ejemplo, *Opción A*, *Plan B*, *Turno Matutino*).

### Personalización y exportación
- **Cambio rápido de apariencia:** botón en cabecera para alternar entre modo **Oscuro** y **Claro**.
- **Configuración avanzada:**
  - Selección de días visibles (`Lun` a `Dom`) y rango de horas (`00:00` a `23:00`).
  - **7 temas completos:** Oscuro, Claro, Cyberpunk, Drácula, Pastel, Nordic y Retro Sepia.
  - **4 estilos de cuadrícula:** Estándar, Glassmorphism, Redondeado y Puntos Minimalistas.
- **Exportación:**
  - Descarga del horario en imagen **PNG** (`html2canvas`).
  - Impresión / exportación a **PDF** del horario actual o de un reporte completo de materias registradas.
- **Copias de respaldo en JSON:** funciones **Guardar Copia** y **Cargar Copia** para exportar, respaldar o trasladar tu catálogo de materias entre dispositivos, además de **Recargar** para volver a los datos iniciales.

---

## Tecnologías y estructura del proyecto

Construido con tecnologías web estándar, sin frameworks pesados ni compilación obligatoria:

- **Estructura:** HTML5 semántico (`index.html`)
- **Estilos:** CSS3 nativo con variables, Flexbox y CSS Grid (`css/styles.css`)
- **Lógica:** JavaScript ES6+ (`js/app.js`)
- **Librerías locales incluidas:** Lucide Icons (`js/lucide.min.js`) y `html2canvas` (`js/html2canvas.min.js`)
- **Datos base:** plantilla de ejemplo en JSON (`data/initial_data.json`)

```text
Organizador de Horario Escolar/
├── index.html               # Punto de entrada y estructura principal de la interfaz
├── css/
│   └── styles.css           # Sistema de temas, estilos de cuadrícula y diseño visual
├── js/
│   ├── app.js               # Lógica de estado, colisiones, métricas, vistas y exportación
│   ├── lucide.min.js        # Iconografía local
│   └── html2canvas.min.js   # Renderizado del horario a imagen PNG
├── data/
│   └── initial_data.json    # Datos de ejemplo iniciales
├── server.js                # Servidor local opcional (heredado de la v1.0)
└── README.md                # Documentación del proyecto
```

---

## Uso y despliegue

### Uso en navegador o hosting estático (Vercel / GitHub Pages)
1. Clona o descarga este repositorio.
2. Puedes abrir `index.html` directamente en tu navegador o servir la carpeta con cualquier servidor estático (por ejemplo Vercel, GitHub Pages o Live Server).
3. Para conservar o mover tus materias entre navegadores y dispositivos, utiliza **Guardar Copia** (exporta `.json`) y **Cargar Copia** (importa `.json`).

---

## Hoja de ruta (Roadmap hacia v2.0)

La versión web actual funciona como primera versión estable (**v1.x**). El objetivo de la siguiente etapa (**v2.0**) es evolucionar el proyecto a una aplicación nativa multiplataforma manteniendo compatibilidad con los respaldos `.json` actuales:

- **Migración a Flutter (Dart):** una sola base de código para escritorio, celulares y tabletas.
- **Base de datos SQL interna (SQLite / Drift):** almacenamiento local estructurado y rápido (con archivo portable junto al ejecutable en Windows), conservando la importación/exportación `.json`.
- **Diseño 100% responsivo:** interfaz adaptada tanto a pantallas grandes como a uso táctil en teléfonos y tabletas.
- **Distribución multiplataforma:**
  - Versión portable para Windows (`.exe` / `.zip`) y paquete `.apk` para Android disponibles mediante **GitHub Releases**.
  - Publicación oficial en **Google Play Store** (`.aab`).
- **Sincronización opcional en la nube (v2.1):** inicio de sesión con Google y respaldo privado en **Google Drive** para mantener los horarios sincronizados entre PC, celular y tableta.

---

## Autor

Desarrollado y diseñado por **Rafael Piedra S.**  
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
