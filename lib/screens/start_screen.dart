import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../services/save_service.dart';

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

enum _View { menu, saves }

class _StartScreenState extends State<StartScreen> {
  _View _view = _View.menu;
  bool _hasSaves = false;
  late Future<List<SaveMeta>> _savesFuture;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _savesFuture = SaveService.instance.listSaves();
    });
    _savesFuture.then((list) {
      if (mounted) setState(() => _hasSaves = list.isNotEmpty);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          radius: 1.0,
          colors: [Color(0xFF0F172A), Colors.black],
        ),
      ),
      child: SafeArea(
        child: _view == _View.menu ? _menu() : _saves(),
      ),
    );
  }

  // --- Main menu ---
  Widget _menu() {
    final game = context.read<GameProvider>();
    return Stack(
      children: [
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'UNREAD',
                style: GoogleFonts.robotoMono(
                  color: const Color(0xFFEF4444),
                  fontSize: 72,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -2,
                  shadows: [
                    const Shadow(color: Color(0x80DC2626), blurRadius: 20),
                  ],
                ),
              ).animate().fadeIn(duration: 1000.ms),
              const SizedBox(height: 12),
              Text(
                'MESSAGES FROM THE VOID',
                style: GoogleFonts.robotoMono(
                  color: const Color(0xFF94A3B8),
                  fontSize: 14,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 64),
              _button(
                icon: Icons.add,
                label: 'NEW GAME',
                onTap: () => game.newGame(),
                accent: const Color(0xFFEF4444),
              ),
              const SizedBox(height: 20),
              _button(
                icon: Icons.play_arrow,
                label: 'CONTINUE',
                onTap: _hasSaves
                    ? () => setState(() => _view = _View.saves)
                    : null,
                accent: const Color(0xFF38BDF8),
              ),
              const SizedBox(height: 20),
              _button(
                icon: Icons.power_settings_new,
                label: 'QUIT',
                onTap: () => SystemNavigator.pop(),
                accent: const Color(0xFF64748B),
              ),
            ],
          ),
        ),
        Positioned(
          bottom: 24,
          left: 0,
          right: 0,
          child: Text(
            'v1.0.0 // Ethan_Session',
            textAlign: TextAlign.center,
            style: GoogleFonts.robotoMono(
              color: const Color(0xFF3F3F46),
              fontSize: 11,
              letterSpacing: 3,
            ),
          ),
        ),
      ],
    );
  }

  // --- Continue / save list ---
  Widget _saves() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
          child: Row(
            children: [
              IconButton(
                onPressed: () => setState(() => _view = _View.menu),
                icon: const Icon(Icons.arrow_back, color: Color(0xFFCBD5E1)),
              ),
              Text(
                'CONTINUE',
                style: GoogleFonts.robotoMono(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<SaveMeta>>(
            future: _savesFuture,
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Center(
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Color(0xFF38BDF8)),
                );
              }
              final saves = snap.data!;
              if (saves.isEmpty) {
                return Center(
                  child: Text(
                    'No saved games',
                    style: GoogleFonts.robotoMono(
                        color: const Color(0xFF52525B), fontSize: 14),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: saves.length,
                itemBuilder: (context, i) => _saveCard(saves[i]),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _saveCard(SaveMeta s) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF17181C),
        border: Border.all(color: const Color(0xFF27272A)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => context.read<GameProvider>().continueGame(s.id),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.robotoMono(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${s.label}  ·  ${_ago(s.updatedAt)}',
                        style: GoogleFonts.robotoMono(
                          color: const Color(0xFF71717A),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _rename(s),
                  icon: const Icon(Icons.edit_outlined,
                      color: Color(0xFF94A3B8), size: 20),
                ),
                IconButton(
                  onPressed: () => _confirmDelete(s),
                  icon: const Icon(Icons.delete_outline,
                      color: Color(0xFFEF4444), size: 20),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _rename(SaveMeta s) async {
    final ctrl = TextEditingController(text: s.name);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF18181B),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: Text('Rename save',
            style: GoogleFonts.robotoMono(
                color: Colors.white, fontSize: 16)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          maxLength: 28,
          cursorColor: const Color(0xFF38BDF8),
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            counterText: '',
            enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF3F3F46))),
            focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF38BDF8))),
          ),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel',
                style: TextStyle(color: Color(0xFF94A3B8))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: const Text('Save',
                style: TextStyle(color: Color(0xFF38BDF8))),
          ),
        ],
      ),
    );
    if (name != null && mounted) {
      await context.read<GameProvider>().renameSave(s.id, name);
      _refresh();
    }
  }

  Future<void> _confirmDelete(SaveMeta s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF18181B),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: Text('Delete save?',
            style: GoogleFonts.robotoMono(
                color: Colors.white, fontSize: 16)),
        content: Text(
          'Permanently delete "${s.name}"? This cannot be undone.',
          style: GoogleFonts.robotoMono(
              color: const Color(0xFFA1A1AA), fontSize: 13, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(color: Color(0xFF94A3B8))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete',
                style: TextStyle(color: Color(0xFFEF4444))),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await context.read<GameProvider>().deleteSave(s.id);
      _refresh();
    }
  }

  String _ago(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${(diff.inDays / 7).floor()}w ago';
  }

  Widget _button({
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
    required Color accent,
  }) {
    final enabled = onTap != null;
    return SizedBox(
      width: 256,
      child: OutlinedButton.icon(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFCBD5E1),
          side: BorderSide(
              color: enabled
                  ? const Color(0xFF334155)
                  : const Color(0xFF1E293B)),
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        icon: Icon(icon,
            size: 20, color: enabled ? accent : const Color(0xFF334155)),
        label: Text(
          label,
          style: GoogleFonts.robotoMono(
            fontSize: 13,
            letterSpacing: 3,
            fontWeight: FontWeight.w600,
            color: enabled ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }
}
