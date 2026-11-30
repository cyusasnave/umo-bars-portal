import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/exception/offline.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/widgets/inline_notice.dart';
import 'package:umo_bars_portal/core/widgets/state_views.dart';

/// The one way a data screen reads an [AsyncValue], so data on screen is never
/// wiped by a reload:
/// - first load: [loading] (a skeleton);
/// - reload or refresh with data: the data stays, dimmed to 70%, until the new
///   value arrives;
/// - error with data: the data stays and [notice] (an [InlineNotice] with Try
///   again by default) sits [gap] above it;
/// - error without data: [error] (an [ErrorStateView] by default).
///
/// A screen that needs the skeleton on a reload too (business switch) passes
/// [showLoadingOnReload].
class AsyncBody<T> extends StatelessWidget {
  const AsyncBody({
    super.key,
    required this.value,
    required this.data,
    required this.loading,
    required this.onRetry,
    this.error,
    this.notice,
    this.gap = 16,
    this.showLoadingOnReload = false,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final Widget loading;
  final VoidCallback onRetry;
  final Widget Function(Object error, VoidCallback retry)? error;
  final Widget Function(Object error, VoidCallback retry)? notice;
  final double gap;
  final bool showLoadingOnReload;

  @override
  Widget build(BuildContext context) {
    final current = value;
    if (!current.hasValue ||
        (showLoadingOnReload && current.isReloading && !current.hasError)) {
      if (current.hasError && !current.isLoading) {
        final e = current.error!;
        return error?.call(e, onRetry) ??
            ErrorStateView(error: e, onRetry: onRetry);
      }
      return loading;
    }
    final shown = DimWhileLoading(
      loading: current.isLoading,
      child: data(current.requireValue),
    );
    if (!current.hasError) return shown;
    final e = current.error!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: [notice?.call(e, onRetry) ?? _defaultNotice(context, e), shown],
    );
  }

  Widget _defaultNotice(BuildContext context, Object e) {
    final l10n = context.l10n;
    return InlineNotice(
      lead: isOfflineError(e) ? l10n.noConnectionTitle : l10n.errorTitle,
      actionLabel: l10n.tryAgain,
      onAction: onRetry,
    );
  }
}

/// Keeps what is on screen at 70% while newer data loads (150 ms fade).
class DimWhileLoading extends StatelessWidget {
  const DimWhileLoading({
    super.key,
    required this.loading,
    required this.child,
  });

  final bool loading;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: loading ? 0.7 : 1,
      duration: UmoMotion.select,
      curve: UmoMotion.ease,
      child: child,
    );
  }
}
