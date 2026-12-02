import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/l10n/l10n.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/core/theme/type.dart';
import 'package:umo_bars_portal/core/widgets/whole_words_text.dart';
import 'package:umo_bars_portal/core/utils/greeting.dart';

/// "Good evening, **Aimable**": the page's header, centred, the first name
/// in 600. Follows the phone's clock across 12:00, 18:00 and midnight.
class GreetingBlock extends ConsumerStatefulWidget {
  const GreetingBlock({super.key});

  @override
  ConsumerState<GreetingBlock> createState() => _GreetingBlockState();
}

class _GreetingBlockState extends ConsumerState<GreetingBlock> {
  Timer? _next;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  /// Rebuilds at the next boundary where the greeting can change.
  void _schedule() {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    final boundary = [
      day.add(const Duration(hours: 12)),
      day.add(const Duration(hours: 18)),
      DateTime(now.year, now.month, now.day + 1),
    ].firstWhere((t) => t.isAfter(now));
    _next = Timer(boundary.difference(now) + const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() {});
      _schedule();
    });
  }

  @override
  void dispose() {
    _next?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final firstName = ref.watch(
      sessionControllerProvider.select((s) {
        final fromUser = s.user?.displayName.trim() ?? '';
        final full = fromUser.isNotEmpty
            ? fromUser
            : (s.profile?.fullName?.trim() ?? '');
        return full.split(RegExp(r'\s+')).first;
      }),
    );
    final line = greetingLine(context.l10n, DateTime.now(), firstName);
    final name = line.name;
    final at = name == null ? -1 : line.text.lastIndexOf(name);
    final style = UmoType.greeting;
    return Semantics(
      container: true,
      header: true,
      child: WholeWordsText.rich(
        at < 0
            ? TextSpan(text: line.text)
            : TextSpan(
                children: [
                  TextSpan(text: line.text.substring(0, at)),
                  TextSpan(
                    text: name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: line.text.substring(at + name!.length)),
                ],
              ),
        text: line.text,
        style: style,
        measureStyle: const TextStyle(fontWeight: FontWeight.w600),
        textAlign: TextAlign.center,
      ),
    );
  }
}
