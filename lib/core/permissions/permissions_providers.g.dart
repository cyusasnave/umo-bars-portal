// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'permissions_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Fetched once after sign-in; the tab set is fixed from it for the session.

@ProviderFor(menuTree)
final menuTreeProvider = MenuTreeProvider._();

/// Fetched once after sign-in; the tab set is fixed from it for the session.

final class MenuTreeProvider
    extends
        $FunctionalProvider<AsyncValue<MenuTree>, MenuTree, FutureOr<MenuTree>>
    with $FutureModifier<MenuTree>, $FutureProvider<MenuTree> {
  /// Fetched once after sign-in; the tab set is fixed from it for the session.
  MenuTreeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'menuTreeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$menuTreeHash();

  @$internal
  @override
  $FutureProviderElement<MenuTree> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<MenuTree> create(Ref ref) {
    return menuTree(ref);
  }
}

String _$menuTreeHash() => r'd64fd320ce21c5fd6363acaf433136eb9dd4e96f';

/// Scopes for a portal route, cached for the session.

@ProviderFor(routeScopes)
final routeScopesProvider = RouteScopesFamily._();

/// Scopes for a portal route, cached for the session.

final class RouteScopesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>>,
          Set<String>,
          FutureOr<Set<String>>
        >
    with $FutureModifier<Set<String>>, $FutureProvider<Set<String>> {
  /// Scopes for a portal route, cached for the session.
  RouteScopesProvider._({
    required RouteScopesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'routeScopesProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$routeScopesHash();

  @override
  String toString() {
    return r'routeScopesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Set<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Set<String>> create(Ref ref) {
    final argument = this.argument as String;
    return routeScopes(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is RouteScopesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$routeScopesHash() => r'c3fb4d25e60a8de3216e00b2804f426eeb6fce8a';

/// Scopes for a portal route, cached for the session.

final class RouteScopesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Set<String>>, String> {
  RouteScopesFamily._()
    : super(
        retry: null,
        name: r'routeScopesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Scopes for a portal route, cached for the session.

  RouteScopesProvider call(String alias) =>
      RouteScopesProvider._(argument: alias, from: this);

  @override
  String toString() => r'routeScopesProvider';
}
