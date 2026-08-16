import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/changelog.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../helpers/test_app.dart';

const _runningVersion = '0.8.96';

const _asset = '''
{
  "schemaVersion": 1,
  "versions": [
    {
      "version": "0.8.96",
      "tag": "v0.8.96",
      "date": "2026-08-16",
      "groups": [
        {
          "type": "breaking",
          "entries": [
            {"id": "af20769", "text": {"en": "Re-import backups"}}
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
    }
  ]
}
''';

Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  String source = _asset,
  String lastSeen = '0.8.95',
  Locale? locale,
}) async {
  final container = ProviderContainer(
    overrides: [changelogSourceProvider.overrideWith((ref) async => source)],
  );
  addTearDown(container.dispose);
  globalState.container = container;
  // appSettingProvider is autoDispose; in the app `configProvider` keeps it
  // alive, so the test has to hold a listener or edits are dropped.
  container.listen(appSettingProvider, (_, _) {}, fireImmediately: true);
  container
      .read(viewSizeProvider.notifier)
      .update((_) => const Size(1200, 800));
  container
      .read(appSettingProvider.notifier)
      .update((state) => state.copyWith(lastSeenChangelogVersion: lastSeen));

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: TestApp(
        locale: locale,
        child: const Scaffold(body: SizedBox.shrink()),
      ),
    ),
  );
  await tester.pump();
  return container;
}

/// The dialog blocks until the user answers, so tests must close it before
/// awaiting the call that opened it.
Future<void> dismiss(WidgetTester tester) async {
  await tester.tap(find.byType(TextButton).last);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    globalState.packageInfo = PackageInfo(
      appName: 'FlClash',
      packageName: 'com.follow.clash',
      version: _runningVersion,
      buildNumber: '1',
    );
  });

  testWidgets('shows the notes of the freshly installed build once', (
    tester,
  ) async {
    final container = await pumpApp(tester);

    final shown = container.read(commonActionProvider.notifier).showWhatsNew();
    await tester.pumpAndSettle();

    expect(find.text("What's new"), findsOneWidget);
    expect(find.textContaining('Override scripts'), findsOneWidget);
    expect(find.textContaining('Re-import backups'), findsOneWidget);
    expect(
      container.read(appSettingProvider).lastSeenChangelogVersion,
      _runningVersion,
    );

    await dismiss(tester);
    await shown;
  });

  testWidgets('uses the active locale for the entries', (tester) async {
    final container = await pumpApp(tester, locale: const Locale('zh', 'CN'));

    final shown = container.read(commonActionProvider.notifier).showWhatsNew();
    await tester.pumpAndSettle();

    expect(find.textContaining('覆写脚本'), findsOneWidget);

    await dismiss(tester);
    await shown;
  });

  testWidgets('stays quiet when the running version has been seen', (
    tester,
  ) async {
    final container = await pumpApp(tester, lastSeen: _runningVersion);

    await container.read(commonActionProvider.notifier).showWhatsNew();
    await tester.pumpAndSettle();

    expect(find.text("What's new"), findsNothing);
  });

  testWidgets('stays quiet when the new version has no user facing notes', (
    tester,
  ) async {
    final container = await pumpApp(
      tester,
      source:
          '{"schemaVersion": 1, "versions": [{"version": "$_runningVersion", "tag": "v$_runningVersion"}]}',
    );

    await container.read(commonActionProvider.notifier).showWhatsNew();
    await tester.pumpAndSettle();

    expect(find.text("What's new"), findsNothing);
    expect(
      container.read(appSettingProvider).lastSeenChangelogVersion,
      _runningVersion,
      reason: 'still marked seen so the check does not repeat every launch',
    );
  });

  testWidgets('startup notices fall through to the notes when no update', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(autoCheckUpdate: false));

    final shown = container
        .read(commonActionProvider.notifier)
        .handleStartupNotices();
    await tester.pumpAndSettle();

    expect(find.text("What's new"), findsOneWidget);

    await dismiss(tester);
    await shown;
  });
}
