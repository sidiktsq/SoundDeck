import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/main.dart';

void main() {
  testWidgets('SoundDeckApp renders splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: SoundDeckApp()));
    await tester.pump();

    expect(find.text('SoundDeck'), findsWidgets);
    expect(find.text('Your Audio Workspace'), findsOneWidget);

    // Fast-forward past the splash timer
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
  });
}
