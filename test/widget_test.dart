import 'package:flutter_test/flutter_test.dart';
import 'package:mboa_learn_237/main.dart';

void main() {
  testWidgets('welcome screen shows product name and start action', (tester) async {
    await tester.pumpWidget(const MboaLearnApp());
    expect(find.text('MBOA LEARN 237'), findsOneWidget);
    expect(find.text('Commencer / Get started'), findsOneWidget);
  });
}
