import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ChangelogView extends ConsumerWidget {
  const ChangelogView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    return CommonScaffold(
      title: appLocalizations.changelog,
      body: ref
          .watch(changelogProvider)
          .when(
            data: (changelog) => ChangelogList(versions: changelog.versions),
            loading: () => const Center(child: CommonCircleLoading()),
            error: (_, _) => NullStatus(label: appLocalizations.changelogEmpty),
          ),
    );
  }
}

class ChangelogList extends StatelessWidget {
  const ChangelogList({super.key, required this.versions});

  final List<ChangelogVersion> versions;

  @override
  Widget build(BuildContext context) {
    if (versions.isEmpty) {
      return NullStatus(label: context.appLocalizations.changelogEmpty);
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 16),
      itemCount: versions.length,
      itemBuilder: (_, index) => ChangelogVersionTile(
        version: versions[index],
        initiallyExpanded: index == 0,
      ),
    );
  }
}

class ChangelogVersionTile extends StatelessWidget {
  const ChangelogVersionTile({
    super.key,
    required this.version,
    this.initiallyExpanded = false,
  });

  final ChangelogVersion version;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      key: PageStorageKey(version.tag),
      initiallyExpanded: initiallyExpanded,
      shape: const Border(),
      collapsedShape: const Border(),
      tilePadding: const EdgeInsets.symmetric(horizontal: 16),
      title: Text(version.tag, style: context.textTheme.titleMedium?.toBold),
      subtitle: version.date.isEmpty ? null : Text(version.date),
      children: [ChangelogVersionBody(version: version)],
    );
  }
}

class ChangelogVersionBody extends StatelessWidget {
  const ChangelogVersionBody({super.key, required this.version});

  final ChangelogVersion version;

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final locale = changelogLocaleKey(Localizations.localeOf(context));
    final groups = version.visibleGroups;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          if (groups.isEmpty)
            Text(
              appLocalizations.changelogEmptyVersion,
              style: context.textTheme.bodyMedium?.toLight,
            ),
          for (final group in groups)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  changelogGroupTitle(appLocalizations, group.type),
                  style: context.textTheme.labelLarge?.copyWith(
                    color: group.type == ChangelogType.breaking
                        ? context.colorScheme.error
                        : context.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                for (final entry in group.entries)
                  ChangelogEntryLine(text: entry.textFor(locale)),
              ],
            ),
        ],
      ),
    );
  }
}

class ChangelogEntryLine extends StatelessWidget {
  const ChangelogEntryLine({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final style = context.textTheme.bodyMedium;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text('•', style: style),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}
