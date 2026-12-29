import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:horario_escolar/core/theme/app_themes.dart';

/// Guia interactiva a pantalla completa con un maximo de 3 pantallas fluidas.
///
/// Se muestra automaticamente en el primer arranque tras la animacion inicial
/// y puede volver a abrirse desde Configuracion.
class OnboardingGuideOverlay extends StatefulWidget {
  const OnboardingGuideOverlay({
    super.key,
    required this.onCompleted,
  });

  final VoidCallback onCompleted;

  @override
  State<OnboardingGuideOverlay> createState() => _OnboardingGuideOverlayState();
}

class _OnboardingGuideOverlayState extends State<OnboardingGuideOverlay> {
  final PageController _pageController = PageController();
  final FocusNode _focusNode = FocusNode(debugLabel: 'OnboardingGuideFocus');
  int _currentPage = 0;

  static const List<_GuideSlideData> _slides = <_GuideSlideData>[
    _GuideSlideData(
      badge: '1 · Planea sin empalmes',
      title: 'Arma tu horario perfecto en segundos',
      subtitle:
          'Activa o desactiva grupos y visualiza al instante empalmes, horas muertas y creditos totales.',
      assetPath: 'assets/guide/slide_1.png',
      accentColor: Color(0xFF5B84B1),
      icon: Icons.calendar_month_rounded,
      highlights: <({IconData icon, String text})>[
        (
          icon: Icons.layers_outlined,
          text: 'Crea Opcion A, Opcion B y comparalas lado a lado',
        ),
        (
          icon: Icons.hourglass_bottom_rounded,
          text: 'Pulsa Horas muertas para resaltar huecos libres en la grilla',
        ),
        (
          icon: Icons.warning_amber_rounded,
          text: 'Deteccion automatica de empalmes con columnas paralelas',
        ),
      ],
    ),
    _GuideSlideData(
      badge: '2 · Experiencia de escritorio en Web',
      title: 'Rapida, intuitiva y con atajos',
      subtitle:
          'Usa atajos (Ctrl+1/2/3, Ctrl+P, Ctrl+S, Ctrl+Z), pasa el raton para vista previa fantasma y compara borradores lado a lado.',
      assetPath: 'assets/guide/slide_2.png',
      accentColor: Color(0xFF3E8E63),
      icon: Icons.desktop_windows_rounded,
      highlights: <({IconData icon, String text})>[
        (
          icon: Icons.mouse_outlined,
          text: 'Pasa el cursor sobre un grupo para previsualizarlo sin activar',
        ),
        (
          icon: Icons.keyboard_alt_outlined,
          text: 'Atajos de teclado para zoom, busqueda, vistas y descargas',
        ),
        (
          icon: Icons.compare_arrows_rounded,
          text: 'Comparador paralelo con metricas y diferencias por materia',
        ),
      ],
    ),
    _GuideSlideData(
      badge: '3 · Exporta y respalda',
      title: 'Todo en tu navegador y exportable',
      subtitle:
          'Tus cambios se guardan en la memoria del navegador (localStorage); exporta PNG HD o PDF y usa Deshacer si borras algo por accidente.',
      assetPath: 'assets/guide/slide_3.png',
      accentColor: Color(0xFF8F6A9A),
      icon: Icons.picture_as_pdf_rounded,
      highlights: <({IconData icon, String text})>[
        (
          icon: Icons.undo_rounded,
          text: 'Notificacion Deshacer tras borrar materias, grupos o borradores',
        ),
        (
          icon: Icons.delete_sweep_outlined,
          text: 'Boton Limpiar todo en Respaldo y Ajustes para empezar de cero',
        ),
        (
          icon: Icons.download_done_rounded,
          text: 'Vista previa y descarga directa de PDF, PNG y copias JSON',
        ),
      ],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _nextOrFinish() {
    if (_currentPage < _slides.length - 1) {
      _pageController.animateToPage(
        _currentPage + 1,
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onCompleted();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.animateToPage(
        _currentPage - 1,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Focus(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: (_, event) {
        if (event is! KeyDownEvent) return KeyEventResult.ignored;
        if (event.logicalKey == LogicalKeyboardKey.escape) {
          widget.onCompleted();
          return KeyEventResult.handled;
        }
        if (event.logicalKey == LogicalKeyboardKey.arrowRight ||
            event.logicalKey == LogicalKeyboardKey.enter) {
          _nextOrFinish();
          return KeyEventResult.handled;
        }
        if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
          _previousPage();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Material(
        key: const ValueKey('onboarding_guide_overlay'),
        color: palette.bgPrimary,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 820;
              final isCompactHeight = constraints.maxHeight < 620;
              final currentSlide = _slides[_currentPage];

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Barra superior con indicador y boton Saltar
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      isWide ? 36 : 18,
                      isCompactHeight ? 10 : 16,
                      isWide ? 36 : 18,
                      8,
                    ),
                    child: Row(
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: palette.bgCard,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: palette.borderColor),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: palette.accentPrimary,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Icon(
                                    Icons.calendar_today_rounded,
                                    size: 13,
                                    color: contrastForegroundFor(
                                      palette.accentPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'Guia rapida (${_currentPage + 1}/${_slides.length})',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: palette.textMain,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: widget.onCompleted,
                          icon: const Icon(Icons.close_rounded, size: 18),
                          label: const Text('Saltar'),
                        ),
                      ],
                    ),
                  ),
                  // Slider fluido a pantalla completa (PageView con transicion suave)
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _slides.length,
                      onPageChanged: (idx) =>
                          setState(() => _currentPage = idx),
                      itemBuilder: (context, index) {
                        return AnimatedBuilder(
                          animation: _pageController,
                          builder: (context, child) {
                            var pageDelta = 0.0;
                            if (_pageController.hasClients &&
                                _pageController.position.haveDimensions) {
                              final current =
                                  _pageController.page ?? _currentPage.toDouble();
                              pageDelta = (index - current).clamp(-1.0, 1.0);
                            }
                            final opacity =
                                (1.0 - pageDelta.abs() * 0.45).clamp(0.0, 1.0);
                            final scale =
                                1.0 - (pageDelta.abs() * 0.04).clamp(0.0, 0.04);

                            return Opacity(
                              opacity: opacity,
                              child: Transform.translate(
                                offset: Offset(pageDelta * 28, 0),
                                child: Transform.scale(
                                  scale: scale,
                                  child: child,
                                ),
                              ),
                            );
                          },
                          child: _GuideSlideContent(
                            slide: _slides[index],
                            palette: palette,
                            isWide: isWide,
                            isCompactHeight: isCompactHeight,
                          ),
                        );
                      },
                    ),
                  ),
                  // Barra inferior con puntos animados y botones de navegacion
                  Container(
                    padding: EdgeInsets.fromLTRB(
                      isWide ? 36 : 16,
                      12,
                      isWide ? 36 : 16,
                      isCompactHeight ? 12 : 20,
                    ),
                    decoration: BoxDecoration(
                      color: palette.bgSecondary,
                      border: Border(
                        top: BorderSide(color: palette.borderColor),
                      ),
                    ),
                    child: LayoutBuilder(
                      builder: (context, footerConstraints) {
                        final isVeryNarrow = footerConstraints.maxWidth < 360;
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (_currentPage > 0)
                              OutlinedButton.icon(
                                style: isVeryNarrow
                                    ? OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 10,
                                        ),
                                      )
                                    : null,
                                onPressed: _previousPage,
                                icon: const Icon(
                                  Icons.arrow_back_rounded,
                                  size: 18,
                                ),
                                label: const Text('Anterior'),
                              )
                            else if (!isVeryNarrow)
                              const SizedBox(width: 98)
                            else
                              const SizedBox(width: 8),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (var i = 0; i < _slides.length; i++)
                                  GestureDetector(
                                    onTap: () => _pageController.animateToPage(
                                      i,
                                      duration: const Duration(milliseconds: 300),
                                      curve: Curves.easeOutCubic,
                                    ),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 240,
                                      ),
                                      curve: Curves.easeOutCubic,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 3,
                                      ),
                                      height: 8,
                                      width: i == _currentPage
                                          ? (isVeryNarrow ? 20 : 28)
                                          : 8,
                                      decoration: BoxDecoration(
                                        color: i == _currentPage
                                            ? currentSlide.accentColor
                                            : palette.borderLight,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: currentSlide.accentColor,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(
                                  horizontal: isVeryNarrow ? 12 : 18,
                                  vertical: isVeryNarrow ? 10 : 12,
                                ),
                              ),
                              onPressed: _nextOrFinish,
                              icon: Icon(
                                _currentPage == _slides.length - 1
                                    ? Icons.check_rounded
                                    : Icons.arrow_forward_rounded,
                                size: 18,
                              ),
                              label: Text(
                                _currentPage == _slides.length - 1
                                    ? 'Comenzar'
                                    : 'Siguiente',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _GuideSlideData {
  const _GuideSlideData({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.assetPath,
    required this.accentColor,
    required this.icon,
    required this.highlights,
  });

  final String badge;
  final String title;
  final String subtitle;
  final String assetPath;
  final Color accentColor;
  final IconData icon;
  final List<({IconData icon, String text})> highlights;
}

class _GuideSlideContent extends StatelessWidget {
  const _GuideSlideContent({
    required this.slide,
    required this.palette,
    required this.isWide,
    required this.isCompactHeight,
  });

  final _GuideSlideData slide;
  final AppPalette palette;
  final bool isWide;
  final bool isCompactHeight;

  @override
  Widget build(BuildContext context) {
    final textSection = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          decoration: BoxDecoration(
            color: slide.accentColor.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: slide.accentColor.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(slide.icon, size: 15, color: slide.accentColor),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  slide.badge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: slide.accentColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: isCompactHeight ? 10 : 14),
        Text(
          slide.title,
          style: TextStyle(
            fontSize: isWide ? 28 : (isCompactHeight ? 21 : 24),
            height: 1.18,
            fontWeight: FontWeight.w800,
            color: palette.textMain,
          ),
        ),
        SizedBox(height: isCompactHeight ? 8 : 12),
        Text(
          slide.subtitle,
          style: TextStyle(
            fontSize: isWide ? 15.5 : 14,
            height: 1.45,
            color: palette.textMuted,
          ),
        ),
        SizedBox(height: isCompactHeight ? 12 : 18),
        for (final item in slide.highlights)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: palette.bgCard,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: palette.borderColor),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: slide.accentColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(item.icon, size: 18, color: slide.accentColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.text,
                      style: TextStyle(
                        fontSize: isWide ? 14 : 13,
                        fontWeight: FontWeight.w600,
                        color: palette.textMain,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );

    final previewCard = Container(
      decoration: BoxDecoration(
        color: palette.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: slide.accentColor.withValues(alpha: 0.45),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: palette.isDark ? 0.35 : 0.12),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: AspectRatio(
        aspectRatio: isWide ? 16 / 10 : 16 / 9.5,
        child: Image.asset(
          slide.assetPath,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _GuideVectorFallback(
            slide: slide,
            palette: palette,
          ),
        ),
      ),
    );

    if (isWide) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 6, child: previewCard),
                const SizedBox(width: 36),
                Expanded(flex: 5, child: textSection),
              ],
            ),
          ),
        ),
      );
    }

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: 20,
          vertical: isCompactHeight ? 8 : 14,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              previewCard,
              SizedBox(height: isCompactHeight ? 14 : 20),
              textSection,
            ],
          ),
        ),
      ),
    );
  }
}

class _GuideVectorFallback extends StatelessWidget {
  const _GuideVectorFallback({required this.slide, required this.palette});

  final _GuideSlideData slide;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final blockColors = <Color>[
      slide.accentColor,
      const Color(0xFF3E8E63),
      const Color(0xFF585B9E),
      const Color(0xFFD4882A),
    ];

    return Container(
      color: palette.bgSecondary,
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Row(
            children: [
              Icon(slide.icon, size: 18, color: slide.accentColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  slide.badge,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: palette.textMain,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Row(
              children: [
                for (var col = 0; col < 4; col++)
                  Expanded(
                    child: Container(
                      margin: EdgeInsets.only(right: col < 3 ? 8 : 0),
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: palette.bgCard,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: palette.borderColor),
                      ),
                      child: Column(
                        children: [
                          SizedBox(height: (col % 2) * 14.0),
                          Expanded(
                            flex: 2,
                            child: Container(
                              decoration: BoxDecoration(
                                color: blockColors[col % blockColors.length],
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Expanded(
                            flex: math.max(1, 2 - (col % 2)),
                            child: Container(
                              decoration: BoxDecoration(
                                color:
                                    blockColors[(col + 1) % blockColors.length]
                                        .withValues(alpha: 0.78),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
