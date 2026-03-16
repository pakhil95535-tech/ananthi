// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:avanthi/main.dart';

void main() {
  testWidgets('Splash then Login renders primary actions', (WidgetTester tester) async {
    await tester.pumpWidget(const AppRoot());
    await tester.pump(const Duration(seconds: 31));

    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Start Recording'), findsOneWidget);
    expect(find.text('View Public Timeline'), findsOneWidget);

    expect(find.text("Don't have an account? Signup"), findsOneWidget);
  });
}
