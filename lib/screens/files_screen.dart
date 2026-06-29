import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';

enum _Kind { folder, text, image, pdf, audio }

class _FsNode {
  final String name;
  final _Kind kind;
  final List<_FsNode> children;
  final String body;
  final String size;
  final String date;

  const _FsNode({
    required this.name,
    required this.kind,
    this.children = const [],
    this.body = '',
    this.size = '',
    this.date = '',
  });
}

/// The phone's file browser. The files left on it belong to the previous
/// owner — work documents from the grounds, plus a couple of things that
/// shouldn't be there. The park is never named.
const List<_FsNode> _root = [
  _FsNode(
    name: 'Documents',
    kind: _Kind.folder,
    children: [
      _FsNode(
        name: 'staff_induction.txt',
        kind: _Kind.text,
        size: '4 KB',
        date: '28 Sep',
        body: 'GROUNDS & GATES — STAFF INDUCTION\n\n'
            'Gate codes\n'
            '  Main gate:  4471\n'
            '  East lot:   1190\n'
            '  Boathouse:  0205\n\n'
            'Radio: channel 3. Keep it on you after dark.\n'
            'Log the last patrol at the booth before the gates lock at 21:00.\n\n'
            'Visitors are NOT permitted past the tape on the lower trail.',
      ),
      _FsNode(
        name: 'incident_2210.txt',
        kind: _Kind.text,
        size: '2 KB',
        date: '22 Oct',
        body: 'INCIDENT LOG — 22 Oct\n\n'
            'Visitor reported a figure standing in the water past the '
            'boathouse after closing.\n\n'
            'Walked the shoreline twice. Nothing there. No one had signed '
            'out at the booth.\n\n'
            'Same spot as the report on the 9th. Recommending the lower '
            'trail stays closed through winter.',
      ),
      _FsNode(
        name: 'shift_rota.pdf',
        kind: _Kind.pdf,
        size: '318 KB',
        date: '11 Oct',
      ),
    ],
  ),
  _FsNode(
    name: 'Downloads',
    kind: _Kind.folder,
    children: [
      _FsNode(
        name: 'trail_map.pdf',
        kind: _Kind.pdf,
        size: '1.4 MB',
        date: '2 Oct',
      ),
      _FsNode(
        name: 'IMG_0001.HEIC',
        kind: _Kind.image,
        size: '2.1 MB',
        date: '14 Oct',
      ),
      _FsNode(
        name: 'readme.txt',
        kind: _Kind.text,
        size: '1 KB',
        date: '30 Oct',
        body: 'if you\'re reading this, you bought this phone secondhand — '
            'the way i told them not to sell it.\n\n'
            'don\'t text the old numbers.\n\n'
            'they still reply.',
      ),
    ],
  ),
  _FsNode(
    name: 'scan_0432.jpg',
    kind: _Kind.image,
    size: '882 KB',
    date: '19 Oct',
  ),
  _FsNode(
    name: 'vm_dusk.m4a',
    kind: _Kind.audio,
    size: '640 KB',
    date: '22 Oct',
  ),
];

class FilesScreen extends StatefulWidget {
  const FilesScreen({super.key});

  @override
  State<FilesScreen> createState() => _FilesScreenState();
}

class _FilesScreenState extends State<FilesScreen> {
  static const _accent = Color(0xFF38BDF8);

  final List<_FsNode> _path = []; // folders descended into
  _FsNode? _openFile;

  List<_FsNode> get _current =>
      _path.isEmpty ? _root : _path.last.children;

  String get _title => _openFile != null
      ? _openFile!.name
      : (_path.isEmpty ? 'Files' : _path.last.name);

  String get _backLabel {
    if (_openFile != null) return _path.isEmpty ? 'Files' : _path.last.name;
    if (_path.isNotEmpty) {
      return _path.length == 1 ? 'Files' : _path[_path.length - 2].name;
    }
    return 'Home';
  }

  void _back(GameProvider game) {
    if (_openFile != null) {
      setState(() => _openFile = null);
    } else if (_path.isNotEmpty) {
      setState(() => _path.removeLast());
    } else {
      game.goHome();
    }
  }

  void _tap(_FsNode node) {
    setState(() {
      if (node.kind == _Kind.folder) {
        _path.add(node);
      } else {
        _openFile = node;
      }
    });
  }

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
          Expanded(
            child: _openFile != null ? _viewer(_openFile!) : _list(),
          ),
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
            onPressed: () => _back(game),
            icon: const Icon(Icons.arrow_back_ios_new,
                color: _accent, size: 20),
          ),
          Flexible(
            child: Text(_backLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(size: 15, color: _accent)),
          ),
          const Spacer(),
          const SizedBox(width: 24),
        ],
      ),
    );
  }

  // --- Listing ---
  Widget _list() {
    final items = _current;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(_title,
              style: AppText.body(size: 30, weight: FontWeight.w700)),
        ),
        for (final n in items) _row(n),
      ],
    );
  }

  Widget _row(_FsNode n) {
    final isFolder = n.kind == _Kind.folder;
    final subtitle = isFolder
        ? '${n.children.length} item${n.children.length == 1 ? '' : 's'}'
        : '${n.size}  ·  ${n.date}';

    return GestureDetector(
      onTap: () => _tap(n),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            Icon(_iconFor(n.kind), color: _colorFor(n.kind), size: 30),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(n.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(size: 16)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: AppText.body(
                          size: 12.5, color: AppColors.textSecondary)),
                ],
              ),
            ),
            if (isFolder)
              const Icon(Icons.chevron_right,
                  color: AppColors.textTertiary, size: 22),
          ],
        ),
      ),
    );
  }

  // --- File viewers ---
  Widget _viewer(_FsNode f) {
    if (f.kind == _Kind.text) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF111114),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.separator),
          ),
          child: Text(
            f.body,
            style: AppText.body(
                size: 14.5, height: 1.55, color: AppColors.textPrimary),
          ),
        ),
      );
    }

    // Non-previewable types (image / pdf / audio).
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_iconFor(f.kind),
                size: 78, color: _colorFor(f.kind).withValues(alpha: 0.85)),
            const SizedBox(height: 18),
            Text(f.name,
                textAlign: TextAlign.center,
                style: AppText.body(size: 17, weight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text('${f.size}  ·  ${f.date}',
                style: AppText.body(
                    size: 13, color: AppColors.textSecondary)),
            const SizedBox(height: 22),
            if (f.kind == _Kind.audio)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.play_arrow,
                        color: AppColors.textTertiary, size: 22),
                    const SizedBox(width: 8),
                    Text('0:00 / 0:14',
                        style: AppText.body(
                            size: 13, color: AppColors.textTertiary)),
                  ],
                ),
              )
            else
              Text('Preview not available',
                  style: AppText.body(
                      size: 13.5, color: AppColors.textTertiary)),
          ],
        ),
      ),
    );
  }

  IconData _iconFor(_Kind k) {
    switch (k) {
      case _Kind.folder:
        return Icons.folder;
      case _Kind.text:
        return Icons.description;
      case _Kind.image:
        return Icons.image;
      case _Kind.pdf:
        return Icons.picture_as_pdf;
      case _Kind.audio:
        return Icons.audiotrack;
    }
  }

  Color _colorFor(_Kind k) {
    switch (k) {
      case _Kind.folder:
        return _accent;
      case _Kind.text:
        return const Color(0xFF9CA3AF);
      case _Kind.image:
        return const Color(0xFFEC4899);
      case _Kind.pdf:
        return const Color(0xFFEF4444);
      case _Kind.audio:
        return const Color(0xFFA78BFA);
    }
  }
}
