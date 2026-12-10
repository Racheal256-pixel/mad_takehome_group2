import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_task_manager/main.dart';

void main() {
  // ─────────────────────────────────────────────────────────────
  // App launch
  // ─────────────────────────────────────────────────────────────
  testWidgets('App launches and shows the three sample tasks',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Complete Dart assignment'), findsOneWidget);
    expect(find.text('Attend programming class'), findsOneWidget);
    expect(find.text('Read Flutter notes'), findsOneWidget);
  });

  testWidgets('App bar shows Skooly brand name',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Skooly'), findsWidgets);
  });

  // ─────────────────────────────────────────────────────────────
  // Adding tasks
  // ─────────────────────────────────────────────────────────────
  testWidgets('A new task can be added via the text field',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.enterText(find.byType(TextField).first, 'Revise for exam');
    await tester.tap(find.text('Add'));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Revise for exam'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Revise for exam'), findsOneWidget);
  });

  testWidgets('Adding an empty task does nothing',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    final countBefore = tester.widgetList(find.byType(Checkbox)).length;
    await tester.tap(find.text('Add'));
    await tester.pump();
    final countAfter = tester.widgetList(find.byType(Checkbox)).length;
    expect(countAfter, equals(countBefore));
  });

  // ─────────────────────────────────────────────────────────────
  // Completing tasks
  // ─────────────────────────────────────────────────────────────
  testWidgets('A task can be marked as completed',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    // Find the first uncompleted checkbox (index 0 — Dart assignment)
    final checkboxes = find.byType(Checkbox);
    final firstCheckbox = checkboxes.first;
    expect(tester.widget<Checkbox>(firstCheckbox).value, isFalse);
    await tester.tap(firstCheckbox);
    await tester.pump();
    expect(tester.widget<Checkbox>(firstCheckbox).value, isTrue);
  });

  testWidgets('A completed task can be unchecked',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    // Scroll down until the 3rd task ('Read Flutter notes') is comfortably visible.
    await tester.scrollUntilVisible(
      find.text('Read Flutter notes'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    final completedCheckbox = find.byType(Checkbox).last;
    expect(tester.widget<Checkbox>(completedCheckbox).value, isTrue);
    await tester.tap(completedCheckbox);
    await tester.pump();
    expect(tester.widget<Checkbox>(completedCheckbox).value, isFalse);
  });

  // ─────────────────────────────────────────────────────────────
  // Task counters
  // ─────────────────────────────────────────────────────────────
  testWidgets('Total task counter shows correct initial count',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    // 3 sample tasks → counter card shows '3'
    expect(find.text('3'), findsWidgets);
  });

  testWidgets('Completed counter updates after checking a task',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    // Initially 1 completed task ('Read Flutter notes')
    expect(find.text('1'), findsWidgets);
    // Complete the first task too
    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();
    expect(find.text('2'), findsWidgets);
  });

  // ─────────────────────────────────────────────────────────────
  // Deleting tasks
  // ─────────────────────────────────────────────────────────────
  testWidgets('A task can be deleted', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Complete Dart assignment'), findsOneWidget);
    await tester.tap(find.byTooltip('Delete task').first);
    await tester.pump();
    expect(find.text('Complete Dart assignment'), findsNothing);
  });

  // ─────────────────────────────────────────────────────────────
  // Empty state message
  // ─────────────────────────────────────────────────────────────
  testWidgets('Empty state message shown when all tasks are deleted',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    // Delete all 3 sample tasks
    for (int i = 0; i < 3; i++) {
      await tester.tap(find.byTooltip('Delete task').first);
      await tester.pump();
    }
    expect(
      find.text('No tasks available. Add a new task!'),
      findsOneWidget,
    );
  });

  // ─────────────────────────────────────────────────────────────
  // Tab navigation
  // ─────────────────────────────────────────────────────────────
  testWidgets('Tapping Progress tab shows the progress dashboard',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Progress'));
    await tester.pump();
    expect(find.text('My Progress'), findsOneWidget);
  });

  testWidgets('Tapping Profile tab shows student profile',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Profile'));
    await tester.pump();
    expect(find.text('Student Details'), findsOneWidget);
    expect(find.text('Jimia'), findsWidgets);
  });

  testWidgets('Tapping Tasks tab returns to task list',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Progress'));
    await tester.pump();
    await tester.tap(find.text('Tasks'));
    await tester.pump();
    expect(find.text('Complete Dart assignment'), findsOneWidget);
  });

  // ─────────────────────────────────────────────────────────────
  // Profile page
  // ─────────────────────────────────────────────────────────────
  testWidgets('Profile page shows all four student detail fields',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Profile'));
    await tester.pump();
    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Student ID'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Course'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Course'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Year of Study'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Year of Study'), findsOneWidget);
  });

  testWidgets('Profile page shows Jimia registration number',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Profile'));
    await tester.pump();
    expect(find.text('2024/DSC/0014/SS'), findsWidgets);
  });
}
