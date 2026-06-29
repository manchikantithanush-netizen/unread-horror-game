import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';

/// The mail client. Inbox is empty for now.
class MailScreen extends StatelessWidget {
  const MailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.read<GameProvider>();
    final topInset = MediaQuery.of(context).padding.top;

    return Container(
      color: AppColors.black,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: topInset + 8),
          _navBar(game),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Text('Inbox',
                style: AppText.body(size: 30, weight: FontWeight.w700)),
          ),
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
          Text('Mailboxes',
              style: AppText.body(size: 15, color: AppColors.blue)),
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
          Icon(Icons.mail_outline,
              size: 64, color: Colors.white.withValues(alpha: 0.18)),
          const SizedBox(height: 16),
          Text('No Mail',
              style: AppText.body(
                  size: 20,
                  weight: FontWeight.w600,
                  color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          Text('You have no messages in your inbox.',
              style:
                  AppText.body(size: 13.5, color: AppColors.textTertiary)),
        ],
      ),
    );
  }
}
