import 'models.dart';

const changelogTitle = '# Changelog';

/// Everything below this marker predates the structured pipeline and is kept
/// verbatim. The generator never writes past it.
const changelogFrozenMarker = '<!-- changelog:frozen -->';

const changelogFrozenNote =
    '<!-- Entries below predate the structured pipeline. Their wording is kept as '
    'written; only the heading and list style were normalized. -->';

const releaseBeginMarker = '<!-- flclash:changelog:begin -->';
const releaseEndMarker = '<!-- flclash:changelog:end -->';

const telegramLimit = 900;

const emptyVersionNote = 'Internal improvements only.';

/// The structured part of `CHANGELOG.md`: title, versions, frozen marker.
String renderMarkdown(Changelog changelog) {
  final buffer = StringBuffer()
    ..writeln(changelogTitle)
    ..writeln();
  for (final version in changelog.versions) {
    buffer
      ..writeln(_heading(version))
      ..writeln();
    if (version.isEmpty) {
      buffer
        ..writeln(emptyVersionNote)
        ..writeln();
    }
    for (final group in version.groups) {
      buffer
        ..writeln('**${group.type.title}**')
        ..writeln();
      for (final entry in group.entries) {
        buffer.writeln(
          '- ${_prefix(entry)}${entry.textFor(changelogFallbackLocale)} '
          '(${entry.id})',
        );
      }
      buffer.writeln();
    }
  }
  buffer
    ..writeln(changelogFrozenMarker)
    ..writeln(changelogFrozenNote)
    ..writeln();
  return buffer.toString();
}

/// GitHub release body for a single version, wrapped in the markers the app
/// uses to separate real entries from the appended download template.
String renderRelease(ChangelogVersion version) {
  final buffer = StringBuffer()..writeln(releaseBeginMarker);
  if (version.isEmpty) {
    buffer.writeln('- $emptyVersionNote');
  }
  for (final group in version.groups) {
    buffer.writeln('### ${group.type.title}');
    for (final entry in group.entries) {
      buffer.writeln(
        '- ${_prefix(entry)}${entry.textFor(changelogFallbackLocale)}',
      );
    }
    buffer.writeln();
  }
  buffer.writeln(releaseEndMarker);
  return buffer.toString();
}

/// Telegram captions are capped at 1024 characters, so the text is truncated
/// with a pointer to the full notes instead of failing the upload.
String renderTelegram(ChangelogVersion version, {required String moreUrl}) {
  final buffer = StringBuffer();
  if (version.isEmpty) {
    buffer.writeln('• $emptyVersionNote');
  }
  for (final group in version.groups) {
    buffer.writeln('*${group.type.title}*');
    for (final entry in group.entries) {
      buffer.writeln('• ${entry.textFor(changelogFallbackLocale)}');
    }
    buffer.writeln();
  }
  final text = buffer.toString().trimRight();
  if (text.length <= telegramLimit) {
    return text;
  }
  final cut = text.substring(0, telegramLimit);
  final lastBreak = cut.lastIndexOf('\n');
  return '${cut.substring(0, lastBreak < 0 ? cut.length : lastBreak)}\n\n…\n$moreUrl';
}

/// Version headings stay the only `##` level; groups are bold lines because a
/// release carries a handful of entries and an `###` per group outweighs them.
String _heading(ChangelogVersion version) => version.date.isEmpty
    ? '## ${version.tag}'
    : '## ${version.tag} (${version.date})';

String _prefix(ChangelogEntry entry) =>
    entry.scope == null ? '' : '**${entry.scope}** ';
