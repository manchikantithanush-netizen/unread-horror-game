import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';

/// Shown in place of a locked app (Photos, Notes, Calendar, Mail, Files)
/// until the player enters the device passcode. The passcode is leaked online
/// and can be found in the Browser.
class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final _controller = TextEditingController();
  bool _obscure = true;
  bool _error = false;
  bool _showHint = false;

  static const _names = {
    PhoneView.gallery: 'Photos',
    PhoneView.notes: 'Notes',
    PhoneView.calendar: 'Calendar',
    PhoneView.mail: 'Mail',
    PhoneView.files: 'Files',
  };

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(GameProvider game) {
    final ok = game.tryUnlockApps(_controller.text);
    if (!ok) {
      setState(() => _error = true);
      _controller.clear();
    }
    // On success the provider notifies and the real app renders in our place.
  }

  @override
  Widget build(BuildContext context) {
    final game = context.read<GameProvider>();
    final appName = _names[game.phoneView] ?? 'App';
    final topInset = MediaQuery.of(context).padding.top;

    return Container(
      color: AppColors.black,
      child: Column(
        children: [
          SizedBox(height: topInset + 8),
          // Nav bar — back to home.
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 16, 0),
            child: Row(
              children: [
                IconButton(
                  onPressed: game.goHome,
                  icon: const Icon(Icons.arrow_back_ios_new,
                      color: AppColors.blue, size: 20),
                ),
                Text('Home',
                    style: AppText.body(size: 15, color: AppColors.blue)),
                const Spacer(),
                const SizedBox(width: 24),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 36),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.06),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.10)),
                    ),
                    child: Icon(
                      _error ? Icons.lock_outline : Icons.lock,
                      color: _error
                          ? const Color(0xFFFF6B6B)
                          : AppColors.textSecondary,
                      size: 34,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('$appName is Locked',
                      style:
                          AppText.body(size: 20, weight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text(
                    'This device is protected. Enter the passcode to unlock.',
                    textAlign: TextAlign.center,
                    style: AppText.body(
                        size: 13.5,
                        height: 1.5,
                        color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 28),

                  // Passcode field.
                  _field(game),

                  SizedBox(
                    height: 24,
                    child: _error
                        ? Text('Incorrect passcode',
                                style: AppText.body(
                                    size: 13,
                                    color: const Color(0xFFFF6B6B)))
                            .animate()
                            .shake(hz: 4, offset: const Offset(2, 0))
                        : const SizedBox.shrink(),
                  ),

                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => _submit(game),
                      style: TextButton.styleFrom(
                        backgroundColor: AppColors.blue,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('Unlock',
                          style: AppText.body(
                              size: 16, weight: FontWeight.w600)),
                    ),
                  ),

                  const SizedBox(height: 18),
                  _hint(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(GameProvider game) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _error
              ? const Color(0x66FF6B6B)
              : Colors.white.withValues(alpha: 0.10),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              autofocus: true,
              obscureText: _obscure,
              cursorColor: AppColors.blue,
              onChanged: (_) {
                if (_error) setState(() => _error = false);
              },
              onSubmitted: (_) => _submit(game),
              style: AppText.body(size: 16, spacing: 1),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'Passcode',
                hintStyle:
                    AppText.body(size: 16, color: AppColors.textTertiary),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _obscure = !_obscure),
            child: Icon(
              _obscure ? Icons.visibility_off : Icons.visibility,
              color: AppColors.textSecondary,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _hint() {
    return Column(
      children: [
        GestureDetector(
          onTap: () => setState(() => _showHint = !_showHint),
          behavior: HitTestBehavior.opaque,
          child: Text(
            "Don't know the passcode?",
            style: AppText.body(
                size: 13,
                color: AppColors.blue,
                weight: FontWeight.w500),
          ),
        ),
        if (_showHint)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              'Passcodes for leaked phone models get posted online. Open the '
              'Browser and search — find this exact model and software version.',
              textAlign: TextAlign.center,
              style: AppText.body(
                  size: 12.5,
                  height: 1.5,
                  color: AppColors.textTertiary),
            ).animate().fadeIn(duration: 200.ms),
          ),
      ],
    );
  }
}
