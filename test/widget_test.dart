
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:student_task_manager/main.dart';

void main() {
  testWidgets('App shows the three sample tasks', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('StudyFlow'), findsOneWidget);
    expect(find.text('Complete Dart assignment'), findsOneWidget);
    expect(find.text('Attend programming class'), findsOneWidget);
    expect(find.text('Read Flutter notes'), findsOneWidget);
  });

  testWidgets('A new task can be added', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byType(TextField), 'Revise for exam');
    await tester.tap(find.text('Add Task'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Revise for exam'),
      300,
      scrollable: find.byType(Scrollable).last,
    );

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
    await tester.pumpAndSettle();

    expect(find.text('My Progress'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Jimia Kideni'), findsNWidgets(2));

    await tester.scrollUntilVisible(
      find.text('Diploma in Computer Science'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Diploma in Computer Science'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('2024/dsc/0041/ss'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('2024/dsc/0041/ss'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Year 2'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Year 2'), findsOneWidget);

    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();

    expect(find.text('Complete Dart assignment'), findsOneWidget);
  });

  testWidgets('A task can be deleted', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Complete Dart assignment'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete task').first);
    await tester.pump();

    expect(find.text('Complete Dart assignment'), findsNothing);
    expect(find.text('Total: 2'), findsOneWidget);
  });

  testWidgets('Task counters update when a task is completed', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Total: 3'), findsOneWidget);
    expect(find.text('Completed: 1'), findsOneWidget);
    expect(find.text('Pending: 2'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();

    expect(find.text('Completed: 2'), findsOneWidget);
    expect(find.text('Pending: 1'), findsOneWidget);
  });

  testWidgets('Empty message appears when all tasks are deleted', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byTooltip('Delete task').first);
      await tester.pump();
    }

    expect(find.text('No tasks available. Add a new task!'), findsOneWidget);
    expect(find.text('Total: 0'), findsOneWidget);
  });
}
