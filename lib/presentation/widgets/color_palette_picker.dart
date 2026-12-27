import 'package:flutter/material.dart';
import 'package:horario_escolar/core/theme/app_themes.dart';

/// Selector visual de color entre la paleta predefinida de 24 tonos armonicos.
class ColorPalettePicker extends StatelessWidget {
  const ColorPalettePicker({
    super.key,
    required this.selectedHex,
    required this.onSelected,
  });

  final String selectedHex;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final normalizedSelected = selectedHex.trim().toLowerCase();
    final hasKnownColor = kSubjectColorPalette.any(
      (hex) => hex.toLowerCase() == normalizedSelected,
    );
    final options = <String>[
      if (normalizedSelected.isNotEmpty && !hasKnownColor) selectedHex.trim(),
      ...kSubjectColorPalette,
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((hex) {
        final isSelected = hex.toLowerCase() == normalizedSelected;
        final color = parseHexColor(hex);
        return Material(
          type: MaterialType.transparency,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => onSelected(hex),
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? palette.textMain : Colors.transparent,
                  width: 2.5,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: color.withValues(alpha: 0.45),
                          blurRadius: 6,
                        ),
                      ]
                    : null,
              ),
              child: isSelected
                  ? Icon(
                      Icons.check,
                      size: 16,
                      color: contrastForegroundFor(color),
                    )
                  : null,
            ),
          ),
        );
      }).toList(growable: false),
    );
  }
}
