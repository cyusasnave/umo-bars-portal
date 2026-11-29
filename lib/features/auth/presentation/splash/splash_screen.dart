import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:umo_bars_portal/core/session/session_controller.dart';
import 'package:umo_bars_portal/features/auth/presentation/widgets/brand_background.dart';

// Placeholder until the flow agent builds the animated splash. It holds the
// router on /splash for 1.1 s, then hands off.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _handOff;

  @override
  void initState() {
    super.initState();
    _handOff = Timer(
      const Duration(milliseconds: 1100),
      () => ref.read(sessionControllerProvider.notifier).markSplashDone(),
    );
  }

  @override
  void dispose() {
    _handOff?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: BrandBackground(
        tone: BrandTone.brand,
        child: Center(child: BrandMark()),
      ),
    );
  }
}
