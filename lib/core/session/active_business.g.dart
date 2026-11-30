// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_business.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The business every /core and /administration call is scoped to (the server
/// keeps it per user, so there is no header to send).
///
/// Null when there is no business session, and while a switch runs or the app
/// is out of step with the server, so nothing is fetched against a half
/// switched account. Business-scoped providers watch this, fetch nothing while
/// it is null, and refetch by themselves when it changes.

@ProviderFor(activeBusinessId)
final activeBusinessIdProvider = ActiveBusinessIdProvider._();

/// The business every /core and /administration call is scoped to (the server
/// keeps it per user, so there is no header to send).
///
/// Null when there is no business session, and while a switch runs or the app
/// is out of step with the server, so nothing is fetched against a half
/// switched account. Business-scoped providers watch this, fetch nothing while
/// it is null, and refetch by themselves when it changes.

final class ActiveBusinessIdProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// The business every /core and /administration call is scoped to (the server
  /// keeps it per user, so there is no header to send).
  ///
  /// Null when there is no business session, and while a switch runs or the app
  /// is out of step with the server, so nothing is fetched against a half
  /// switched account. Business-scoped providers watch this, fetch nothing while
  /// it is null, and refetch by themselves when it changes.
  ActiveBusinessIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeBusinessIdProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeBusinessIdHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return activeBusinessId(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$activeBusinessIdHash() => r'3a01f5c1df9de412dd290dd2b9716b9f604f8064';

/// Prefix for every amount: `activeBusiness.currency.code`, RWF when absent.

@ProviderFor(currencyCode)
final currencyCodeProvider = CurrencyCodeProvider._();

/// Prefix for every amount: `activeBusiness.currency.code`, RWF when absent.

final class CurrencyCodeProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// Prefix for every amount: `activeBusiness.currency.code`, RWF when absent.
  CurrencyCodeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currencyCodeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currencyCodeHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return currencyCode(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$currencyCodeHash() => r'e31c35fd1ffb38cdf893e109d0cd2fc22c10dbbb';

/// GET /administration/business/user: every business the user is assigned
/// to, in server order. Fetched while someone watches it (Settings, the
/// Switch business sheet); show it only when
/// `config.assignedToMultipleBusinesses`. Throws [AuthFailure].

@ProviderFor(myBusinesses)
final myBusinessesProvider = MyBusinessesProvider._();

/// GET /administration/business/user: every business the user is assigned
/// to, in server order. Fetched while someone watches it (Settings, the
/// Switch business sheet); show it only when
/// `config.assignedToMultipleBusinesses`. Throws [AuthFailure].

final class MyBusinessesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<BusinessSummary>>,
          List<BusinessSummary>,
          FutureOr<List<BusinessSummary>>
        >
    with
        $FutureModifier<List<BusinessSummary>>,
        $FutureProvider<List<BusinessSummary>> {
  /// GET /administration/business/user: every business the user is assigned
  /// to, in server order. Fetched while someone watches it (Settings, the
  /// Switch business sheet); show it only when
  /// `config.assignedToMultipleBusinesses`. Throws [AuthFailure].
  MyBusinessesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myBusinessesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myBusinessesHash();

  @$internal
  @override
  $FutureProviderElement<List<BusinessSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<BusinessSummary>> create(Ref ref) {
    return myBusinesses(ref);
  }
}

String _$myBusinessesHash() => r'f63d82dede3420ef0ec4dcfab4672e4913af54f9';

@ProviderFor(BusinessSwitch)
final businessSwitchProvider = BusinessSwitchProvider._();

final class BusinessSwitchProvider
    extends $NotifierProvider<BusinessSwitch, BusinessSwitchState> {
  BusinessSwitchProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'businessSwitchProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$businessSwitchHash();

  @$internal
  @override
  BusinessSwitch create() => BusinessSwitch();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BusinessSwitchState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BusinessSwitchState>(value),
    );
  }
}

String _$businessSwitchHash() => r'0cd38c1dfe512c8ca50025163134337af9184eb1';

abstract class _$BusinessSwitch extends $Notifier<BusinessSwitchState> {
  BusinessSwitchState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<BusinessSwitchState, BusinessSwitchState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<BusinessSwitchState, BusinessSwitchState>,
              BusinessSwitchState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
