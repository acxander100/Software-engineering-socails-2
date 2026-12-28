import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:software_2/main.dart';

void main() {
  testWidgets('shows the bloom feed and toggles a like', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('bloom'), findsOneWidget);
    expect(find.text('Your little corner'), findsOneWidget);
    expect(find.text('248'), findsOneWidget);

    final likeButton = find.byTooltip('Like post').first;
    await tester.ensureVisible(likeButton);
    await tester.pumpAndSettle();
    await tester.tap(likeButton);
    await tester.pump();

    expect(find.text('249'), findsOneWidget);
    expect(find.byTooltip('Unlike post').first, findsOneWidget);
  });

  testWidgets('publishes a new moment from the composer', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('What’s blooming in your world?'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).first,
      'A bright little moment',
    );
    await tester.tap(find.text('Post'));
    await tester.pumpAndSettle();

    expect(find.text('A bright little moment'), findsOneWidget);
    expect(find.text('You'), findsOneWidget);
  });

  testWidgets('switches between explore, activity, and profile', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Explore').last);
    await tester.pump();
    expect(find.text('Find your people'), findsOneWidget);

    await tester.tap(find.text('Activity'));
    await tester.pump();
    expect(find.text('Your people'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pump();
    expect(find.text('Your space'), findsOneWidget);
  });
}
