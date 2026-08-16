// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../changelog.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Split out so tests can override the asset without touching the bundle.

@ProviderFor(changelogSource)
final changelogSourceProvider = ChangelogSourceProvider._();

/// Split out so tests can override the asset without touching the bundle.

final class ChangelogSourceProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  /// Split out so tests can override the asset without touching the bundle.
  ChangelogSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changelogSourceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$changelogSourceHash();

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    return changelogSource(ref);
  }
}

String _$changelogSourceHash() => r'67a1e53d61858f74909f47833c0265d3189cca6b';

/// The bundled changelog, or an empty one when the asset is missing or was
/// written by a newer version of `tool/changelog.dart`.

@ProviderFor(changelog)
final changelogProvider = ChangelogProvider._();

/// The bundled changelog, or an empty one when the asset is missing or was
/// written by a newer version of `tool/changelog.dart`.

final class ChangelogProvider
    extends
        $FunctionalProvider<
          AsyncValue<Changelog>,
          Changelog,
          FutureOr<Changelog>
        >
    with $FutureModifier<Changelog>, $FutureProvider<Changelog> {
  /// The bundled changelog, or an empty one when the asset is missing or was
  /// written by a newer version of `tool/changelog.dart`.
  ChangelogProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'changelogProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$changelogHash();

  @$internal
  @override
  $FutureProviderElement<Changelog> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Changelog> create(Ref ref) {
    return changelog(ref);
  }
}

String _$changelogHash() => r'1be52f3e1bad72b699ce0286e5586f6fadb384b6';

/// The section for the running build, used by the what's new sheet.

@ProviderFor(currentChangelogVersion)
final currentChangelogVersionProvider = CurrentChangelogVersionProvider._();

/// The section for the running build, used by the what's new sheet.

final class CurrentChangelogVersionProvider
    extends
        $FunctionalProvider<
          AsyncValue<ChangelogVersion?>,
          ChangelogVersion?,
          FutureOr<ChangelogVersion?>
        >
    with
        $FutureModifier<ChangelogVersion?>,
        $FutureProvider<ChangelogVersion?> {
  /// The section for the running build, used by the what's new sheet.
  CurrentChangelogVersionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentChangelogVersionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentChangelogVersionHash();

  @$internal
  @override
  $FutureProviderElement<ChangelogVersion?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ChangelogVersion?> create(Ref ref) {
    return currentChangelogVersion(ref);
  }
}

String _$currentChangelogVersionHash() =>
    r'6d2d37053ed555db2fc54eebfbf7619a3e4dbda3';

/// True when the app was updated in place and the user has not seen the notes
/// yet. A fresh install has no last seen version and is never interrupted.

@ProviderFor(hasUnseenChangelog)
final hasUnseenChangelogProvider = HasUnseenChangelogProvider._();

/// True when the app was updated in place and the user has not seen the notes
/// yet. A fresh install has no last seen version and is never interrupted.

final class HasUnseenChangelogProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// True when the app was updated in place and the user has not seen the notes
  /// yet. A fresh install has no last seen version and is never interrupted.
  HasUnseenChangelogProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hasUnseenChangelogProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hasUnseenChangelogHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return hasUnseenChangelog(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$hasUnseenChangelogHash() =>
    r'58ca71e2c3cee79f89f751b8c79723e56a79d73a';
