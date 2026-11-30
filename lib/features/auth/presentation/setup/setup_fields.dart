import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/features/auth/data/auth_models.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/auth_tokens.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/phone_rules.dart';

/// Text controllers and focus nodes for the business draft on screen.
class SetupFields {
  final name = TextEditingController();
  final tin = TextEditingController();
  final address = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final momoCode = TextEditingController();
  final momoName = TextEditingController();

  final nameFocus = FocusNode();
  final tinFocus = FocusNode();
  final addressFocus = FocusNode();
  final phoneFocus = FocusNode();
  final emailFocus = FocusNode();
  final momoCodeFocus = FocusNode();
  final momoNameFocus = FocusNode();

  late final List<FocusNode> focusNodes = [
    nameFocus,
    tinFocus,
    addressFocus,
    phoneFocus,
    emailFocus,
    momoCodeFocus,
    momoNameFocus,
  ];

  void syncFrom(BusinessDraft d) {
    _put(name, d.name);
    _put(tin, d.registrationNumber);
    _put(address, d.address);
    _put(phone, formatPhoneDigits(d.contactPhone));
    _put(email, d.contactEmail);
    _put(momoCode, d.momoCode);
    _put(momoName, d.momoName);
  }

  static void _put(TextEditingController controller, String value) {
    if (controller.text == value) return;
    controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  void dispose() {
    for (final c in [name, tin, address, phone, email, momoCode, momoName]) {
      c.dispose();
    }
    for (final f in focusNodes) {
      f.dispose();
    }
  }
}

class SetupGroupedField {
  const SetupGroupedField({
    required this.label,
    required this.controller,
    required this.focusNode,
    this.placeholder,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.tabularFigures = false,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final FocusNode focusNode;
  final String? placeholder;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final bool tabularFigures;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
}

/// Related fields in one card (the MoMo pair): 30% white, 1 pt #64748B
/// border and divider, no icons; the focused row's fill rises to 85%.
class SetupGroupedFields extends StatelessWidget {
  const SetupGroupedFields({super.key, required this.fields});

  final List<SetupGroupedField> fields;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AuthColors.fieldFill,
        borderRadius: BorderRadius.circular(16),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AuthColors.fieldBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < fields.length; i++) ...[
            if (i > 0)
              const ColoredBox(
                color: AuthColors.fieldBorder,
                child: SizedBox(height: 1),
              ),
            _GroupedRow(field: fields[i]),
          ],
        ],
      ),
    );
  }
}

class _GroupedRow extends StatefulWidget {
  const _GroupedRow({required this.field});

  final SetupGroupedField field;

  @override
  State<_GroupedRow> createState() => _GroupedRowState();
}

class _GroupedRowState extends State<_GroupedRow> {
  @override
  void initState() {
    super.initState();
    widget.field.focusNode.addListener(_rebuild);
    widget.field.controller.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(_GroupedRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.field.focusNode != widget.field.focusNode) {
      oldWidget.field.focusNode.removeListener(_rebuild);
      widget.field.focusNode.addListener(_rebuild);
    }
    if (oldWidget.field.controller != widget.field.controller) {
      oldWidget.field.controller.removeListener(_rebuild);
      widget.field.controller.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    widget.field.focusNode.removeListener(_rebuild);
    widget.field.controller.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.field;
    final focused = f.focusNode.hasFocus;
    final filled = f.controller.text.isNotEmpty;
    final floated = focused || filled;
    final large = MediaQuery.textScalerOf(context).scale(17) > 17 * 1.35;

    final input = TextField(
      controller: f.controller,
      focusNode: f.focusNode,
      keyboardType: f.keyboardType,
      textInputAction: f.textInputAction,
      inputFormatters: f.inputFormatters,
      textCapitalization: f.textCapitalization,
      style: AuthType.fieldValue.copyWith(
        fontFeatures: f.tabularFigures
            ? const [FontFeature.tabularFigures()]
            : null,
      ),
      cursorColor: AuthColors.primary,
      onChanged: f.onChanged,
      onSubmitted: f.onSubmitted,
      decoration: InputDecoration.collapsed(
        hintText: focused && !filled ? f.placeholder : null,
        hintStyle: AuthType.placeholder,
      ),
    );

    final label = ExcludeSemantics(
      child: AnimatedDefaultTextStyle(
        duration: AuthMotion.field,
        curve: UmoMotion.ease,
        style: floated || large
            ? AuthType.labelFloating
            : AuthType.labelResting,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        child: Text(f.label),
      ),
    );

    final body = large
        ? Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [label, input],
            ),
          )
        : SizedBox(
            height: 56,
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: AuthMotion.field,
                  curve: UmoMotion.ease,
                  left: 0,
                  right: 0,
                  top: floated ? 8 : 17,
                  child: label,
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 8,
                  height: 24,
                  child: input,
                ),
              ],
            ),
          );

    return MergeSemantics(
      child: Semantics(
        label: f.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: f.focusNode.requestFocus,
          child: AnimatedContainer(
            duration: AuthMotion.field,
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            color: focused ? AuthColors.fieldFillFocused : Colors.transparent,
            child: body,
          ),
        ),
      ),
    );
  }
}
