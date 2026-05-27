import 'package:flutter_test/flutter_test.dart';
import 'package:supertask/main.dart';

void main() {
  testWidgets('Task list smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SuperTaskApp());

    // Verify that our app starts with the correct title.
    expect(find.text('Minhas Tarefas'), findsOneWidget);
  });
}
