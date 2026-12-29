/// Utilidades de conversion y comparacion de horas representadas en minutos
/// transcurridos desde la medianoche (0 a 1440).
class TimeUtils {
  TimeUtils._();

  static const int minMinutesInDay = 0;
  static const int maxMinutesInDay = 1440;

  /// Convierte una cadena `"HH:mm"` (o `"H:mm"`) a minutos desde medianoche.
  ///
  /// Lanza [FormatException] si el formato o el rango horario es invalido.
  static int parseTimeToMinutes(String hhMm) {
    final trimmed = hhMm.trim();
    final parts = trimmed.split(':');
    if (parts.length != 2) {
      throw FormatException('Formato de hora invalido: "$hhMm". Usa HH:mm.');
    }

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) {
      throw FormatException('Hora no numerica: "$hhMm".');
    }

    if (hour < 0 || hour > 24 || minute < 0 || minute > 59) {
      throw FormatException('Hora fuera de rango: "$hhMm".');
    }
    if (hour == 24 && minute != 0) {
      throw FormatException('Hora fuera de rango: "$hhMm".');
    }

    return hour * 60 + minute;
  }

  /// Intenta convertir `"HH:mm"` a minutos o devuelve `null` si es invalida.
  static int? tryParseTimeToMinutes(String hhMm) {
    try {
      return parseTimeToMinutes(hhMm);
    } on FormatException {
      return null;
    }
  }

  /// Formatea minutos desde medianoche (`0..1440`) al formato `"HH:mm"`.
  static String formatMinutesToTime(int minutes) {
    if (minutes < minMinutesInDay || minutes > maxMinutesInDay) {
      throw RangeError.range(
        minutes,
        minMinutesInDay,
        maxMinutesInDay,
        'minutes',
      );
    }
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    return '${hours.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}';
  }

  /// Determina si dos intervalos `[startA, endA)` y `[startB, endB)` se traslapan.
  ///
  /// Dos clases consecutivas (ej. 10:00-12:00 y 12:00-14:00) no se consideran
  /// empalmadas.
  static bool slotsOverlap(int startA, int endA, int startB, int endB) {
    return startA < endB && startB < endA;
  }
}
