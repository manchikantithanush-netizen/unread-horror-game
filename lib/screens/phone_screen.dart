import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';

/// The phone's dialer. The opening objective lives here: punch in Mark's
/// number and save him as a contact.
class PhoneScreen extends StatefulWidget {
  const PhoneScreen({super.key});

  @override
  State<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<PhoneScreen> {
  String _digits = '';
  String? _error;
  bool _confirming = false;

  static const _keys = [
    ['1', ''],
    ['2', 'A B C'],
    ['3', 'D E F'],
    ['4', 'G H I'],
    ['5', 'J K L'],
    ['6', 'M N O'],
    ['7', 'P Q R S'],
    ['8', 'T U V'],
    ['9', 'W X Y Z'],
    ['*', ''],
    ['0', '+'],
    ['#', ''],
  ];

  void _press(String k) {
    if (_digits.length >= 14) return;
    HapticFeedback.lightImpact();
    setState(() {
      _digits += k;
      _error = null;
    });
  }

  void _backspace() {
    if (_digits.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() {
      _digits = _digits.substring(0, _digits.length - 1);
      _error = null;
    });
  }

  void _onAddNumber() {
    if (_digits == GameProvider.markNumberDigits) {
      setState(() => _confirming = true);
    } else {
      setState(() => _error = "That number isn't in your messages.");
    }
  }

  void _saveMark(GameProvider game) {
    game.addMarkContact();
  }

  String _format(String d) {
    if (d.isEmpty) return '';
    if (d.length <= 3) return d;
    if (d.length <= 6) return '(${d.substring(0, 3)}) ${d.substring(3)}';
    if (d.length <= 10) {
      return '(${d.substring(0, 3)}) ${d.substring(3, 6)}-${d.substring(6)}';
    }
    return d;
  }

  @override
  Widget build(BuildContext context) {
    final game = context.read<GameProvider>();
    final topInset = MediaQuery.of(context).padding.top;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Container(
      color: AppColors.black,
      child: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: topInset + 8),
              _navBar(game),
              const Spacer(flex: 2),

              // Dialed number.
              SizedBox(
                height: 56,
                child: Center(
                  child: Text(
                    _digits.isEmpty ? '' : _format(_digits),
                    style: AppText.body(
                      size: 34,
                      weight: FontWeight.w300,
                      spacing: 1,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 22,
                child: _error != null
                    ? Text(
                        _error!,
                        style: AppText.body(
                            size: 12.5, color: const Color(0xFFFF6B6B)),
                      ).animate().shake(hz: 4, offset: const Offset(2, 0))
                    : const SizedBox.shrink(),
              ),

              const Spacer(flex: 1),

              // Keypad.
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 36),
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 3,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 28,
                  childAspectRatio: 1,
                  children: [
                    for (final k in _keys) _key(k[0], k[1]),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Add Number action + backspace.
              SizedBox(
                height: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (_digits.isNotEmpty)
                      Center(
                        child: TextButton.icon(
                          onPressed: _onAddNumber,
                          icon: const Icon(Icons.person_add_alt_1,
                              color: AppColors.blue, size: 20),
                          label: Text(
                            'Add Number',
                            style: AppText.body(
                                size: 16,
                                color: AppColors.blue,
                                weight: FontWeight.w500),
                          ),
                        ),
                      ),
                    if (_digits.isNotEmpty)
                      Positioned(
                        right: 40,
                        child: GestureDetector(
                          onTap: _backspace,
                          behavior: HitTestBehavior.opaque,
                          child: const Icon(Icons.backspace_outlined,
                              color: AppColors.textSecondary, size: 24),
                        ),
                      ),
                  ],
                ),
              ),

              SizedBox(height: 12 + bottomInset),
            ],
          ),

          if (_confirming) _confirmSheet(game),
        ],
      ),
    );
  }

  Widget _navBar(GameProvider game) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 16, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: game.goHome,
            icon: const Icon(Icons.arrow_back_ios_new,
                color: AppColors.blue, size: 20),
          ),
          Text('Phone',
              style: AppText.body(size: 17, weight: FontWeight.w600)),
          const Spacer(),
          const SizedBox(width: 24),
        ],
      ),
    );
  }

  Widget _key(String digit, String letters) {
    return GestureDetector(
      onTap: () => _press(digit),
      behavior: HitTestBehavior.opaque,
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.07),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                digit,
                style: AppText.body(
                    size: 32, weight: FontWeight.w400, height: 1.0),
              ),
              if (letters.isNotEmpty)
                Text(
                  letters,
                  style: AppText.body(
                      size: 9, color: AppColors.textSecondary, spacing: 1.2),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _confirmSheet(GameProvider game) {
    return Positioned.fill(
      child: GestureDetector(
        onTap: () => setState(() => _confirming = false),
        child: Container(
          color: Colors.black.withValues(alpha: 0.6),
          alignment: Alignment.center,
          child: GestureDetector(
            onTap: () {},
            child: Container(
              width: 300,
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 16),
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E),
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF2563EB),
                    ),
                    child: Text('M',
                        style:
                            AppText.body(size: 26, weight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 14),
                  Text('New Contact',
                      style: AppText.body(
                          size: 12,
                          color: AppColors.textSecondary,
                          spacing: 0.5)),
                  const SizedBox(height: 4),
                  Text('Mark',
                      style:
                          AppText.body(size: 20, weight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(GameProvider.markNumberFormatted,
                      style: AppText.body(
                          size: 14, color: AppColors.textSecondary)),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () =>
                              setState(() => _confirming = false),
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.white.withValues(alpha: 0.06),
                            padding:
                                const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text('Cancel',
                              style: AppText.body(
                                  size: 15, color: AppColors.textSecondary)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextButton(
                          onPressed: () => _saveMark(game),
                          style: TextButton.styleFrom(
                            backgroundColor: AppColors.blue,
                            padding:
                                const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text('Add',
                              style: AppText.body(
                                  size: 15, weight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ).animate().fadeIn(duration: 180.ms),
    );
  }
}
