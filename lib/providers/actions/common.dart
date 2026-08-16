part of '../action.dart';

@Riverpod(keepAlive: true)
class CommonAction extends _$CommonAction {
  CoreController get _core => ref.read(coreHandlerProvider);

  @override
  void build() {}

  void toggleRunning() {
    final running = !ref.read(isStartProvider);
    ref
        .read(setupActionProvider.notifier)
        .setRunning(running, initialize: running && !ref.read(initProvider));
  }

  void updateSpeedStatistics() {
    ref
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(showTrayTitle: !state.showTrayTitle));
  }

  void updateMode() {
    ref.read(patchClashConfigProvider.notifier).update((state) {
      final index = Mode.values.indexWhere((item) => item == state.mode);
      if (index == -1) return state;
      final nextIndex = index + 1 > Mode.values.length - 1 ? 0 : index + 1;
      return state.copyWith(mode: Mode.values[nextIndex]);
    });
  }

  Future<void> updateTraffic() async {
    final onlyStatisticsProxy = ref.read(
      appSettingProvider.select((state) => state.onlyStatisticsProxy),
    );
    try {
      final traffic = await _core.getTraffic(onlyStatisticsProxy);
      ref.read(trafficsProvider.notifier).addTraffic(traffic);
      ref.read(totalTrafficProvider.notifier).value = await _core
          .getTotalTraffic(onlyStatisticsProxy);
    } catch (error) {
      commonPrint.log(
        'updateTraffic error: $error',
        logLevel: coreFailureLogLevel(error),
      );
    }
  }

  /// Startup notices are mutually exclusive: an available update outranks the
  /// notes for the build already running, and only one of them interrupts.
  Future<void> handleStartupNotices() async {
    if (await autoCheckUpdate()) {
      return;
    }
    await showWhatsNew();
  }

  Future<bool> autoCheckUpdate() async {
    if (!ref.read(appSettingProvider).autoCheckUpdate) return false;
    final res = await request.checkForUpdate();
    await checkUpdateResultHandle(data: res);
    return res != null;
  }

  Future<void> showWhatsNew() async {
    final version = globalState.packageInfo.version;
    final lastSeen = ref.read(appSettingProvider).lastSeenChangelogVersion;
    if (lastSeen.isEmpty) {
      _markChangelogSeen(version);
      return;
    }
    if (!ref.read(hasUnseenChangelogProvider)) {
      return;
    }
    final current = await ref.read(currentChangelogVersionProvider.future);
    _markChangelogSeen(version);
    if (current == null || current.isEmpty) {
      return;
    }
    await _showChangelogDialog(current);
  }

  Future<void> _showChangelogDialog(ChangelogVersion version) async {
    final context = globalState.navigatorKey.currentContext;
    if (context == null) {
      return;
    }
    await dialogs.showMessage(
      title: currentAppLocalizations.whatsNew,
      cancelable: false,
      message: _changelogSpan(context, version),
    );
  }

  void _markChangelogSeen(String version) {
    ref
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(lastSeenChangelogVersion: version));
  }

  TextSpan _changelogSpan(BuildContext context, ChangelogVersion version) {
    final textTheme = context.textTheme;
    final locale = changelogLocaleKey(Localizations.localeOf(context));
    return TextSpan(
      text: '${version.tag}\n',
      style: textTheme.headlineSmall,
      children: [
        for (final group in version.visibleGroups) ...[
          TextSpan(
            text:
                '\n${changelogGroupTitle(currentAppLocalizations, group.type)}\n',
            style: textTheme.labelLarge?.copyWith(
              color: group.type == ChangelogType.breaking
                  ? context.colorScheme.error
                  : context.colorScheme.primary,
            ),
          ),
          for (final entry in group.entries)
            TextSpan(
              text: '• ${entry.textFor(locale)}\n',
              style: textTheme.bodyMedium,
            ),
        ],
      ],
    );
  }

  Future<void> checkUpdateResultHandle({
    Map<String, dynamic>? data,
    bool isUser = false,
  }) async {
    if (data != null) {
      final tagName = data['tag_name'];
      final body = data['body'];
      final submits = parseReleaseBody(body);
      final context = globalState.navigatorKey.currentContext!;
      final textTheme = context.textTheme;
      final res = await dialogs.showMessage(
        title: currentAppLocalizations.discoverNewVersion,
        message: TextSpan(
          text: '$tagName \n',
          style: textTheme.headlineSmall,
          children: [
            TextSpan(text: '\n', style: textTheme.bodyMedium),
            for (final submit in submits)
              TextSpan(text: '- $submit \n', style: textTheme.bodyMedium),
          ],
        ),
        confirmText: currentAppLocalizations.goDownload,
        cancelText: isUser ? null : currentAppLocalizations.noLongerRemind,
      );
      if (res == true) {
        launchUrl(Uri.parse('https://github.com/$repository/releases/latest'));
      } else if (!isUser && res == false) {
        ref
            .read(appSettingProvider.notifier)
            .update((state) => state.copyWith(autoCheckUpdate: false));
      }
    } else if (isUser) {
      dialogs.showMessage(
        title: currentAppLocalizations.checkUpdate,
        message: TextSpan(text: currentAppLocalizations.checkUpdateError),
      );
    }
  }
}
