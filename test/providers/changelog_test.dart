import 'package:fl_clash/providers/changelog.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod/riverpod.dart';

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
          "type": "feat",
          "entries": [{"id": "1a2b3c4", "text": {"en": "Override scripts"}}]
        }
      ]
    }
  ]
}
''';

/// `globalState.packageInfo` is `late final`, so the running version is fixed
/// once per test isolate; vary the asset instead of the build.
const runningVersion = '0.8.96';

ProviderContainer buildContainer(String source) {
  final container = ProviderContainer(
    overrides: [changelogSourceProvider.overrideWith((ref) async => source)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    globalState.packageInfo = PackageInfo(
      appName: 'FlClash',
      packageName: 'com.follow.clash',
      version: runningVersion,
      buildNumber: '1',
    );
  });

  group('changelogProvider', () {
    test('decodes the bundled asset', () async {
      final changelog = await buildContainer(
        _asset,
      ).read(changelogProvider.future);

      expect(changelog.versions.single.tag, 'v0.8.96');
    });

    test('returns an empty changelog when the asset is malformed', () async {
      final changelog = await buildContainer(
        'not json',
      ).read(changelogProvider.future);

      expect(changelog.versions, isEmpty);
    });

    test('returns an empty changelog for an unsupported schema', () async {
      final changelog = await buildContainer(
        '{"schemaVersion": 99, "versions": [{"version": "1.0.0", "tag": "v1"}]}',
      ).read(changelogProvider.future);

      expect(changelog.versions, isEmpty);
    });

    test('returns an empty changelog when the asset is missing', () async {
      final container = ProviderContainer(
        overrides: [
          changelogSourceProvider.overrideWith(
            (ref) async => throw Exception('asset not found'),
          ),
        ],
      );
      addTearDown(container.dispose);

      expect(
        (await container.read(changelogProvider.future)).versions,
        isEmpty,
      );
    });
  });

  group('currentChangelogVersionProvider', () {
    test('picks the section matching the running build', () async {
      final version = await buildContainer(
        _asset,
      ).read(currentChangelogVersionProvider.future);

      expect(version?.tag, 'v0.8.96');
    });

    test('is null when the running build has no section', () async {
      final version = await buildContainer(
        '{"schemaVersion": 1, "versions": [{"version": "0.9.9", "tag": "v0.9.9"}]}',
      ).read(currentChangelogVersionProvider.future);

      expect(version, isNull);
    });
  });

  group('hasUnseenChangelogProvider', () {
    void setLastSeen(ProviderContainer container, String version) {
      container
          .read(appSettingProvider.notifier)
          .update((state) => state.copyWith(lastSeenChangelogVersion: version));
    }

    test('is false on a fresh install, so the user is not interrupted', () {
      final container = buildContainer(_asset);

      expect(container.read(appSettingProvider).lastSeenChangelogVersion, '');
      expect(container.read(hasUnseenChangelogProvider), isFalse);
    });

    test('is true after an in place update', () {
      final container = buildContainer(_asset);
      setLastSeen(container, '0.8.95');

      expect(container.read(hasUnseenChangelogProvider), isTrue);
    });

    test('is false once the running version has been seen', () {
      final container = buildContainer(_asset);
      setLastSeen(container, '0.8.96');

      expect(container.read(hasUnseenChangelogProvider), isFalse);
    });

    test('is false when the stored version is newer than the build', () {
      final container = buildContainer(_asset);
      setLastSeen(container, '0.9.0');

      expect(container.read(hasUnseenChangelogProvider), isFalse);
    });
  });
}
