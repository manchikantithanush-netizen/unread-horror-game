import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';

/// The phone's Settings app: connectivity toggles that actually flip state,
/// an About page with the device's details, and a hidden easter egg behind
/// the software-version row.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

enum _Page { root, about, wallpaper }

class _SettingsScreenState extends State<SettingsScreen> {
  static const _accent = Color(0xFF2A8CFF);
  static const _accentLight = Color(0xFF7FD4FF);

  _Page _page = _Page.root;
  int _versionTaps = 0;
  bool _eggVisible = false;

  void _tapVersion() {
    setState(() {
      _versionTaps++;
      if (_versionTaps >= 7) {
        _eggVisible = true;
        _versionTaps = 0;
      }
    });
  }

  void _goRoot() => setState(() {
        _page = _Page.root;
        _versionTaps = 0;
      });

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final topInset = MediaQuery.of(context).padding.top;

    return Container(
      color: AppColors.black,
      child: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: topInset + 8),
              _navBar(game),
              Expanded(child: _body(game)),
            ],
          ),
          if (_versionTaps >= 3 && _versionTaps < 7) _tapHint(),
          if (_eggVisible) _egg(),
        ],
      ),
    );
  }

  Widget _body(GameProvider game) {
    switch (_page) {
      case _Page.root:
        return _root(game);
      case _Page.about:
        return _about(game);
      case _Page.wallpaper:
        return _wallpaper(game);
    }
  }

  // --- Chrome ---
  Widget _navBar(GameProvider game) {
    final atRoot = _page == _Page.root;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 16, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: atRoot ? game.goHome : _goRoot,
            icon: const Icon(Icons.arrow_back_ios_new,
                color: _accent, size: 20),
          ),
          Text(atRoot ? 'Home' : 'Settings',
              style: AppText.body(size: 15, color: _accent)),
          const Spacer(),
          const SizedBox(width: 24),
        ],
      ),
    );
  }

  // --- Root settings ---
  Widget _root(GameProvider game) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Text('Settings',
              style: AppText.body(size: 30, weight: FontWeight.w700)),
        ),
        _group([
          _switchRow(
            icon: Icons.airplanemode_active,
            iconColor: const Color(0xFFFF9F0A),
            title: 'Airplane Mode',
            value: game.airplaneMode,
            onChanged: game.setAirplaneMode,
          ),
          _switchRow(
            icon: Icons.wifi,
            iconColor: _accent,
            title: 'Wi-Fi',
            status: game.wifiOn ? GameProvider.wifiNetwork : 'Off',
            value: game.wifiOn,
            onChanged: game.setWifi,
          ),
          _switchRow(
            icon: Icons.bluetooth,
            iconColor: _accent,
            title: 'Bluetooth',
            status: game.bluetoothOn ? 'On' : 'Off',
            value: game.bluetoothOn,
            onChanged: game.setBluetooth,
            last: true,
          ),
        ]),
        const SizedBox(height: 26),
        _group([
          _switchRow(
            icon: Icons.volume_up,
            iconColor: const Color(0xFFFF453A),
            title: 'Sounds',
            value: game.soundsOn,
            onChanged: game.setSounds,
          ),
          _infoRow(
            icon: Icons.system_update,
            iconColor: const Color(0xFF30D158),
            title: 'Software Update',
            value: 'Up to Date',
            last: true,
          ),
        ]),
        const SizedBox(height: 26),
        _group([
          _navRow(
            icon: Icons.wallpaper,
            iconColor: const Color(0xFF5E5CE6),
            title: 'Wallpaper',
            trailing: game.wallpaper.name,
            onTap: () => setState(() => _page = _Page.wallpaper),
          ),
          _navRow(
            icon: Icons.info_outline,
            iconColor: const Color(0xFF8E8E93),
            title: 'About',
            onTap: () => setState(() => _page = _Page.about),
            last: true,
          ),
        ]),
      ],
    );
  }

  // --- Wallpaper picker ---
  Widget _wallpaper(GameProvider game) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text('Wallpaper',
              style: AppText.body(size: 30, weight: FontWeight.w700)),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text('Choose a background for your Home Screen.',
              style: AppText.body(
                  size: 13.5, color: AppColors.textSecondary)),
        ),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.62,
          children: [
            for (var i = 0; i < kWallpapers.length; i++)
              _wallpaperSwatch(game, i),
          ],
        ),
      ],
    );
  }

  Widget _wallpaperSwatch(GameProvider game, int i) {
    final wp = kWallpapers[i];
    final selected = game.wallpaperIndex == i;
    return GestureDetector(
      onTap: () => game.setWallpaper(i),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: wp.colors,
                ),
                border: Border.all(
                  color: selected ? _accentLight : Colors.white24,
                  width: selected ? 2.5 : 0.5,
                ),
              ),
              alignment: Alignment.bottomRight,
              padding: const EdgeInsets.all(8),
              child: selected
                  ? const Icon(Icons.check_circle,
                      color: _accentLight, size: 22)
                  : null,
            ),
          ),
          const SizedBox(height: 8),
          Text(wp.name,
              style: AppText.body(
                  size: 13,
                  weight: selected ? FontWeight.w700 : FontWeight.w400,
                  color: selected
                      ? AppColors.textPrimary
                      : AppColors.textSecondary)),
        ],
      ),
    );
  }

  // --- About page ---
  Widget _about(GameProvider game) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Center(
            child: Column(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [_accentLight, _accent],
                    ),
                  ),
                  child: Text('VX',
                      style: AppText.body(
                          size: 22, weight: FontWeight.w800, spacing: 0.5)),
                ),
                const SizedBox(height: 10),
                Text('Vanta X1',
                    style: AppText.body(size: 22, weight: FontWeight.w700)),
                Text('VoidOS 13',
                    style: AppText.body(
                        size: 13, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ),
        _group([
          _aboutRow('Name', 'Vanta X1'),
          _aboutRow(
            'Software Version',
            'VoidOS 13.0.4',
            onTap: _tapVersion,
            last: false,
          ),
          _aboutRow('Model Name', 'Vanta X1'),
          _aboutRow('Model Number', 'VX1-A1'),
          _aboutRow('Serial Number', 'VX1F2C9K7Q0R', last: true),
        ]),
        const SizedBox(height: 26),
        _group([
          _aboutRow('Capacity', '128 GB'),
          _aboutRow('Available', '41.2 GB', last: true),
        ]),
        const SizedBox(height: 26),
        _group([
          _aboutRow(
              'Wi-Fi Address', game.wifiOn ? '8C:2D:AA:4F:1B:90' : '—'),
          _aboutRow(
              'Bluetooth', game.bluetoothOn ? '8C:2D:AA:4F:1B:91' : '—'),
          _aboutRow('IMEI', '35 982107 446190 2', last: true),
        ]),
      ],
    );
  }

  // --- Building blocks ---
  Widget _group(List<Widget> rows) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        color: const Color(0xFF1C1C1E),
        child: Column(children: rows),
      ),
    );
  }

  Widget _iconTile(IconData icon, Color color) {
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Icon(icon, color: Colors.white, size: 19),
    );
  }

  Widget _rowFrame({
    required Widget child,
    required bool last,
    bool hasLeadingIcon = true,
    VoidCallback? onTap,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
            child: child,
          ),
        ),
        if (!last)
          Padding(
            padding: EdgeInsets.only(left: hasLeadingIcon ? 56.0 : 14.0),
            child: const Divider(
                height: 0.5, thickness: 0.5, color: AppColors.separator),
          ),
      ],
    );
  }

  Widget _switchRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? status,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool last = false,
  }) {
    return _rowFrame(
      last: last,
      child: Row(
        children: [
          _iconTile(icon, iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(title, style: AppText.body(size: 16)),
          ),
          if (status != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(status,
                  style: AppText.body(
                      size: 14, color: AppColors.textSecondary)),
            ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.green,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFF39393D),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }

  Widget _infoRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    bool last = false,
  }) {
    return _rowFrame(
      last: last,
      child: Row(
        children: [
          _iconTile(icon, iconColor),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: AppText.body(size: 16))),
          Text(value,
              style:
                  AppText.body(size: 14, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _navRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
    String? trailing,
    bool last = false,
  }) {
    return _rowFrame(
      last: last,
      onTap: onTap,
      child: Row(
        children: [
          _iconTile(icon, iconColor),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: AppText.body(size: 16))),
          if (trailing != null)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Text(trailing,
                  style: AppText.body(
                      size: 14, color: AppColors.textSecondary)),
            ),
          const Icon(Icons.chevron_right,
              color: AppColors.textTertiary, size: 22),
        ],
      ),
    );
  }

  Widget _aboutRow(String label, String value,
      {VoidCallback? onTap, bool last = false}) {
    return _rowFrame(
      last: last,
      hasLeadingIcon: false,
      onTap: onTap,
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppText.body(size: 16))),
          Text(value,
              style:
                  AppText.body(size: 15, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  // --- Easter egg ---
  Widget _tapHint() {
    final left = 7 - _versionTaps;
    return Positioned(
      bottom: 40,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Center(
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24, width: 0.5),
            ),
            child: Text(
              left == 1
                  ? '1 more tap…'
                  : '$left taps until something opens…',
              style: AppText.body(size: 13, color: Colors.white70),
            ),
          ),
        ).animate().fadeIn(duration: 150.ms),
      ),
    );
  }

  Widget _egg() {
    return Positioned.fill(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _eggVisible = false),
        child: Container(
          color: const Color(0xFF050507),
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Pulsing void "eye".
              SizedBox(
                width: 220,
                height: 220,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            Color(0x552A8CFF),
                            Color(0x000A0A0C),
                          ],
                        ),
                      ),
                    )
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .fadeIn(duration: 1800.ms, begin: 0.4),
                    const Icon(Icons.visibility,
                            size: 92, color: _accentLight)
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .scaleXY(
                            begin: 1, end: 1.08, duration: 1800.ms),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Text('V O I D O S',
                  style: AppText.body(
                      size: 13,
                      color: _accentLight,
                      spacing: 6,
                      weight: FontWeight.w600)),
              const SizedBox(height: 18),
              Text('you are not the first owner.',
                  textAlign: TextAlign.center,
                  style: AppText.body(
                      size: 16,
                      color: Colors.white,
                      weight: FontWeight.w500)),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 48),
                child: Text(
                  'this device remembers every number it has ever known.',
                  textAlign: TextAlign.center,
                  style: AppText.body(
                      size: 13.5,
                      height: 1.5,
                      color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 44),
              Text('tap anywhere to go back',
                  style: AppText.body(
                      size: 12, color: AppColors.textTertiary)),
            ],
          ),
        ).animate().fadeIn(duration: 600.ms),
      ),
    );
  }
}
