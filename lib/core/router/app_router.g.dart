// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The Admin tab needs READ on one of the four hub routes and on every menu
/// above it (critic 33). Watched only in a business session, so the menu is
/// never fetched without a token.

@ProviderFor(showAdminTab)
final showAdminTabProvider = ShowAdminTabProvider._();

/// The Admin tab needs READ on one of the four hub routes and on every menu
/// above it (critic 33). Watched only in a business session, so the menu is
/// never fetched without a token.

final class ShowAdminTabProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// The Admin tab needs READ on one of the four hub routes and on every menu
  /// above it (critic 33). Watched only in a business session, so the menu is
  /// never fetched without a token.
  ShowAdminTabProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'showAdminTabProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$showAdminTabHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return showAdminTab(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$showAdminTabHash() => r'394a988d2cbdf251c77e8a4c2a174c7ccdce34d5';

@ProviderFor(appRouter)
final appRouterProvider = AppRouterProvider._();

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  AppRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appRouterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appRouterHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return appRouter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$appRouterHash() => r'bf4fd3dfc7a5d4ded1f9d1d4914c418e28d9bd14';
