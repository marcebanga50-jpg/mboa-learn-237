import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:mboa_learn_237/main.dart';

void main() {
  testWidgets('welcome screen displays all four access spaces', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MboaLearnApp());
    await tester.pumpAndSettle();

    expect(find.text('MBOA LEARN 237'), findsAtLeastNWidgets(1));
    expect(find.text('Espace élève'), findsOneWidget);
    expect(find.text('Espace enseignant'), findsOneWidget);
    expect(find.text('Espace administrateur'), findsOneWidget);
    expect(find.text('Espace parent'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
