import 'package:flutter_test/flutter_test.dart';
import 'package:second_laboratory_exercise/main.dart';

void main() {
  testWidgets('Application displays the categories screen', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Категории'), findsOneWidget);
  });
}
