import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bonsaidroid_vibe/l10n/app_localizations.dart';
import 'package:bonsaidroid_vibe/screens/home/home_stats_card.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('es'),
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('renders the plants/works/warnings counts with no overflow', (tester) async {
    await tester.pumpWidget(_wrap(const HomeStatsCard(
      plantsCount: 5,
      worksThisWeekCount: 3,
      wateringWarningsCount: 0,
    )));
    await tester.pumpAndSettle();

    expect(find.text('5'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows a warning icon when there are overdue waterings', (tester) async {
    await tester.pumpWidget(_wrap(const HomeStatsCard(
      plantsCount: 5,
      worksThisWeekCount: 3,
      wateringWarningsCount: 2,
    )));
    await tester.pumpAndSettle();

    expect(find.text('2'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    expect(find.byIcon(Icons.water_drop), findsNothing);
  });
}
