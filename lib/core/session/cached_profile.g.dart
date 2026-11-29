// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cached_profile.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(cachedProfileStore)
final cachedProfileStoreProvider = CachedProfileStoreProvider._();

final class CachedProfileStoreProvider
    extends
        $FunctionalProvider<
          CachedProfileStore,
          CachedProfileStore,
          CachedProfileStore
        >
    with $Provider<CachedProfileStore> {
  CachedProfileStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cachedProfileStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cachedProfileStoreHash();

  @$internal
  @override
  $ProviderElement<CachedProfileStore> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CachedProfileStore create(Ref ref) {
    return cachedProfileStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CachedProfileStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CachedProfileStore>(value),
    );
  }
}

String _$cachedProfileStoreHash() =>
    r'fb7301702e75edf2d6e69e4c6740fa7ddaedb8f3';
