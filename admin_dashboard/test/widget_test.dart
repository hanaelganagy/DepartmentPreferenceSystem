import 'package:flutter_test/flutter_test.dart';
import 'package:admin_dashboard/main.dart';

void main() {
  testWidgets('Admin login screen test', (tester) async {
    await tester.pumpWidget(const DeptPickHubApp());

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });
}
