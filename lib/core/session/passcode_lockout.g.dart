// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'passcode_lockout.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(passcodeLockout)
final passcodeLockoutProvider = PasscodeLockoutProvider._();

final class PasscodeLockoutProvider
    extends
        $FunctionalProvider<PasscodeLockout, PasscodeLockout, PasscodeLockout>
    with $Provider<PasscodeLockout> {
  PasscodeLockoutProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'passcodeLockoutProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$passcodeLockoutHash();

  @$internal
  @override
  $ProviderElement<PasscodeLockout> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PasscodeLockout create(Ref ref) {
    return passcodeLockout(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PasscodeLockout value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PasscodeLockout>(value),
    );
  }
}

String _$passcodeLockoutHash() => r'f89172c354f2a4b70dbe56c6f283c9946aa09e51';
