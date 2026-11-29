import 'package:flutter/widgets.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/phone_rules.dart';

/// `0788123456` → `0788 •••456` (first 4, then the last 3). Usernames and
/// emails are shown as they are.
String maskPhone(String phone) {
  if (phone.trim().isEmpty || looksLikeUsername(phone)) return phone.trim();
  final digits = normalizePhoneDigits(phone);
  if (digits.length < 8) return formatPhoneDigits(digits);
  return '${digits.substring(0, 4)} •••${digits.substring(digits.length - 3)}';
}

/// `0788123456` → `0788 123 456` for display; usernames unchanged.
String displayPhone(String phone) => looksLikeUsername(phone)
    ? phone.trim()
    : formatPhoneDigits(normalizePhoneDigits(phone));

/// The masked number in tabular figures, read digit-group by group.
class MaskedPhone extends StatelessWidget {
  const MaskedPhone(this.phone, {super.key, this.style});

  final String phone;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Text(
      maskPhone(phone),
      style: (style ?? const TextStyle()).copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
