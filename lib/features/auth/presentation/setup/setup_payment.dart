import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/api/config/environment.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_controller.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_shell.dart';
import 'package:umo_bars_portal/features/auth/presentation/setup/setup_style.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_sheet.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// The portal loads the same script (app/layout.tsx).
const iremboPayScript =
    'https://dashboard.irembopay.com/assets/payment/inline.js';

/// IremboPay knows en, fr and rw; anything else is English.
String iremboPayLocale(BuildContext context) =>
    switch (Localizations.localeOf(context).languageCode) {
      'rw' => 'rw',
      'fr' => 'fr',
      _ => 'en',
    };

/// A local page that loads inline.js and calls `IremboPay.initiate` the way
/// the portal does; the callback is posted to the `UmoPay` channel.
String iremboPayPage({
  required String publicKey,
  required String invoiceNumber,
  required String locale,
}) {
  final config = jsonEncode({
    'publicKey': publicKey,
    'invoiceNumber': invoiceNumber,
    'locale': locale,
  }).replaceAll('<', r'\u003c');
  return '''<!DOCTYPE html>
<html><head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
<style>
html,body{margin:0;background:#FFFFFF}
.irembopay-modal-right-footer,#irembopay-modalCloseButton{display:none!important}
</style>
</head><body>
<script>
(function () {
  var cfg = $config;
  function post(type, extra) {
    var message = extra || {};
    message.type = type;
    try { UmoPay.postMessage(JSON.stringify(message)); } catch (e) {}
  }
  function start() {
    if (!window.IremboPay || typeof IremboPay.initiate !== 'function') {
      post('loadError');
      return;
    }
    var locale = (IremboPay.locale && IremboPay.locale[cfg.locale.toUpperCase()]) || cfg.locale;
    try {
      IremboPay.initiate({
        publicKey: cfg.publicKey,
        invoiceNumber: cfg.invoiceNumber,
        locale: locale,
        callback: function (err, resp) {
          if (err) {
            post('error', { message: String((err && err.message) || err) });
          } else {
            post('success', {
              invoiceNumber: resp && resp.invoiceNumber,
              status: resp && resp.status
            });
          }
        }
      });
      post('ready');
    } catch (e) {
      post('error', { message: String((e && e.message) || e) });
    }
  }
  var script = document.createElement('script');
  script.src = '$iremboPayScript';
  script.onload = start;
  script.onerror = function () { post('loadError'); };
  document.head.appendChild(script);
})();
</script>
</body></html>''';
}

/// Opens IremboPay's checkout for [invoiceNumber] in a full-height sheet.
/// Returns null when it was closed before IremboPay answered.
Future<IremboResult?> showIremboPaySheet(
  BuildContext context, {
  required String invoiceNumber,
}) {
  final locale = iremboPayLocale(context);
  FocusScope.of(context).unfocus();
  return showAuthSheet<IremboResult>(
    context,
    dismissible: false,
    builder: (context) => _IremboPaySheet(
      html: iremboPayPage(
        publicKey: Environment.iremboPayPublicKey,
        invoiceNumber: invoiceNumber,
        locale: locale,
      ),
    ),
  );
}

class _IremboPaySheet extends StatefulWidget {
  const _IremboPaySheet({required this.html});

  final String html;

  @override
  State<_IremboPaySheet> createState() => _IremboPaySheetState();
}

class _IremboPaySheetState extends State<_IremboPaySheet> {
  late final WebViewController _web;
  bool _loading = true;
  bool _loadFailed = false;
  bool _answered = false;

  @override
  void initState() {
    super.initState();
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..addJavaScriptChannel('UmoPay', onMessageReceived: _onMessage)
      ..setNavigationDelegate(
        NavigationDelegate(
          onWebResourceError: (error) {
            if (error.isForMainFrame ?? false) _showLoadFailed();
          },
        ),
      );
    _load();
  }

  void _load() {
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    _web.loadHtmlString(widget.html);
  }

  void _showLoadFailed() {
    if (!mounted || _answered) return;
    setState(() {
      _loading = false;
      _loadFailed = true;
    });
  }

  void _onMessage(JavaScriptMessage message) {
    Object? data;
    try {
      data = jsonDecode(message.message);
    } catch (_) {
      return;
    }
    if (data is! Map) return;
    switch (data['type']) {
      case 'ready':
        if (mounted) setState(() => _loading = false);
      case 'loadError':
        _showLoadFailed();
      case 'success':
        _answer(IremboResult.success);
      case 'error':
        _answer(IremboResult.failed);
    }
  }

  void _answer(IremboResult result) {
    if (_answered || !mounted) return;
    _answered = true;
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final media = MediaQuery.of(context);
    final height = media.size.height - media.padding.top - 10;

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: l10n.setupIremboA11y,
      child: Container(
        height: height,
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 20,
              child: Center(
                child: Container(
                  width: 36,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AuthColors.sheetGrabber,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
            Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: SetupColors.hairline)),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 80,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: AuthTextButton(
                        label: l10n.close,
                        onPressed: () => Navigator.of(context).pop(),
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            l10n.setupIremboTitle,
                            maxLines: 1,
                            style: setupText(15, 20, weight: FontWeight.w600),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 4,
                            children: [
                              const Icon(
                                Symbols.lock_rounded,
                                size: 14,
                                color: AuthColors.textSecondary,
                              ),
                              Text(
                                l10n.setupIremboSecure,
                                maxLines: 1,
                                style: setupText(
                                  12,
                                  16,
                                  color: AuthColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 80),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(child: WebViewWidget(controller: _web)),
                  if (_loading)
                    Positioned.fill(
                      child: ColoredBox(
                        color: Colors.white,
                        child: Center(
                          child: Semantics(
                            label: l10n.setupIremboLoading,
                            child: const AuthSpinner(size: 32, strokeWidth: 3),
                          ),
                        ),
                      ),
                    ),
                  if (_loadFailed)
                    Positioned.fill(
                      child: ColoredBox(
                        color: Colors.white,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 8,
                            children: [
                              SetupCentreMessage(
                                gap: 12,
                                leading: const Icon(
                                  Symbols.wifi_off_rounded,
                                  size: 32,
                                  color: AuthColors.textSecondary,
                                ),
                                title: l10n.setupIremboLoadFailedTitle,
                                body: l10n.setupIremboLoadFailedBody,
                              ),
                              AuthTextButton(
                                label: l10n.tryAgain,
                                onPressed: _load,
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: media.padding.bottom),
          ],
        ),
      ),
    );
  }
}

/// "Confirming your payment": shown while the paid setup is completed.
class SetupPendingView extends StatelessWidget {
  const SetupPendingView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SetupPlainPage(
      child: SetupCentreMessage(
        leading: const AuthSpinner(size: 32, strokeWidth: 3),
        title: l10n.setupConfirmingTitle,
        body: l10n.setupConfirmingBody,
      ),
    );
  }
}

/// "Payment didn't go through": nothing charged, businesses kept.
class SetupFailedView extends StatelessWidget {
  const SetupFailedView({
    super.key,
    required this.count,
    required this.total,
    required this.onRetry,
    required this.onChooseAnother,
  });

  final int count;

  /// "RWF 30,000"; null when the price isn't known.
  final String? total;
  final VoidCallback onRetry;
  final VoidCallback onChooseAnother;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SetupPlainPage(
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          AuthButton(
            label: total == null
                ? l10n.tryAgain
                : l10n.setupTryAgainAmount(total!),
            onPressed: onRetry,
          ),
          SizedBox(
            height: 48,
            child: Center(
              child: AuthTextButton(
                label: l10n.setupChooseAnotherPlan,
                onPressed: onChooseAnother,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      child: SetupCentreMessage(
        gap: 12,
        leading: const Icon(
          Symbols.error_rounded,
          size: 48,
          color: AuthColors.danger,
        ),
        title: l10n.setupPayFailedTitle,
        body: l10n.setupPayFailedBody(count),
      ),
    );
  }
}
