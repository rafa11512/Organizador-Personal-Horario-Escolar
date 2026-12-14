import 'package:flutter/material.dart';
import 'package:horario_escolar/core/theme/app_themes.dart';

/// Vista informativa del proyecto, arquitectura local y creditos.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: palette.settingsSurfaceBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: palette.settingsSurfaceBorder),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.school_outlined,
                  size: 60,
                  color: palette.accentPrimary,
                ),
                const SizedBox(height: 14),
                Text(
                  'Organizador de Horario Escolar',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: palette.settingsSurfaceText,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Version 2.0 (SQLite Local + Multiplataforma)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: palette.accentPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Herramienta interactiva disenada para ayudar a los estudiantes a planificar su reinscripcion, detectar empalmes, comparar borradores y evaluar docentes de forma visual y privada en su dispositivo.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.45,
                    color: palette.settingsSurfaceText,
                  ),
                ),
                const SizedBox(height: 20),
                Divider(color: palette.settingsSurfaceBorder),
                const SizedBox(height: 16),
                Text(
                  'CREADO Y DISENADO POR',
                  style: TextStyle(
                    fontSize: 11.5,
                    letterSpacing: 1.1,
                    color: palette.textMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Rafael Piedra Sanchez',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: palette.settingsSurfaceText,
                  ),
                ),
                const SizedBox(height: 6),
                SelectableText(
                  'https://github.com/rafa11512',
                  style: TextStyle(
                    fontSize: 13,
                    color: palette.accentPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
