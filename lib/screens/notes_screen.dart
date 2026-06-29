import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';

/// A note left on the device.
class _Note {
  final String title;
  final String date;
  final String body;
  const _Note(this.title, this.date, this.body);

  String get preview => body.split('\n').firstWhere(
        (l) => l.trim().isNotEmpty,
        orElse: () => '',
      );
}

/// The Notes app. The notes already on the phone are remnants from whoever
/// owned it before — they quietly sketch out someone who worked the grounds
/// of a park (gates, trails, the lot, the water). Never named.
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  static const _accent = Color(0xFFFFC93C);

  static const _notes = <_Note>[
    _Note(
      'Groceries',
      'Oct 14',
      'milk\ncoffee\ntrash bags\nAA batteries (for the radio)\nbandaids',
    ),
    _Note(
      'Shift swap',
      'Oct 11',
      'Covering Danny’s gate Sat, he takes my Sunday rounds.\n\n'
          'Lock the east lot by 9.\n'
          'Trail 3 still closed past the footbridge — keep the tape up.\n'
          'Tell maintenance the lamp by the boathouse is out AGAIN.',
    ),
    _Note(
      'To do',
      'Oct 9',
      'Drop the master keys back at the booth.\n'
          'Logbook entries due Friday.\n'
          'Order more "Area Closed" signs.\n'
          'Lost & found is overflowing — two jackets, a single shoe, '
          'somebody’s phone.',
    ),
    _Note(
      'wifi',
      'Sep 28',
      'Staff network: GATEHOUSE_5\npw: northgate2019\n\n'
          '(reception still dead down by the water)',
    ),
    _Note(
      '',
      'Sep 22',
      'nobody comes once the leaves turn.\n\n'
          'did the last loop at dusk, lot was empty again. '
          'felt like something standing in the tree line by the water. '
          'stood there a while.\n\n'
          'probably just deer.',
    ),
  ];

  _Note? _open;

  @override
  Widget build(BuildContext context) {
    final game = context.read<GameProvider>();
    final topInset = MediaQuery.of(context).padding.top;

    return Container(
      color: const Color(0xFF1C1C1E),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: topInset + 8),
          _navBar(game),
          Expanded(child: _open == null ? _list() : _detail(_open!)),
        ],
      ),
    );
  }

  Widget _navBar(GameProvider game) {
    final inList = _open == null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 16, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: inList
                ? game.goHome
                : () => setState(() => _open = null),
            icon: const Icon(Icons.arrow_back_ios_new,
                color: _accent, size: 20),
          ),
          Text(inList ? 'Notes' : 'Notes',
              style: AppText.body(size: 15, color: _accent)),
          const Spacer(),
          const SizedBox(width: 24),
        ],
      ),
    );
  }

  Widget _list() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text('Notes',
              style: AppText.body(size: 30, weight: FontWeight.w700)),
        ),
        for (var i = 0; i < _notes.length; i++) _card(_notes[i], i),
      ],
    );
  }

  Widget _card(_Note n, int i) {
    return GestureDetector(
      onTap: () => setState(() => _open = n),
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2C),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              n.title.isEmpty ? 'New Note' : n.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(size: 16, weight: FontWeight.w600),
            ),
            const SizedBox(height: 3),
            Row(
              children: [
                Text(n.date,
                    style: AppText.body(
                        size: 12.5, color: AppColors.textSecondary)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    n.preview,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(
                        size: 12.5, color: AppColors.textTertiary),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _detail(_Note n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Text(n.date,
                style: AppText.body(
                    size: 12, color: AppColors.textSecondary)),
          ),
          const SizedBox(height: 14),
          if (n.title.isNotEmpty) ...[
            Text(n.title,
                style: AppText.body(size: 22, weight: FontWeight.w700)),
            const SizedBox(height: 12),
          ],
          Text(
            n.body,
            style: AppText.body(
                size: 16, height: 1.5, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
