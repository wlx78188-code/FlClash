import 'package:fl_clash/providers/changelog.dart';
import 'package:fl_clash/views/changelog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../helpers/test_app.dart';

const _asset = '''
{
  "schemaVersion": 1,
  "versions": [
    {
      "version": "0.8.97",
      "tag": "v0.8.97",
      "date": "2026-09-01",
      "groups": [
        {
          "type": "breaking",
          "entries": [
            {"id": "af20769", "scope": "lib", "text": {"en": "Re-import backups"}}
          ]
        },
        {
          "type": "feat",
          "entries": [
            {
              "id": "1a2b3c4",
              "text": {"en": "Override scripts", "zh-CN": "覆写脚本"}
            }
          ]
        }
      ]
    },
    {
      "version": "0.8.96",
      "tag": "v0.8.96",
      "date": "2026-08-16",
      "groups": []
    }
  ]
}
''';

Future<void> pumpView(
  WidgetTester tester, {
  required String source,
  Locale? locale,
}) async {
  final container = ProviderContainer(
    overrides: [changelogSourceProvider.overrideWith((ref) async => source)],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: TestApp(
        locale: locale,
        child: const Scaffold(body: ChangelogView()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('lists every bundled version, newest first and expanded', (
    tester,
  ) async {
    await pumpView(tester, source: _asset);

    expect(find.text('v0.8.97'), findsOneWidget);
    expect(find.text('v0.8.96'), findsOneWidget);
    expect(find.text('2026-09-01'), findsOneWidget);
    expect(find.text('Override scripts'), findsOneWidget);
    expect(find.text('New features'), findsOneWidget);
    expect(find.text('Breaking changes'), findsOneWidget);
  });

  testWidgets('keeps older versions collapsed until they are tapped', (
    tester,
  ) async {
    await pumpView(tester, source: _asset);

    expect(find.text('Internal improvements only'), findsNothing);

    await tester.tap(find.text('v0.8.96'));
    await tester.pumpAndSettle();

    expect(find.text('Internal improvements only'), findsOneWidget);
  });

  testWidgets('renders entries in the active locale', (tester) async {
    await pumpView(tester, source: _asset, locale: const Locale('zh', 'CN'));

    expect(find.text('覆写脚本'), findsOneWidget);
    expect(find.text('新功能'), findsOneWidget);
  });

  testWidgets('shows the empty state when nothing is bundled', (tester) async {
    await pumpView(tester, source: '{"schemaVersion": 1, "versions": []}');

    expect(find.text('No changelog yet'), findsOneWidget);
  });

  testWidgets('shows the empty state when the asset cannot be read', (
    tester,
  ) async {
    await pumpView(tester, source: 'not json');

    expect(find.text('No changelog yet'), findsOneWidget);
  });
}
