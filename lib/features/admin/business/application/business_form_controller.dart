import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/widgets/date_picker/hour_picker_sheet.dart';
import 'package:umo_bars_portal/features/admin/business/data/business_requests.dart';

/// The update form's text fields, top to bottom.
enum BizField { name, tin, address, email, phone, momoCode, momoName }

final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// A logo picked on this phone: shown at once, uploaded on Save.
typedef PickedLogo = ({XFile file, String name, Uint8List bytes});

/// The draft of the Update business profile form, seeded once from the
/// loaded [Business]. Holds the seven text fields, the currency, the day end
/// ('HH:mm'), the credit category (null is None) and a picked logo; says
/// what is wrong ([errors]) and what the PUT sends ([body]).
class BusinessFormController extends ChangeNotifier {
  BusinessFormController();

  final Map<BizField, TextEditingController> text = {
    for (final f in BizField.values) f: TextEditingController(),
  };
  final Map<BizField, FocusNode> focus = {
    for (final f in BizField.values) f: FocusNode(),
  };

  Business? _seed;
  final Map<BizField, String> _initial = {};
  late String _initialCutoff;
  String? _initialCredit;

  /// The business the form edits; null until [prefill].
  Business? get seed => _seed;

  /// The day end the business had, kept on the wheel when it is off the
  /// hour.
  String get initialCutoff => _initialCutoff;

  late String currencyId;
  late String cutoff;
  String? creditCategoryId;

  PickedLogo? _picked;

  /// The picked logo's URL once uploaded, so Save again doesn't upload it
  /// twice.
  String? uploadedLogo;

  PickedLogo? get picked => _picked;

  void prefill(Business business) {
    if (_seed != null) return;
    _seed = business;
    final values = {
      BizField.name: business.name,
      BizField.tin: business.registrationNumber,
      BizField.address: business.address,
      BizField.email: business.contactEmail,
      BizField.phone: business.contactPhone,
      BizField.momoCode: business.momoCode ?? '',
      BizField.momoName: business.momoName ?? '',
    };
    for (final f in BizField.values) {
      _initial[f] = values[f]!;
      text[f]!
        ..text = values[f]!
        ..addListener(notifyListeners);
    }
    currencyId = business.currency.id;
    _initialCutoff = normalizeCutoffTime(business.cutoffTime) ?? hourLabel(0);
    cutoff = _initialCutoff;
    // A deleted category still has its id but no name: the profile reads
    // None, so the form starts on None and doesn't resend the dead id.
    final credit = business.creditCategoryId;
    _initialCredit = credit != null && credit.isNotEmpty
        ? (business.creditCategoryName == null ? null : credit)
        : null;
    creditCategoryId = _initialCredit;
    notifyListeners();
  }

  String value(BizField f) => text[f]!.text;

  void setCurrency(String id) {
    currencyId = id;
    notifyListeners();
  }

  void setCutoff(String time) {
    cutoff = time;
    notifyListeners();
  }

  void setCreditCategory(String? id) {
    creditCategoryId = id;
    notifyListeners();
  }

  void pickLogo(PickedLogo logo) {
    _picked = logo;
    uploadedLogo = null;
    notifyListeners();
  }

  bool get dirty {
    final seed = _seed;
    if (seed == null) return false;
    return BizField.values.any((f) => value(f) != _initial[f]) ||
        currencyId != seed.currency.id ||
        cutoff != _initialCutoff ||
        creditCategoryId != _initialCredit ||
        _picked != null;
  }

  Map<BizField, String> errors(AppLocalizations l10n) {
    final errors = <BizField, String>{};
    if (value(BizField.name).trim().length < 3) {
      errors[BizField.name] = l10n.admBizErrName;
    }
    if (value(BizField.tin).trim().length < 3) {
      errors[BizField.tin] = l10n.admBizErrTin;
    }
    if (value(BizField.address).trim().length < 3) {
      errors[BizField.address] = l10n.admBizErrAddress;
    }
    if (!_email.hasMatch(value(BizField.email).trim())) {
      errors[BizField.email] = l10n.admBizErrEmail;
    }
    if (value(BizField.phone).replaceAll(RegExp(r'\D'), '').length < 7) {
      errors[BizField.phone] = l10n.admBizErrPhone;
    }
    if (value(BizField.momoCode).trim().isEmpty) {
      errors[BizField.momoCode] = l10n.admBizErrMomoCode;
    }
    if (value(BizField.momoName).trim().isEmpty) {
      errors[BizField.momoName] = l10n.admBizErrMomoName;
    }
    return errors;
  }

  /// The whole record for the PUT: the edits over the loaded business.
  BusinessUpdate body() {
    final seed = _seed!;
    return BusinessUpdate(
      name: value(BizField.name).trim(),
      registrationNumber: value(BizField.tin).trim(),
      address: value(BizField.address).trim(),
      contactEmail: value(BizField.email).trim(),
      contactPhone: value(BizField.phone).trim(),
      logo: uploadedLogo ?? seed.logo ?? '',
      momoCode: value(BizField.momoCode).trim(),
      momoName: value(BizField.momoName).trim(),
      currencyId: currencyId,
      cutoffTime: cutoff,
      creditCategoryId: creditCategoryId,
    );
  }

  @override
  void dispose() {
    for (final c in text.values) {
      c.dispose();
    }
    for (final n in focus.values) {
      n.dispose();
    }
    super.dispose();
  }
}
