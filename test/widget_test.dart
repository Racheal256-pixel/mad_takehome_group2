import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:student_task_manager/main.dart';

void main() {
  testWidgets('App shows the three sample tasks', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Student Task Manager'), findsOneWidget);
    expect(find.text('Complete Dart assignment'), findsOneWidget);
    expect(find.text('Attend programming class'), findsOneWidget);
    expect(find.text('Read Flutter notes'), findsOneWidget);
  });

  testWidgets('A new task can be added', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byType(TextField), 'Revise for exam');
    await tester.tap(find.text('Add Task'));
    await tester.pump();

    expect(find.text('Revise for exam'), findsOneWidget);
  });

  testWidgets('A task can be marked as completed', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    final firstCheckbox = find.byType(Checkbox).first;
    expect(tester.widget<Checkbox>(firstCheckbox).value, isFalse);

    await tester.tap(firstCheckbox);
    await tester.pump();

    expect(tester.widget<Checkbox>(firstCheckbox).value, isTrue);
  });

  testWidgets('Tabs switch between pages', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Progress'));
    await tester.pump();
    expect(find.text('My Progress'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pump();
    expect(find.text('Your Course'), findsOneWidget);

    await tester.tap(find.text('Tasks'));
    await tester.pump();
    expect(find.text('Complete Dart assignment'), findsOneWidget);
  });

  // TODO: Add your own tests for deleting tasks, the task counters
  // and the empty task message.
}
