import 'dart:convert';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'config.dart';

part 'generated/changelog.g.dart';

const changelogAssetPath = 'assets/changelog/changelog.json';

/// Split out so tests can override the asset without touching the bundle.
@riverpod
Future<String> changelogSource(Ref ref) =>
    rootBundle.loadString(changelogAssetPath);

/// The bundled changelog, or an empty one when the asset is missing or was
/// written by a newer version of `tool/changelog.dart`.
@riverpod
Future<Changelog> changelog(Ref ref) async {
  try {
    final source = await ref.watch(changelogSourceProvider.future);
    final changelog = Changelog.fromJson(
      jsonDecode(source) as Map<String, dynamic>,
    );
    if (!changelog.isSupported) {
      commonPrint.log(
        'changelog asset schema ${changelog.schemaVersion} is not supported',
        logLevel: LogLevel.warning,
      );
      return const Changelog();
    }
    return changelog;
  } catch (error) {
    commonPrint.log(
      'changelog asset load failed ${compactError(error)}',
      logLevel: LogLevel.warning,
    );
    return const Changelog();
  }
}

/// The section for the running build, used by the what's new sheet.
@riverpod
Future<ChangelogVersion?> currentChangelogVersion(Ref ref) async {
  final changelog = await ref.watch(changelogProvider.future);
  return changelog.versionOf(globalState.packageInfo.version);
}

/// True when the app was updated in place and the user has not seen the notes
/// yet. A fresh install has no last seen version and is never interrupted.
@riverpod
bool hasUnseenChangelog(Ref ref) {
  final lastSeen = ref.watch(
    appSettingProvider.select((state) => state.lastSeenChangelogVersion),
  );
  if (lastSeen.isEmpty) {
    return false;
  }
  return compareVersions(globalState.packageInfo.version, lastSeen) > 0;
}
