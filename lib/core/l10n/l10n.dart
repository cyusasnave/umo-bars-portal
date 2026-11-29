import 'package:flutter/widgets.dart';
import 'package:umo_bars_portal/core/l10n/generated/app_localizations.dart';

export 'package:umo_bars_portal/core/l10n/generated/app_localizations.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
