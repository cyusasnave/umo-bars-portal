/// The two segments of an application's versions screen, as the router and
/// the forms name them.
enum VersionKind {
  policy('policy', '/device/application/version-policy'),
  allowance('allowance', '/device/application/version-allowance');

  const VersionKind(this.segment, this.path);

  /// The route segment and the `tab` query value.
  final String segment;

  /// The device-manager list path.
  final String path;

  /// [segment] back to a kind; null for anything else.
  static VersionKind? fromSegment(String? segment) {
    for (final kind in values) {
      if (kind.segment == segment) return kind;
    }
    return null;
  }
}
