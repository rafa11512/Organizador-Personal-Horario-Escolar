import 'package:flutter/material.dart';
import 'package:horario_escolar/core/theme/app_themes.dart';
import 'package:url_launcher/url_launcher.dart';

const String _githubProfileUrl = 'https://github.com/rafa11512';
const String _repoUrl =
    'https://github.com/rafa11512/Organizador-Personal-Horario-Escolar';

/// Bloque estructurado "Acerca de" pensado para integrarse en Configuracion.
class AboutInlineContent extends StatelessWidget {
  const AboutInlineContent({super.key});

  Future<void> _launchExternal(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo abrir el navegador: $url')),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo abrir el enlace externo.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final badgeFg = contrastForegroundFor(palette.accentPrimary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: palette.accentPrimary,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                Icons.calendar_today_rounded,
                size: 22,
                color: badgeFg,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Organizador de Horario Escolar',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: palette.settingsSurfaceText,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: palette.accentPrimary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: palette.accentPrimary.withValues(
                              alpha: 0.35,
                            ),
                          ),
                        ),
                        child: Text(
                          'v2.0',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: palette.accentPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'SQLite Local · Multiplataforma (Windows y Android)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: palette.accentPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'Herramienta interactiva para planificar tu reinscripcion, detectar empalmes, comparar borradores y evaluar docentes de forma visual y privada en tu dispositivo.',
          style: TextStyle(
            fontSize: 12.5,
            height: 1.45,
            color: palette.textMuted,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: palette.bgCard,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: palette.borderColor),
          ),
          child: Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'DISENADO POR',
                    style: TextStyle(
                      fontSize: 10.5,
                      letterSpacing: 0.9,
                      fontWeight: FontWeight.w700,
                      color: palette.textMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Rafael Piedra S.',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: palette.settingsSurfaceText,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Tooltip(
                    message: 'Abrir repositorio del proyecto',
                    child: OutlinedButton.icon(
                      onPressed: () => _launchExternal(context, _repoUrl),
                      icon: const Icon(Icons.code_rounded, size: 16),
                      label: const Text('Repositorio'),
                    ),
                  ),
                  Tooltip(
                    message: 'Abrir perfil de GitHub ($_githubProfileUrl)',
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          _launchExternal(context, _githubProfileUrl),
                      icon: SizedBox(
                        width: 16,
                        height: 16,
                        child: CustomPaint(
                          painter: _GitHubMarkPainter(
                            color: palette.settingsSurfaceText,
                          ),
                        ),
                      ),
                      label: const Text('rafa11512'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Dibuja la silueta oficial simplificada del isotipo de GitHub.
class _GitHubMarkPainter extends CustomPainter {
  const _GitHubMarkPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 24.0;
    final scaleY = size.height / 24.0;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    final path = Path()
      ..moveTo(12, 0.5)
      ..cubicTo(5.37, 0.5, 0, 5.87, 0, 12.5)
      ..cubicTo(0, 17.8, 3.44, 22.3, 8.21, 23.89)
      ..cubicTo(8.81, 24.0, 9.03, 23.63, 9.03, 23.31)
      ..cubicTo(9.03, 23.02, 9.02, 22.07, 9.01, 21.06)
      ..cubicTo(5.67, 21.79, 4.97, 19.64, 4.97, 19.64)
      ..cubicTo(4.42, 18.25, 3.63, 17.88, 3.63, 17.88)
      ..cubicTo(2.54, 17.13, 3.71, 17.15, 3.71, 17.15)
      ..cubicTo(4.92, 17.24, 5.56, 18.39, 5.56, 18.39)
      ..cubicTo(6.63, 20.23, 8.38, 19.7, 9.07, 19.39)
      ..cubicTo(9.18, 18.61, 9.49, 18.08, 9.83, 17.78)
      ..cubicTo(7.17, 17.48, 4.37, 16.45, 4.37, 11.84)
      ..cubicTo(4.37, 10.53, 4.84, 9.46, 5.61, 8.62)
      ..cubicTo(5.49, 8.32, 5.07, 7.09, 5.73, 5.44)
      ..cubicTo(5.73, 5.44, 6.74, 5.12, 9.03, 6.67)
      ..cubicTo(9.99, 6.4, 11.01, 6.27, 12.03, 6.26)
      ..cubicTo(13.05, 6.27, 14.07, 6.4, 15.03, 6.67)
      ..cubicTo(17.32, 5.12, 18.33, 5.44, 18.33, 5.44)
      ..cubicTo(18.99, 7.09, 18.57, 8.32, 18.45, 8.62)
      ..cubicTo(19.22, 9.46, 19.69, 10.53, 19.69, 11.84)
      ..cubicTo(19.69, 16.46, 16.88, 17.47, 14.21, 17.77)
      ..cubicTo(14.64, 18.14, 15.02, 18.87, 15.02, 19.99)
      ..cubicTo(15.02, 21.6, 15.01, 22.9, 15.01, 23.31)
      ..cubicTo(15.01, 23.63, 15.22, 24.01, 15.83, 23.89)
      ..cubicTo(20.57, 22.3, 24.0, 17.8, 24.0, 12.5)
      ..cubicTo(24.0, 5.87, 18.63, 0.5, 12, 0.5)
      ..close();

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GitHubMarkPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
