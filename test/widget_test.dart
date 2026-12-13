import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:horario_escolar/main.dart';

void main() {
  testWidgets('Renderiza la pantalla base de Horario Escolar v2.0', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: HorarioEscolarApp()));

    expect(find.text('Organizador de Horario Escolar v2.0'), findsOneWidget);
  });
}
