import 'package:flutter/material.dart';
import 'package:horario_escolar/core/theme/app_themes.dart';
import 'package:url_launcher/url_launcher.dart';

const String _githubProfileUrl = 'https://github.com/rafa11512';

/// Abre la ventana flotante "Acerca de" sobre la vista actual.
Future<void> showAboutDialogModal(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const AboutDialogModal(),
  );
}

/// Ventana modal flotante con informacion del proyecto, version y autor.
class AboutDialogModal extends StatelessWidget {
  const AboutDialogModal({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 640;

    return AlertDialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: isCompact ? 16 : 40,
        vertical: 24,
      ),
      titlePadding: const EdgeInsets.fromLTRB(20, 14, 12, 0),
      contentPadding: const EdgeInsets.fromLTRB(24, 10, 24, 12),
      title: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: palette.accentPrimary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Acerca de',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: palette.settingsSurfaceText,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Cerrar',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: const SingleChildScrollView(
          child: _AboutContent(compact: true),
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cerrar'),
        ),
      ],
    );
  }
}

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
            child: const _AboutContent(compact: false),
          ),
        ),
      ),
    );
  }
}

class _AboutContent extends StatelessWidget {
  const _AboutContent({required this.compact});

  final bool compact;

  Future<void> _openGithubProfile(BuildContext context) async {
    final uri = Uri.parse(_githubProfileUrl);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo abrir el navegador: $_githubProfileUrl'),
          ),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo abrir el enlace de GitHub.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.school_outlined,
          size: compact ? 52 : 60,
          color: palette.accentPrimary,
        ),
        const SizedBox(height: 12),
        Text(
          'Organizador de Horario Escolar',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: compact ? 20 : 22,
            fontWeight: FontWeight.w700,
            color: palette.settingsSurfaceText,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Version 2.0 (SQLite Local + Multiplataforma)',
          textAlign: TextAlign.center,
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
            fontSize: 13.5,
            height: 1.45,
            color: palette.settingsSurfaceText,
          ),
        ),
        const SizedBox(height: 18),
        Divider(color: palette.settingsSurfaceBorder),
        const SizedBox(height: 14),
        Text(
          'DISENADO POR',
          style: TextStyle(
            fontSize: 11.5,
            letterSpacing: 1.1,
            color: palette.textMuted,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Rafael Piedra S.',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: palette.settingsSurfaceText,
          ),
        ),
        const SizedBox(height: 12),
        Tooltip(
          message: 'Abrir perfil de GitHub ($_githubProfileUrl)',
          child: Material(
            color: palette.bgCard,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => _openGithubProfile(context),
              child: Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: palette.settingsSurfaceBorder),
                ),
                child: SizedBox(
                  width: 26,
                  height: 26,
                  child: CustomPaint(
                    painter: _GitHubMarkPainter(
                      color: palette.settingsSurfaceText,
                    ),
                  ),
                ),
              ),
            ),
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
