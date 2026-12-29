import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:horario_escolar/core/theme/app_themes.dart';

/// Colores oficiales de los bloques animados en la secuencia de inicio.
const List<Color> kIntroBlockColors = <Color>[
  Color(0xFF0EA5E9),
  Color(0xFF10B981),
  Color(0xFF8B5CF6),
  Color(0xFFF59E0B),
  Color(0xFFEF4444),
  Color(0xFFEC4899),
];

/// Azul institucional del logotipo calendario y del sufijo `.app`.
const Color kIntroBrandBlue = Color(0xFF3B82F6);

/// Overlay animado de apertura mostrado una unica vez al iniciar la aplicacion.
///
/// Utiliza un unico [AnimationController] nativo (<= 3.0 s) sin dependencias
/// externas, videos, GIFs, particulas ni desenfoques, y se libera en cuanto
/// finaliza o es omitido por el usuario con clic/toque o tecla.
class StartupIntroOverlay extends StatefulWidget {
  const StartupIntroOverlay({
    super.key,
    required this.onFinished,
    this.duration = const Duration(milliseconds: 3000),
  });

  final VoidCallback onFinished;
  final Duration duration;

  @override
  State<StartupIntroOverlay> createState() => _StartupIntroOverlayState();
}

class _StartupIntroOverlayState extends State<StartupIntroOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final FocusNode _focusNode = FocusNode(debugLabel: 'StartupIntroFocus');
  bool _dismissed = false;

  // Fases normalizadas dentro de la linea de tiempo unica (3.0 s por defecto,
  // conservando las proporciones 1.6 / 2.3 / 3.0 / 3.5 s).
  static const double _phase1End = 1.6 / 3.5; // ~0.457: caida L-V
  static const double _phase2End = 2.3 / 3.5; // ~0.657: convergencia a logo
  static const double _phase3End = 3.0 / 3.5; // ~0.857: texto HorarioEscolar.app

  static const List<String> _weekDays = <String>[
    'Lun',
    'Mar',
    'Mie',
    'Jue',
    'Vie',
  ];

  // Seis bloques escalonados de lunes a viernes con los 6 colores solicitados.
  static const List<_IntroScheduleBlock> _blocks = <_IntroScheduleBlock>[
    _IntroScheduleBlock(
      dayIndex: 0,
      topFraction: 0.08,
      heightFraction: 0.34,
      color: Color(0xFF0EA5E9),
      dropStart: 0.00,
      dropEnd: 0.24,
    ),
    _IntroScheduleBlock(
      dayIndex: 1,
      topFraction: 0.24,
      heightFraction: 0.36,
      color: Color(0xFF10B981),
      dropStart: 0.04,
      dropEnd: 0.28,
    ),
    _IntroScheduleBlock(
      dayIndex: 2,
      topFraction: 0.06,
      heightFraction: 0.32,
      color: Color(0xFF8B5CF6),
      dropStart: 0.08,
      dropEnd: 0.32,
    ),
    _IntroScheduleBlock(
      dayIndex: 3,
      topFraction: 0.40,
      heightFraction: 0.36,
      color: Color(0xFFF59E0B),
      dropStart: 0.12,
      dropEnd: 0.36,
    ),
    _IntroScheduleBlock(
      dayIndex: 4,
      topFraction: 0.14,
      heightFraction: 0.36,
      color: Color(0xFFEF4444),
      dropStart: 0.16,
      dropEnd: 0.40,
    ),
    _IntroScheduleBlock(
      dayIndex: 2,
      topFraction: 0.52,
      heightFraction: 0.34,
      color: Color(0xFFEC4899),
      dropStart: 0.21,
      dropEnd: 0.45,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..addStatusListener(_handleStatusChanged)
      ..forward();
  }

  void _handleStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _completeAndDismiss();
    }
  }

  void _completeAndDismiss() {
    if (_dismissed || !mounted) return;
    _dismissed = true;
    _controller.stop();
    widget.onFinished();
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_handleStatusChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  double _intervalProgress(double t, double begin, double end, Curve curve) {
    if (t <= begin) return 0.0;
    if (t >= end) return 1.0;
    final normalized = (t - begin) / (end - begin);
    return curve.transform(normalized);
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Semantics(
      container: true,
      label:
          'Animacion de inicio de HorarioEscolar.app. Toca o presiona una tecla para omitir.',
      child: Focus(
        focusNode: _focusNode,
        autofocus: true,
        onKeyEvent: (_, event) {
          if (event is KeyDownEvent) {
            _completeAndDismiss();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: GestureDetector(
          key: const ValueKey('startup_intro_overlay'),
          behavior: HitTestBehavior.opaque,
          onTap: _completeAndDismiss,
          child: RepaintBoundary(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final maxW = constraints.maxWidth;
                final maxH = constraints.maxHeight;
                final isCompact = maxW < 600 || maxH < 440;
                final boardWidth =
                    (maxW * (isCompact ? 0.84 : 0.44)).clamp(220.0, 360.0);
                final boardHeight =
                    (maxH * (isCompact ? 0.44 : 0.40)).clamp(148.0, 232.0);
                final logoSize = isCompact ? 68.0 : 82.0;

                return AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final t = _controller.value;

                    final convergeT = _intervalProgress(
                      t,
                      _phase1End,
                      _phase2End,
                      Curves.easeInOutCubic,
                    );
                    final logoAppearT = _intervalProgress(
                      t,
                      _phase1End + 0.06,
                      _phase2End,
                      Curves.easeOutBack,
                    );
                    final textT = _intervalProgress(
                      t,
                      _phase2End,
                      _phase3End,
                      Curves.easeOutCubic,
                    );
                    final exitT = _intervalProgress(
                      t,
                      _phase3End,
                      1.0,
                      Curves.easeInCubic,
                    );

                    final overlayOpacity = (1.0 - exitT).clamp(0.0, 1.0);
                    final heroScale = 1.0 + (0.16 * exitT);
                    final boardOpacity =
                        (1.0 - _intervalProgress(t, _phase1End + 0.02, _phase1End + 0.14, Curves.easeOut))
                            .clamp(0.0, 1.0);
                    final skipHintOpacity =
                        (1.0 - _intervalProgress(t, _phase2End, _phase3End, Curves.easeOut)) *
                            0.68;

                    return Opacity(
                      opacity: overlayOpacity,
                      child: Material(
                        color: palette.bgPrimary,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Center(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: maxW * 0.94,
                                  maxHeight: maxH * (maxH < 320 ? 0.94 : 0.84),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Transform.scale(
                                    scale: heroScale,
                                    child: SizedBox(
                                      width: math.max(boardWidth, maxW * 0.88),
                                      height: math.max(
                                        boardHeight + 120,
                                        logoSize + 140,
                                      ),
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          // Fase 1 y transicion de Fase 2: tablero L-V + bloques
                                          if (convergeT < 1.0)
                                            Center(
                                              child: _buildScheduleStage(
                                                palette: palette,
                                                boardWidth: boardWidth,
                                                boardHeight: boardHeight,
                                                logoSize: logoSize,
                                                t: t,
                                                convergeT: convergeT,
                                                boardOpacity: boardOpacity,
                                              ),
                                            ),
                                          // Fase 2 a 4: logo calendario azul centrado + texto debajo
                                          if (logoAppearT > 0.0)
                                            _buildBrandReveal(
                                              palette: palette,
                                              isCompact: isCompact,
                                              logoSize: logoSize,
                                              containerHeight: math.max(
                                                boardHeight + 120,
                                                logoSize + 140,
                                              ),
                                              logoAppearT: logoAppearT,
                                              textT: textT,
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (maxH >= 320 && skipHintOpacity > 0.02)
                              Positioned(
                                left: 16,
                                right: 16,
                                bottom: isCompact ? 18 : 28,
                                child: Opacity(
                                  opacity: skipHintOpacity,
                                  child: Text(
                                    'Clic o presiona una tecla para omitir',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: palette.textDim,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScheduleStage({
    required AppPalette palette,
    required double boardWidth,
    required double boardHeight,
    required double logoSize,
    required double t,
    required double convergeT,
    required double boardOpacity,
  }) {
    const headerHeight = 28.0;
    final gridHeight = boardHeight - headerHeight;
    final colWidth = boardWidth / _weekDays.length;
    final centerX = boardWidth / 2;
    final centerY = boardHeight / 2;

    return SizedBox(
      width: boardWidth,
      height: boardHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Marco limpio del horario semanal L-V
          if (boardOpacity > 0.01)
            Opacity(
              opacity: boardOpacity,
              child: Container(
                width: boardWidth,
                height: boardHeight,
                decoration: BoxDecoration(
                  color: palette.bgCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: palette.borderColor, width: 1.2),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    Container(
                      height: headerHeight,
                      decoration: BoxDecoration(
                        color: palette.timetableHeaderBg,
                        border: Border(
                          bottom: BorderSide(
                            color: palette.timetableHeaderBorder,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          for (var i = 0; i < _weekDays.length; i++)
                            Expanded(
                              child: Container(
                                decoration: i > 0
                                    ? BoxDecoration(
                                        border: Border(
                                          left: BorderSide(
                                            color: palette.timetableHeaderBorder
                                                .withValues(alpha: 0.7),
                                          ),
                                        ),
                                      )
                                    : null,
                                child: Center(
                                  child: Text(
                                    _weekDays[i],
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: palette.timetableHeaderText,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: CustomPaint(
                        size: Size(boardWidth, gridHeight),
                        painter: _MiniScheduleGridPainter(
                          lineColor: palette.borderColor.withValues(alpha: 0.6),
                          columns: _weekDays.length,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          // Bloques escalonados con rebote y convergencia al centro
          for (final block in _blocks)
            _buildAnimatedBlock(
              block: block,
              colWidth: colWidth,
              headerHeight: headerHeight,
              gridHeight: gridHeight,
              centerX: centerX,
              centerY: centerY,
              logoSize: logoSize,
              t: t,
              convergeT: convergeT,
            ),
        ],
      ),
    );
  }

  Widget _buildAnimatedBlock({
    required _IntroScheduleBlock block,
    required double colWidth,
    required double headerHeight,
    required double gridHeight,
    required double centerX,
    required double centerY,
    required double logoSize,
    required double t,
    required double convergeT,
  }) {
    final dropT = _intervalProgress(
      t,
      block.dropStart,
      block.dropEnd,
      Curves.easeOutBack,
    );
    if (dropT <= 0.0) {
      return const SizedBox.shrink();
    }

    final dropOpacity = _intervalProgress(
      t,
      block.dropStart,
      math.min(block.dropStart + 0.08, block.dropEnd),
      Curves.easeOut,
    );

    const hPad = 4.5;
    final targetLeft = block.dayIndex * colWidth + hPad;
    final targetWidth = colWidth - (hPad * 2);
    final targetTop = headerHeight + (block.topFraction * gridHeight);
    final targetHeight = block.heightFraction * gridHeight;

    // Rebote suave vertical al caer en su dia
    final dropOffsetY = lerpDouble(-gridHeight * 0.62, 0.0, dropT)!;
    final settledLeft = targetLeft;
    final settledTop = targetTop + dropOffsetY;

    // Convergencia al centro transformandose hacia el cuadrado azul del logo
    final destLeft = centerX - (logoSize * 0.5);
    final destTop = centerY - (logoSize * 0.5);
    final currentLeft = lerpDouble(settledLeft, destLeft, convergeT)!;
    final currentTop = lerpDouble(settledTop, destTop, convergeT)!;
    final currentWidth = lerpDouble(targetWidth, logoSize, convergeT)!;
    final currentHeight = lerpDouble(targetHeight, logoSize, convergeT)!;
    final currentRadius = lerpDouble(7.0, 20.0, convergeT)!;

    // Al converger al centro, los colores se funden hacia #3B82F6
    final morphColorT = ((convergeT - 0.25) / 0.75).clamp(0.0, 1.0);
    final currentColor = Color.lerp(block.color, kIntroBrandBlue, morphColorT)!;

    // Atenuar suavemente al aparecer el icono definitivo en la fase final de morph
    final convergeFade = (1.0 - ((convergeT - 0.78) / 0.22).clamp(0.0, 1.0));
    final finalOpacity = (dropOpacity * convergeFade).clamp(0.0, 1.0);

    return Positioned(
      left: currentLeft,
      top: currentTop,
      width: currentWidth,
      height: currentHeight,
      child: Opacity(
        opacity: finalOpacity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: currentColor,
            borderRadius: BorderRadius.circular(currentRadius),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.28 * (1.0 - convergeT)),
              width: 1,
            ),
          ),
          child: convergeT < 0.55
              ? Padding(
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(
                            alpha: 0.85 * (1.0 - convergeT * 1.6).clamp(0.0, 1.0),
                          ),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 4),
                      FractionallySizedBox(
                        widthFactor: 0.62,
                        child: Container(
                          height: 3,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(
                              alpha:
                                  0.65 * (1.0 - convergeT * 1.6).clamp(0.0, 1.0),
                            ),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }

  Widget _buildBrandReveal({
    required AppPalette palette,
    required bool isCompact,
    required double logoSize,
    required double containerHeight,
    required double logoAppearT,
    required double textT,
  }) {
    final badgeScale = lerpDouble(0.78, 1.0, logoAppearT)!;
    final badgeOpacity = logoAppearT.clamp(0.0, 1.0);
    final textSlideY = lerpDouble(14.0, 0.0, textT)!;
    final textOpacity = textT.clamp(0.0, 1.0);
    final gap = isCompact ? 14.0 : 18.0;
    final textTop = (containerHeight + logoSize) / 2 + gap;

    return Stack(
      fit: StackFit.expand,
      alignment: Alignment.center,
      children: [
        Center(
          child: Opacity(
            opacity: badgeOpacity,
            child: Transform.scale(
              scale: badgeScale,
              child: _CalendarBrandLogo(size: logoSize),
            ),
          ),
        ),
        Positioned(
          top: textTop,
          left: 16,
          right: 16,
          child: Opacity(
            opacity: textOpacity,
            child: Transform.translate(
              offset: Offset(0, textSlideY),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontSize: isCompact ? 26 : 32,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      color: palette.textMain,
                    ),
                    children: const [
                      TextSpan(text: 'HorarioEscolar'),
                      TextSpan(
                        text: '.app',
                        style: TextStyle(color: kIntroBrandBlue),
                      ),
                    ],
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

class _CalendarBrandLogo extends StatelessWidget {
  const _CalendarBrandLogo({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: kIntroBrandBlue,
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      child: CustomPaint(
        size: Size.square(size),
        painter: const _CalendarGlyphPainter(),
      ),
    );
  }
}

class _CalendarGlyphPainter extends CustomPainter {
  const _CalendarGlyphPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final whiteStroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.068
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final whiteFill = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Marco exterior del calendario dentro del recuadro azul
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.22, h * 0.26, w * 0.56, h * 0.52),
      Radius.circular(w * 0.08),
    );
    canvas.drawRRect(rect, whiteStroke);

    // Argollas superiores
    canvas.drawLine(
      Offset(w * 0.36, h * 0.19),
      Offset(w * 0.36, h * 0.30),
      whiteStroke,
    );
    canvas.drawLine(
      Offset(w * 0.64, h * 0.19),
      Offset(w * 0.64, h * 0.30),
      whiteStroke,
    );

    // Barra divisoria superior
    canvas.drawLine(
      Offset(w * 0.22, h * 0.41),
      Offset(w * 0.78, h * 0.41),
      whiteStroke,
    );

    // Mini bloques de horario dentro del calendario
    final cellW = w * 0.11;
    final cellH = h * 0.085;
    final cellRadius = Radius.circular(w * 0.02);
    final coords = <(double x, double y)>[
      (0.30, 0.50),
      (0.445, 0.50),
      (0.59, 0.50),
      (0.30, 0.625),
      (0.445, 0.625),
    ];
    for (final (rx, ry) in coords) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * rx, h * ry, cellW, cellH),
          cellRadius,
        ),
        whiteFill,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CalendarGlyphPainter oldDelegate) => false;
}

class _MiniScheduleGridPainter extends CustomPainter {
  const _MiniScheduleGridPainter({
    required this.lineColor,
    required this.columns,
  });

  final Color lineColor;
  final int columns;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.0;

    final colW = size.width / columns;
    for (var c = 1; c < columns; c++) {
      final x = c * colW;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    const rows = 4;
    final rowH = size.height / rows;
    for (var r = 1; r < rows; r++) {
      final y = r * rowH;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _MiniScheduleGridPainter oldDelegate) {
    return oldDelegate.lineColor != lineColor || oldDelegate.columns != columns;
  }
}

class _IntroScheduleBlock {
  const _IntroScheduleBlock({
    required this.dayIndex,
    required this.topFraction,
    required this.heightFraction,
    required this.color,
    required this.dropStart,
    required this.dropEnd,
  });

  final int dayIndex;
  final double topFraction;
  final double heightFraction;
  final Color color;
  final double dropStart;
  final double dropEnd;
}
