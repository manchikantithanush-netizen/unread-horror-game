import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';

/// The phone's photo library. Empty for now — no photos on this device.
class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.read<GameProvider>();
    final topInset = MediaQuery.of(context).padding.top;

    return Container(
      color: AppColors.black,
      child: Column(
        children: [
          SizedBox(height: topInset + 8),
          _navBar(game),
          const Expanded(child: _Empty()),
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
          Text('Photos',
              style: AppText.body(size: 17, weight: FontWeight.w600)),
          const Spacer(),
          const SizedBox(width: 24),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.photo_library_outlined,
              size: 64, color: Colors.white.withValues(alpha: 0.18)),
          const SizedBox(height: 16),
          Text('No Photos',
              style: AppText.body(
                  size: 20,
                  weight: FontWeight.w600,
                  color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          Text('Photos you take will appear here.',
              style:
                  AppText.body(size: 13.5, color: AppColors.textTertiary)),
        ],
      ),
    );
  }
}
