import 'package:flutter/material.dart';
import 'package:horario_escolar/core/theme/app_themes.dart';

/// Tarjeta reutilizable para renderizar bloques de clase segun el estilo de
/// cuadricula seleccionado (`default`, `glass`, `rounded`, `dots`).
class ScheduleSlotBlockCard extends StatelessWidget {
  const ScheduleSlotBlockCard({
    super.key,
    required this.title,
    required this.timeAndGroup,
    required this.classroom,
    required this.baseColor,
    required this.gridStyle,
    required this.visibleHeight,
    this.hasCollision = false,
    this.onTap,
    this.animateStyle = false,
  });

  final String title;
  final String timeAndGroup;
  final String classroom;
  final Color baseColor;
  final String gridStyle;
  final double visibleHeight;
  final bool hasCollision;
  final VoidCallback? onTap;
  final bool animateStyle;

  static BorderRadius borderRadiusFor(String gridStyle) {
    switch (gridStyle) {
      case 'glass':
        return BorderRadius.circular(12);
      case 'rounded':
        return BorderRadius.circular(16);
      case 'dots':
        return BorderRadius.circular(10);
      case 'default':
      default:
        return BorderRadius.circular(6);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final radius = borderRadiusFor(gridStyle);
    final isGlass = gridStyle == 'glass';
    final isRounded = gridStyle == 'rounded';
    final isDots = gridStyle == 'dots';
    final isDefault = !isGlass && !isRounded && !isDots;

    final Color textColor;
    final Color secondaryTextColor;
    final BoxDecoration decoration;

    if (isDots) {
      final surface = Color.alphaBlend(
        baseColor.withValues(alpha: palette.isDark ? 0.22 : 0.13),
        palette.bgCard,
      );
      textColor = palette.textMain;
      secondaryTextColor = palette.textMuted;
      decoration = BoxDecoration(
        color: surface,
        borderRadius: radius,
        border: Border.all(
          color: hasCollision ? palette.dangerBorder : baseColor,
          width: hasCollision ? 2.4 : 2.0,
        ),
      );
    } else if (isGlass) {
      final topAlpha = palette.isDark ? 0.56 : 0.66;
      final bottomAlpha = palette.isDark ? 0.26 : 0.34;
      final effectiveFill = Color.alphaBlend(
        baseColor.withValues(alpha: (topAlpha + bottomAlpha) / 2),
        palette.bgCard,
      );
      textColor = contrastForegroundFor(effectiveFill);
      secondaryTextColor = textColor.withValues(alpha: 0.90);
      decoration = BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(
              baseColor.withValues(alpha: topAlpha),
              Colors.white.withValues(alpha: topAlpha),
              0.20,
            )!,
            baseColor.withValues(alpha: bottomAlpha),
          ],
        ),
        borderRadius: radius,
        border: Border.all(
          color: hasCollision
              ? palette.dangerBorder
              : Colors.white.withValues(alpha: palette.isDark ? 0.60 : 0.80),
          width: hasCollision ? 2.4 : 1.6,
        ),
        boxShadow: [
          BoxShadow(
            color: baseColor.withValues(alpha: palette.isDark ? 0.32 : 0.24),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      );
    } else if (isRounded) {
      final topColor = Color.lerp(baseColor, Colors.white, 0.16)!;
      final bottomColor = Color.lerp(baseColor, Colors.black, 0.14)!;
      textColor = contrastForegroundFor(baseColor);
      secondaryTextColor = textColor.withValues(alpha: 0.90);
      decoration = BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [topColor, baseColor, bottomColor],
          stops: const [0.0, 0.45, 1.0],
        ),
        borderRadius: radius,
        border: Border.all(
          color: hasCollision
              ? palette.dangerBorder
              : Colors.white.withValues(alpha: 0.32),
          width: hasCollision ? 2.4 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: baseColor.withValues(alpha: 0.42),
            blurRadius: 10,
            spreadRadius: 0.4,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 4,
            offset: const Offset(0, 1.5),
          ),
        ],
      );
    } else {
      // default (Estandar): colores solidos, bordes definidos y franja lateral limpia
      textColor = contrastForegroundFor(baseColor);
      secondaryTextColor = textColor.withValues(alpha: 0.90);
      final crispBorder = Color.lerp(
        baseColor,
        palette.isDark ? Colors.white : Colors.black,
        0.26,
      )!;
      decoration = BoxDecoration(
        color: baseColor,
        borderRadius: radius,
        border: Border.all(
          color: hasCollision ? palette.dangerBorder : crispBorder,
          width: hasCollision ? 2.4 : 1.4,
        ),
      );
    }

    final innerContent = Stack(
      fit: StackFit.passthrough,
      children: [
        if (hasCollision)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _CollisionStripePainter(
                  stripeColor: isDots
                      ? palette.danger.withValues(alpha: 0.14)
                      : Colors.white.withValues(alpha: 0.16),
                ),
              ),
            ),
          ),
        if (isDefault)
          Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            width: 4.5,
            child: ColoredBox(
              color: Color.lerp(baseColor, Colors.white, 0.42)!,
            ),
          ),
        if (isGlass)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 16,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.24),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            isDefault ? 10 : (isRounded ? 9 : 7),
            isRounded ? 4.5 : 3.5,
            isRounded ? 9 : 7,
            isRounded ? 4.5 : 3.5,
          ),
          child: ClipRect(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (isDots) ...[
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: baseColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                      ],
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                      ),
                      if (hasCollision)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4.5,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: isDots
                                ? palette.danger.withValues(alpha: 0.16)
                                : Colors.black.withValues(alpha: 0.28),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isDots
                                  ? palette.danger.withValues(alpha: 0.55)
                                  : Colors.white.withValues(alpha: 0.45),
                              width: 0.8,
                            ),
                          ),
                          child: Icon(
                            Icons.warning_amber_rounded,
                            size: 12,
                            color: isDots ? palette.danger : Colors.white,
                          ),
                        ),
                    ],
                  ),
                  if (visibleHeight >= 32)
                    Text(
                      timeAndGroup,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: secondaryTextColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  if (visibleHeight >= 52 && classroom.isNotEmpty)
                    Text(
                      classroom,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        color: secondaryTextColor.withValues(alpha: 0.92),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );

    final decorated = animateStyle
        ? AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            clipBehavior: Clip.antiAlias,
            decoration: decoration,
            child: innerContent,
          )
        : Container(
            clipBehavior: Clip.antiAlias,
            decoration: decoration,
            child: innerContent,
          );

    if (onTap == null) {
      return decorated;
    }

    return Material(
      type: MaterialType.transparency,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: decorated,
      ),
    );
  }
}

/// Dibuja una matriz de puntos minimalista para el estilo `dots`.
class DotGridPainter extends CustomPainter {
  const DotGridPainter({
    required this.dotColor,
    this.spacing = 16.0,
    this.dotRadius = 1.25,
  });

  final Color dotColor;
  final double spacing;
  final double dotRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = dotColor;
    final start = spacing / 2;
    for (var x = start; x < size.width; x += spacing) {
      for (var y = start; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), dotRadius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant DotGridPainter oldDelegate) {
    return oldDelegate.dotColor != dotColor ||
        oldDelegate.spacing != spacing ||
        oldDelegate.dotRadius != dotRadius;
  }
}

class _CollisionStripePainter extends CustomPainter {
  const _CollisionStripePainter({required this.stripeColor});

  final Color stripeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = stripeColor
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    const spacing = 10.0;
    final total = size.width + size.height;
    for (var offset = -size.height; offset < total; offset += spacing) {
      canvas.drawLine(
        Offset(offset, 0),
        Offset(offset + size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CollisionStripePainter oldDelegate) {
    return oldDelegate.stripeColor != stripeColor;
  }
}
