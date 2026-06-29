import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';

/// A month calendar built around the in-game date. No events for now.
class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final today = game.gameTime;
    final topInset = MediaQuery.of(context).padding.top;

    final firstOfMonth = DateTime(today.year, today.month, 1);
    final daysInMonth = DateTime(today.year, today.month + 1, 0).day;
    // Dart weekday: Mon=1..Sun=7. Grid starts on Sunday.
    final leadingBlanks = firstOfMonth.weekday % 7;

    return Container(
      color: AppColors.black,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: topInset + 8),
          _navBar(game),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 2),
            child: Text(
              DateFormat('MMMM').format(today),
              style: AppText.body(
                  size: 28, weight: FontWeight.w700, color: AppColors.green),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text(
              DateFormat('y').format(today),
              style: AppText.body(size: 14, color: AppColors.textSecondary),
            ),
          ),
          _weekdayHeader(),
          const Divider(height: 1, color: AppColors.separator),
          const SizedBox(height: 8),
          _grid(today, daysInMonth, leadingBlanks),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.separator),
          const Expanded(child: _NoEvents()),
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
          Text('Calendar',
              style: AppText.body(size: 17, weight: FontWeight.w600)),
          const Spacer(),
          const SizedBox(width: 24),
        ],
      ),
    );
  }

  Widget _weekdayHeader() {
    const labels = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Row(
        children: [
          for (final l in labels)
            Expanded(
              child: Center(
                child: Text(l,
                    style: AppText.body(
                        size: 12,
                        weight: FontWeight.w600,
                        color: AppColors.textSecondary)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _grid(DateTime today, int daysInMonth, int leadingBlanks) {
    final cells = <Widget>[];
    for (var i = 0; i < leadingBlanks; i++) {
      cells.add(const SizedBox.shrink());
    }
    for (var day = 1; day <= daysInMonth; day++) {
      final isToday = day == today.day;
      cells.add(
        Center(
          child: Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: isToday
                ? const BoxDecoration(
                    color: AppColors.green, shape: BoxShape.circle)
                : null,
            child: Text(
              '$day',
              style: AppText.body(
                size: 15,
                weight: isToday ? FontWeight.w700 : FontWeight.w400,
                color: isToday ? Colors.black : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: GridView.count(
        crossAxisCount: 7,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 6,
        children: cells,
      ),
    );
  }
}

class _NoEvents extends StatelessWidget {
  const _NoEvents();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text('No Events',
          style: AppText.body(
              size: 15, color: AppColors.textTertiary)),
    );
  }
}
