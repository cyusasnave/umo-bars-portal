import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/haptics.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/features/auth/data/auth_failure.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/guidance_line.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/shake.dart';

/// Returns null on success, or the classified failure.
typedef OtpAction = Future<AuthFailure?> Function();
typedef OtpSubmit = Future<AuthFailure?> Function(String code);

/// The code step body under the intro: six boxes over one hidden field
/// (paste fills them, SMS autofill, checks itself on the 6th digit), the
/// status lines, the 30 s resend lock, and the expired panel when the 5 min
/// timer runs out or the server says the code expired.
///
/// [onSubmit]: [CodeWrongFailure] clears and shakes; [CodeExpiredFailure]
/// opens the expired panel; other failures show their message. On success the
/// flow moves on itself (the "Checking the code" row stays until then).
class OtpStep extends StatefulWidget {
  const OtpStep({
    super.key,
    required this.onSubmit,
    required this.onResend,
    required this.maskedPhone,
    this.startExpired = false,
    this.sentAt,
    this.codeLifetime = const Duration(minutes: 5),
    this.resendAfter = const Duration(seconds: 30),
    this.extraActions = const [],
    this.autofocus = true,
  });

  final OtpSubmit onSubmit;

  /// Sends a new code (Resend and "Send a new code"); the timers restart when
  /// it succeeds.
  final OtpAction onResend;

  /// For the expired panel: "We'll send a fresh one to 0788 •••456."
  final String maskedPhone;

  /// Open on the expired panel (a later step's PATCH said the code expired).
  final bool startExpired;

  /// When the current code was sent; now when null. A flow that leaves the
  /// code step and comes back passes the time it kept, so the countdown and
  /// the resend lock carry on (and a code that ran out opens expired). The
  /// step restarts from now after its own resend, and from a newer [sentAt]
  /// when the caller passes one; record `DateTime.now()` when [onResend]
  /// succeeds to keep the two in step.
  final DateTime? sentAt;
  final Duration codeLifetime;
  final Duration resendAfter;

  /// Under the resend row, e.g. sign-up's "Change number".
  final List<Widget> extraActions;
  final bool autofocus;

  @override
  State<OtpStep> createState() => _OtpStepState();
}

class _OtpStepState extends State<OtpStep> {
  static const _length = 6;

  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _ticker;
  late DateTime _sentAt;
  Duration _left = Duration.zero;
  bool _checking = false;
  bool _resending = false;
  bool _wrongCode = false;
  String? _error;
  int _shakes = 0;
  late bool _expired = widget.startExpired;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
    _focus.addListener(() => setState(() {}));
    _startTimers(widget.sentAt ?? DateTime.now());
  }

  @override
  void didUpdateWidget(OtpStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    final sentAt = widget.sentAt;
    if (sentAt != null &&
        sentAt != oldWidget.sentAt &&
        sentAt.isAfter(_sentAt)) {
      _expired = false;
      _startTimers(sentAt);
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _startTimers(DateTime sentAt) {
    _sentAt = sentAt;
    _left = _codeLeft;
    _ticker?.cancel();
    if (_left == Duration.zero) _expired = true;
    if (_expired) return;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  Duration get _codeLeft {
    final left = widget.codeLifetime - DateTime.now().difference(_sentAt);
    return left.isNegative ? Duration.zero : left;
  }

  void _tick() {
    setState(() {
      _left = _codeLeft;
      if (_left == Duration.zero && !_checking) _expire();
    });
  }

  void _expire() {
    _ticker?.cancel();
    _expired = true;
    _error = null;
    _wrongCode = false;
    _controller.clear();
    _focus.unfocus();
  }

  Duration get _resendWait {
    final wait = widget.resendAfter - DateTime.now().difference(_sentAt);
    return wait.isNegative ? Duration.zero : wait;
  }

  void _onChanged() {
    final code = _controller.text;
    if (code.isNotEmpty && (_error != null || _wrongCode)) {
      setState(() {
        _error = null;
        _wrongCode = false;
      });
    } else {
      setState(() {});
    }
    if (code.length == _length && !_checking) _submit(code);
  }

  Future<void> _submit(String code) async {
    setState(() => _checking = true);
    final failure = await widget.onSubmit(code);
    if (!mounted) return;
    if (failure == null) return;

    final l10n = context.l10n;
    setState(() {
      _checking = false;
      switch (failure) {
        case CodeExpiredFailure():
          _expire();
        case CodeWrongFailure():
          _wrongCode = true;
          _error = l10n.authCodeWrong;
          _shakes++;
        case NetworkFailure():
          _error = l10n.noConnectionTitle;
        default:
          _error = failure.message ?? l10n.errorBody;
      }
      if (!_expired) _controller.clear();
    });
    if (failure is CodeWrongFailure) UmoHaptic.error.play();
    if (!_expired) _focus.requestFocus();
  }

  Future<void> _resend() async {
    if (_resending) return;
    setState(() {
      _resending = true;
      _error = null;
    });
    final failure = await widget.onResend();
    if (!mounted) return;
    final l10n = context.l10n;
    setState(() {
      _resending = false;
      if (failure == null) {
        _expired = false;
        _wrongCode = false;
        _controller.clear();
        _startTimers(DateTime.now());
      } else {
        _error = failure is NetworkFailure
            ? l10n.noConnectionTitle
            : failure.message ?? l10n.errorBody;
      }
    });
    if (failure == null) _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return _expired ? _buildExpired(context) : _buildEntry(context);
  }

  Widget _buildEntry(BuildContext context) {
    final l10n = context.l10n;
    final code = _controller.text;
    final wait = _resendWait;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 20,
      children: [
        Shake(
          trigger: _shakes,
          child: SizedBox(
            height: 60,
            child: Stack(
              children: [
                // The hidden field below carries the label and the digits.
                ExcludeSemantics(
                  child: Row(
                    spacing: 8,
                    children: [
                      for (var i = 0; i < _length; i++)
                        Expanded(
                          child: _CodeBox(
                            digit: i < code.length ? code[i] : null,
                            active:
                                i == code.length &&
                                _focus.hasFocus &&
                                !_checking,
                            error: _wrongCode,
                          ),
                        ),
                    ],
                  ),
                ),
                Positioned.fill(
                  child: Opacity(
                    opacity: 0,
                    alwaysIncludeSemantics: true,
                    child: Semantics(
                      label: l10n.authCodeFieldLabel,
                      child: TextField(
                        controller: _controller,
                        focusNode: _focus,
                        autofocus: widget.autofocus,
                        readOnly: _checking,
                        keyboardType: TextInputType.number,
                        autofillHints: const [AutofillHints.oneTimeCode],
                        autocorrect: false,
                        enableSuggestions: false,
                        showCursor: false,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(_length),
                        ],
                        style: const TextStyle(fontSize: 16),
                        decoration: const InputDecoration.collapsed(
                          hintText: null,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Semantics(
          liveRegion: true,
          container: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              if (_error != null)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    const Icon(
                      Symbols.error_rounded,
                      size: 20,
                      color: AuthColors.danger,
                    ),
                    Expanded(
                      child: Text(
                        _error!,
                        style: AuthType.status.copyWith(
                          color: AuthColors.danger,
                        ),
                      ),
                    ),
                  ],
                ),
              if (_checking)
                Row(
                  spacing: 8,
                  children: [
                    const AuthSpinner(),
                    Text(l10n.authCodeChecking, style: AuthType.status),
                  ],
                ),
              Text(
                l10n.authCodeExpiresIn(_clock(_left)),
                style: AuthType.status.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AuthTextButton(
              label: wait > Duration.zero
                  ? l10n.authResendIn(_clock(wait))
                  : l10n.authResendCode,
              tabular: true,
              onPressed: wait > Duration.zero || _resending || _checking
                  ? null
                  : _resend,
            ),
            ...widget.extraActions,
          ],
        ),
      ],
    );
  }

  Widget _buildExpired(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 20,
      children: [
        ExcludeSemantics(
          child: SizedBox(
            height: 60,
            child: Row(
              spacing: 8,
              children: [
                for (var i = 0; i < _length; i++)
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AuthColors.codeBoxExpired,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
              ],
            ),
          ),
        ),
        AuthBanner(
          icon: Symbols.timer_off_rounded,
          tone: AuthBannerTone.warning,
          lead: l10n.authCodeExpiredLead,
          body: l10n.authCodeExpiredBody(widget.maskedPhone),
        ),
        if (_error != null) GuidanceLine.error(_error!),
        AuthButton(
          label: l10n.authSendNewCode,
          loading: _resending,
          onPressed: _resend,
        ),
        ...widget.extraActions,
      ],
    );
  }

  static String _clock(Duration d) {
    final seconds = (d.inMilliseconds / 1000).ceil();
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}

class _CodeBox extends StatelessWidget {
  const _CodeBox({
    required this.digit,
    required this.active,
    required this.error,
  });

  final String? digit;
  final bool active;
  final bool error;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: active ? AuthColors.fieldFillFocused : AuthColors.fieldFill,
        borderRadius: BorderRadius.circular(14),
      ),
      child: AnimatedContainer(
        duration: AuthMotion.field,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: error ? AuthColors.danger : AuthColors.fieldBorder,
            width: error ? 2 : 1,
          ),
        ),
        alignment: Alignment.center,
        child: digit != null
            ? Text(digit!, style: AuthType.codeDigit)
            : active
            ? const _Caret()
            : null,
      ),
    );
  }
}

class _Caret extends StatefulWidget {
  const _Caret();

  @override
  State<_Caret> createState() => _CaretState();
}

class _CaretState extends State<_Caret> with SingleTickerProviderStateMixin {
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (UmoMotion.reduced(context)) {
      _blink.value = 1;
      _blink.stop();
    } else if (!_blink.isAnimating) {
      _blink.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _blink, curve: Curves.easeInOutExpo),
      child: Container(width: 2, height: 26, color: AuthColors.primary),
    );
  }
}
