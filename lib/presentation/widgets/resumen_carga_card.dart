import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horario_escolar/core/theme/app_themes.dart';
import 'package:horario_escolar/domain/services/schedule_calculator.dart';
import 'package:horario_escolar/presentation/providers/navigation_providers.dart';

/// Tarjeta resumen con las metricas academicas calculadas en tiempo real.
class ResumenCargaCard extends ConsumerWidget {
  const ResumenCargaCard({
    super.key,
    required this.metrics,
    this.compact = false,
  });

  final ScheduleMetrics metrics;
  final bool compact;

  void _toggleGapHighlight(WidgetRef ref) {
    final nextValue = !ref.read(highlightGapHoursProvider);
    ref.read(highlightGapHoursProvider.notifier).setHighlighted(nextValue);
    if (nextValue && ref.read(currentSectionProvider) != AppSection.schedule) {
      ref.read(currentSectionProvider.notifier).select(AppSection.schedule);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = AppPalette.of(context);
    final highlightGaps = ref.watch(highlightGapHoursProvider);

    if (compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: palette.bgCard,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: palette.borderColor),
        ),
        child: Wrap(
          spacing: 14,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _CompactBadge(
              label: '${metrics.selectedSubjectsCount} mat.',
              color: palette.textMain,
            ),
            _CompactBadge(
              label: '${metrics.totalHoursPerWeek} hrs',
              color: palette.textMain,
            ),
            _CompactBadge(
              label: '${metrics.totalCredits} cred.',
              color: palette.textMain,
            ),
            Tooltip(
              message: highlightGaps
                  ? 'Ocultar huecos libres en el horario'
                  : 'Pulsa para resaltar horas muertas en el horario',
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => _toggleGapHighlight(ref),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: highlightGaps
                          ? palette.warning.withValues(alpha: 0.18)
                          : palette.warning.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: highlightGaps
                            ? palette.warning
                            : palette.warning.withValues(alpha: 0.38),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.hourglass_bottom_rounded,
                          size: 13,
                          color: palette.warning,
                        ),
                        const SizedBox(width: 4),
                        _CompactBadge(
                          label:
                              '${metrics.gapHours.toStringAsFixed(metrics.gapHours % 1 == 0 ? 0 : 1)}h libres',
                          color: palette.warning,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  metrics.hasCollisions
                      ? Icons.warning_amber_rounded
                      : Icons.check_circle_outline,
                  size: 16,
                  color: metrics.hasCollisions ? palette.danger : palette.success,
                ),
                const SizedBox(width: 4),
                Text(
                  metrics.hasCollisions ? 'Con empalmes' : 'Sin empalmes',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color:
                        metrics.hasCollisions ? palette.danger : palette.success,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Resumen de Carga',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: palette.textMain,
            ),
          ),
          const SizedBox(height: 10),
          _StatRow(
            label: 'Materias:',
            value: '${metrics.selectedSubjectsCount}',
            valueColor: palette.textMain,
          ),
          _StatRow(
            label: 'Horas/semana:',
            value: '${metrics.totalHoursPerWeek} hrs',
            valueColor: palette.textMain,
          ),
          _StatRow(
            label: 'Creditos totales:',
            value: '${metrics.totalCredits}',
            valueColor: palette.textMain,
          ),
          _StatRow(
            label: 'Promedio profes:',
            value: metrics.averageProfessorRating.toStringAsFixed(1),
            valueColor: palette.textMain,
          ),
          Tooltip(
            message: highlightGaps
                ? 'Ocultar huecos en el horario'
                : 'Pulsa para resaltar estos huecos en el horario',
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => _toggleGapHighlight(ref),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  margin: const EdgeInsets.symmetric(vertical: 2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: highlightGaps
                        ? palette.warning.withValues(alpha: 0.16)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: highlightGaps
                          ? palette.warning.withValues(alpha: 0.72)
                          : palette.warning.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.hourglass_bottom_rounded,
                        size: 14,
                        color: palette.warning,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          'Horas muertas:',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: highlightGaps
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: highlightGaps
                                ? palette.textMain
                                : palette.textMuted,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${metrics.gapHours.toStringAsFixed(metrics.gapHours % 1 == 0 ? 0 : 1)} hrs',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: palette.warning,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Divider(height: 16, color: palette.borderColor),
          Row(
            children: [
              Text(
                'Estado:',
                style: TextStyle(fontSize: 12.5, color: palette.textMuted),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        metrics.hasCollisions
                            ? Icons.warning_amber_rounded
                            : Icons.check_circle_outline,
                        size: 16,
                        color: metrics.hasCollisions
                            ? palette.danger
                            : palette.success,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          metrics.hasCollisions
                              ? 'Con empalmes'
                              : 'Sin empalmes',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: metrics.hasCollisions
                                ? palette.danger
                                : palette.success,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.5, color: palette.textMuted),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: valueColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactBadge extends StatelessWidget {
  const _CompactBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
    );
  }
}
