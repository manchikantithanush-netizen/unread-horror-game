import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/auto_save_indicator.dart';

/// Auto-dismissing warning that teaches the player to recognize the save glyph.
class StartupWarningScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const StartupWarningScreen({super.key, required this.onComplete});

  @override
  State<StartupWarningScreen> createState() => _StartupWarningScreenState();
}

class _StartupWarningScreenState extends State<StartupWarningScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 5), widget.onComplete);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'SYSTEM MESSAGE',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                letterSpacing: 4,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Container(height: 1, width: 48, color: Colors.white24),
            const SizedBox(height: 36),
            const Text(
              'This narrative experience features an automated save system.\n\n'
              'Do not turn off your device when you see this signal:',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFFA1A1AA),
                height: 1.6,
                fontWeight: FontWeight.w300,
              ),
            ),
            const SizedBox(height: 40),
            const AutoSaveIndicator(large: true),
          ],
        ),
      ),
    );
  }
}
