// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package.

import 'package:flutter_test/flutter_test.dart';

import 'package:rwanda_words_game/main.dart';

void main() {
  testWidgets('App loads and shows title', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(RwandaWordsGameApp());

    // Verify that the app title is displayed
    expect(find.text('Rwanda Words Game'), findsOneWidget);
    
    // Verify the Murakaza button text is present
    expect(find.text('Kanda Murakaza'), findsOneWidget);
  });
}
