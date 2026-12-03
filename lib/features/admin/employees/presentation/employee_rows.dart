import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/theme/motion.dart';
import 'package:umo_bars_portal/core/utils/initials.dart';
import 'package:umo_bars_portal/core/utils/phone.dart';
import 'package:umo_bars_portal/core/widgets/avatar.dart';
import 'package:umo_bars_portal/core/widgets/chips.dart';
import 'package:umo_bars_portal/core/widgets/record_row.dart';
import 'package:umo_bars_portal/features/admin/shared/data/admin_repository.dart';

/// The phone as the row and the sheet show it: a stored 10-digit number
/// grouped 4-3-3 ("0722 615 908"), anything else as stored.
String employeePhoneText(Employee employee) =>
    displayContactPhone(employee.phone);

/// Role names in API order joined ", ", or "No roles" (portal).
String employeeRolesText(AppLocalizations l10n, Employee employee) {
  final names = employee.roleNames.where((n) => n.isNotEmpty).toList();
  return names.isEmpty ? l10n.empRowNoRoles : names.join(', ');
}

/// The first letters of the first name and of the last name's first word
/// (Canvas 7 `.av`: 'Jean Baptiste' 'Niyonzima Habimana' → 'JN'); the full
/// name's rule when either part is missing.
String employeeInitials(Employee employee) {
  final first = employee.firstName.trim();
  final last = employee.lastName.trim();
  if (first.isEmpty || last.isEmpty) {
    return initialsOf(employee.name, lastWord: true);
  }
  return initialsOf(
    '$first ${last.split(RegExp(r'\s+')).first}',
    lastWord: true,
  );
}

/// "Active" / "Inactive", plus " · Locked" when locked.
String employeeStatusText(AppLocalizations l10n, Employee employee) {
  final status = employee.enabled
      ? l10n.empStatusActive
      : l10n.empStatusInactive;
  return employee.locked ? l10n.empStatusWithLocked(status) : status;
}

/// An employee in the Employees card (Canvas 7 `.orow`): 40 pt initials on
/// #EFF6FF, the wrapping full name, "phone · roles", then the Active or
/// Inactive chip and the red Locked chip (owner, 2/12, answer 4), and the
/// chevron. Read as "Jean Niyonzima, Cashier, Waiter, active[, locked]".
///
/// With [leaving] the row fades and its height closes in 250 ms (ease-in),
/// then [onLeft] runs; Reduce Motion skips the animation.
class EmployeeRow extends StatefulWidget {
  const EmployeeRow({
    super.key,
    required this.employee,
    required this.onTap,
    this.leaving = false,
    this.onLeft,
  });

  final Employee employee;
  final VoidCallback? onTap;
  final bool leaving;
  final VoidCallback? onLeft;

  @override
  State<EmployeeRow> createState() => _EmployeeRowState();
}

class _EmployeeRowState extends State<EmployeeRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _leave = AnimationController(
    vsync: this,
    duration: UmoMotion.close,
    value: 1,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _leave,
    curve: UmoMotion.easeIn.flipped,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeLeave();
  }

  @override
  void didUpdateWidget(EmployeeRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybeLeave();
  }

  void _maybeLeave() {
    if (!widget.leaving || _started) return;
    _started = true;
    if (UmoMotion.reduced(context)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _left());
      return;
    }
    _leave.reverse().whenComplete(_left);
  }

  void _left() {
    if (mounted) widget.onLeft?.call();
  }

  @override
  void dispose() {
    _leave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final employee = widget.employee;
    final name = employee.name;
    final roles = employeeRolesText(l10n, employee);
    final status = employee.enabled ? l10n.empA11yActive : l10n.empA11yInactive;
    final reduced = UmoMotion.reduced(context);

    Widget row = RecordRow(
      title: name,
      meta: l10n.empRowMeta(employeePhoneText(employee), roles),
      leading: InitialsAvatar(
        initials: employeeInitials(employee),
        size: 40,
        tone: AvatarTone.employee,
      ),
      chips: [
        StatusChip(
          label: employee.enabled
              ? l10n.empStatusActive
              : l10n.empStatusInactive,
          tone: employee.enabled ? ChipTone.success : ChipTone.pending,
        ),
        AnimatedSwitcher(
          duration: reduced ? Duration.zero : UmoMotion.select,
          child: employee.locked
              ? StatusChip(
                  key: const ValueKey('locked'),
                  label: l10n.empLocked,
                  icon: Symbols.lock_rounded,
                  tone: ChipTone.danger,
                )
              : const SizedBox.shrink(key: ValueKey('unlocked')),
        ),
      ],
      gap: 12,
      onTap: widget.onTap,
      semanticLabel: employee.locked
          ? l10n.empRowLockedA11y(name, roles, status)
          : l10n.empRowA11y(name, roles, status),
    );
    if (widget.leaving) {
      row = IgnorePointer(
        child: ExcludeSemantics(
          child: FadeTransition(
            opacity: _curve,
            child: SizeTransition(
              sizeFactor: _curve,
              alignment: Alignment.topCenter,
              child: row,
            ),
          ),
        ),
      );
    }
    return row;
  }
}
