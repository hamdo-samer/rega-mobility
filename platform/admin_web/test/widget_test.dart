import 'package:admin_web/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders admin metric card', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MetricCard(
            label: 'Riders',
            value: '12',
            icon: Icons.people_outline,
          ),
        ),
      ),
    );

    expect(find.text('Riders'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
  });
}
