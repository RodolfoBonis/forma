import 'package:flutter_test/flutter_test.dart';
import 'package:forma_ui/forma_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Every Forma component now reads `context.forma`, so it requires a Forma
/// brand theme. [FormaAvatar] used to read no theme at all; this pins that it,
/// too, now throws an actionable error under a plain `MaterialApp`, and that
/// the message points the developer at wrapping the app in a brand theme.
void main() {
  testWidgets('FormaAvatar throws an actionable error without a Forma theme', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: FormaAvatar(initial: 'A', color: Color(0xFF123456)),
          ),
        ),
      ),
    );

    final error = tester.takeException();
    expect(error, isA<FlutterError>());
    final message = error.toString();
    expect(message, contains('No FormaThemeData found'));
    expect(message, contains('Forma brand theme'));
  });
}
