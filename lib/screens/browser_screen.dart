import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../data/articles.dart';

class BrowserScreen extends StatefulWidget {
  const BrowserScreen({super.key});

  @override
  State<BrowserScreen> createState() => _BrowserScreenState();
}

class _BrowserScreenState extends State<BrowserScreen> {
  Article? _selected;
  String _query = '';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Article> get _filtered {
    if (_query.isEmpty) return articles;
    final q = _query.toLowerCase();
    return articles
        .where((a) =>
            a.title.toLowerCase().contains(q) ||
            a.summary.toLowerCase().contains(q))
        .toList();
  }

  void _back(GameProvider game) {
    if (_selected != null) {
      setState(() => _selected = null);
    } else {
      game.goHome();
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = context.read<GameProvider>();

    return Container(
      color: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            _addressBar(game),
            Expanded(
              child: _selected == null
                  ? _list()
                  : _detail(_selected!),
            ),
          ],
        ),
      ),
    );
  }

  Widget _addressBar(GameProvider game) {
    return Container(
      color: const Color(0xFFF4F4F5),
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => _back(game),
            icon: const Icon(Icons.arrow_back, color: Color(0xFF52525B)),
          ),
          Expanded(
            child: Container(
              height: 38,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFD4D4D8)),
                borderRadius: BorderRadius.circular(999),
              ),
              child: _selected == null
                  ? Row(
                      children: [
                        const Icon(Icons.search,
                            size: 18, color: Color(0xFFA1A1AA)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (v) => setState(() => _query = v),
                            decoration: const InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              hintText: 'Search or type URL',
                              hintStyle: TextStyle(
                                  color: Color(0xFFA1A1AA), fontSize: 14),
                            ),
                            style: const TextStyle(
                                color: Color(0xFF27272A), fontSize: 14),
                          ),
                        ),
                        if (_query.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            child: const Icon(Icons.close,
                                size: 18, color: Color(0xFFA1A1AA)),
                          ),
                      ],
                    )
                  : Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: Color(0xFF22C55E),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'ravencreekgazette.com/article/${_selected!.id}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Color(0xFF52525B), fontSize: 12),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.more_vert, color: Color(0xFF52525B)),
          const SizedBox(width: 4),
        ],
      ),
    );
  }

  Widget _list() {
    final list = _filtered;
    return ListView(
      key: const ValueKey('list'),
      padding: const EdgeInsets.all(16),
      children: [
        if (_query.isEmpty) ...[
          const Text(
            'Top Stories',
            style: TextStyle(
              color: Color(0xFF27272A),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Container(
              width: 48, height: 4, color: const Color(0xFF3B82F6)),
          const SizedBox(height: 16),
        ],
        if (list.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 60),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.search,
                      size: 48, color: Color(0x33A1A1AA)),
                  SizedBox(height: 8),
                  Text('No articles found',
                      style: TextStyle(color: Color(0xFFA1A1AA))),
                ],
              ),
            ),
          )
        else
          ...list.map((a) => _card(a)),
      ],
    );
  }

  Widget _card(Article a) {
    return GestureDetector(
      onTap: () => setState(() => _selected = a),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFF4F4F5)),
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(color: Color(0x0F000000), blurRadius: 6),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    a.source.toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFF2563EB),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                Text(a.date,
                    style: const TextStyle(
                        color: Color(0xFFA1A1AA), fontSize: 10)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              a.title,
              style: const TextStyle(
                color: Color(0xFF18181B),
                fontSize: 18,
                fontWeight: FontWeight.bold,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              a.summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Color(0xFF71717A), fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detail(Article a) {
    return ListView(
      key: ValueKey('detail-${a.id}'),
      children: [
        Container(
          color: const Color(0xFFFAFAFA),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    color: Colors.black,
                    child: Text(
                      a.source,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(a.date,
                      style: const TextStyle(
                          color: Color(0xFF71717A), fontSize: 12)),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                a.title,
                style: GoogleFonts.notoSerif(
                  color: const Color(0xFF18181B),
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: const Color(0xFFE4E4E7),
                    child: Text(
                      a.author.isNotEmpty ? a.author[0] : '?',
                      style: const TextStyle(
                          color: Color(0xFF71717A),
                          fontWeight: FontWeight.bold,
                          fontSize: 12),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.author,
                          style: const TextStyle(
                              color: Color(0xFF18181B),
                              fontWeight: FontWeight.bold,
                              fontSize: 12)),
                      const Text('Staff Writer',
                          style: TextStyle(
                              color: Color(0xFF71717A), fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.only(left: 16),
                decoration: const BoxDecoration(
                  border: Border(
                    left: BorderSide(color: Color(0xFFE4E4E7), width: 4),
                  ),
                ),
                child: Text(
                  a.summary,
                  style: GoogleFonts.notoSerif(
                    color: const Color(0xFF3F3F46),
                    fontSize: 17,
                    fontStyle: FontStyle.italic,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ...a.content.map((p) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      p,
                      style: GoogleFonts.notoSerif(
                        color: const Color(0xFF3F3F46),
                        fontSize: 16,
                        height: 1.6,
                      ),
                    ),
                  )),
              const SizedBox(height: 24),
              const Center(
                child: Text(
                  'END OF ARTICLE',
                  style: TextStyle(
                    color: Color(0xFFA1A1AA),
                    fontSize: 11,
                    letterSpacing: 3,
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(duration: 200.ms);
  }
}
