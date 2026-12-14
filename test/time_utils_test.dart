import 'package:flutter_test/flutter_test.dart';
import 'package:horario_escolar/core/utils/time_utils.dart';

void main() {
  group('TimeUtils', () {
    test('convierte cadenas HH:mm validas a minutos desde medianoche', () {
      expect(TimeUtils.parseTimeToMinutes('00:00'), 0);
      expect(TimeUtils.parseTimeToMinutes('07:30'), 450);
      expect(TimeUtils.parseTimeToMinutes('7:05'), 425);
      expect(TimeUtils.parseTimeToMinutes('23:59'), 1439);
      expect(TimeUtils.parseTimeToMinutes('24:00'), 1440);
    });

    test('rechaza formatos o rangos invalidos', () {
      expect(() => TimeUtils.parseTimeToMinutes(''), throwsFormatException);
      expect(() => TimeUtils.parseTimeToMinutes('10'), throwsFormatException);
      expect(
        () => TimeUtils.parseTimeToMinutes('25:00'),
        throwsFormatException,
      );
      expect(
        () => TimeUtils.parseTimeToMinutes('12:60'),
        throwsFormatException,
      );
      expect(
        () => TimeUtils.parseTimeToMinutes('24:01'),
        throwsFormatException,
      );
      expect(TimeUtils.tryParseTimeToMinutes('ab:cd'), isNull);
    });

    test('formatea minutos enteros a HH:mm', () {
      expect(TimeUtils.formatMinutesToTime(0), '00:00');
      expect(TimeUtils.formatMinutesToTime(450), '07:30');
      expect(TimeUtils.formatMinutesToTime(1440), '24:00');
      expect(
        () => TimeUtils.formatMinutesToTime(-1),
        throwsRangeError,
      );
      expect(
        () => TimeUtils.formatMinutesToTime(1441),
        throwsRangeError,
      );
    });

    test('detecta traslapes sin marcar clases consecutivas exactas', () {
      // 10:00-12:00 vs 11:00-13:00 -> empalme
      expect(TimeUtils.slotsOverlap(600, 720, 660, 780), isTrue);
      // 10:00-12:00 vs 12:00-14:00 -> consecutivas, no se empalman
      expect(TimeUtils.slotsOverlap(600, 720, 720, 840), isFalse);
      // 08:00-09:00 vs 10:00-11:00 -> separadas
      expect(TimeUtils.slotsOverlap(480, 540, 600, 660), isFalse);
    });
  });
}
