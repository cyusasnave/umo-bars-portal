import 'package:umo_bars_portal/core/widgets/chips.dart';

/// The chip tone of any staff status name (subscription, plan, invoice,
/// payment, account), matched case-insensitively (critic 8). Unknown names
/// are muted.
ChipTone staffStatusTone(String? name) {
  switch (name?.trim().toUpperCase().replaceAll(' ', '_')) {
    case 'ACTIVE' || 'PAID' || 'COMPLETED':
      return ChipTone.success;
    case 'TRIAL':
      return ChipTone.info;
    case 'OVERDUE' || 'FAILED':
      return ChipTone.danger;
    case 'PENDING' ||
        'PROCESSING' ||
        'SENT' ||
        'PARTIALLY_PAID' ||
        'PAUSED' ||
        'SUSPENDED' ||
        'INACTIVE':
      return ChipTone.caution;
    default:
      return ChipTone.muted;
  }
}
