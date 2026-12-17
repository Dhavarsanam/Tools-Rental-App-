import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/app_state.dart';
import '../widgets/fx.dart';
import 'owner_dashboard.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final u = app.user!;
    final tiles = <(IconData, String, String, VoidCallback)>[
      (
        Icons.storefront_rounded,
        'Owner dashboard',
        'Manage listings & rental requests',
        () => Navigator.push(context, slideRoute(const OwnerDashboard())),
      ),
      (
        Icons.storage_rounded,
        'Offline database',
        'Stored locally with SQLite',
        () => toast(
          context,
          'All data lives on this device',
          icon: Icons.storage_rounded,
          color: C.teal,
        ),
      ),
      (
        Icons.restart_alt_rounded,
        'Reset demo data',
        'Restore the sample catalogue',
        () async {
          final ok = await showDialog<bool>(
            context: context,
            builder: (c) => AlertDialog(
              backgroundColor: C.surface2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              title: const Text('Reset demo data?'),
              content: const Text(
                'This wipes all accounts, bookings and listings and restores the defaults.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(c, false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(c, true),
                  child: const Text('Reset', style: TextStyle(color: C.danger)),
                ),
              ],
            ),
          );
          if (ok == true) await app.resetDemo();
        },
      ),
      (Icons.logout_rounded, 'Sign out', 'See you soon', () => app.logout()),
    ];

    return SafeArea(
      bottom: false,
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 130),
        children: [
          Reveal(
            child: Column(
              children: [
                Tilt3D(
                  maxAngle: .4,
                  builder: (_, t) => Container(
                    width: 112,
                    height: 112,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const SweepGradient(
                        colors: [
                          C.accent,
                          C.accent2,
                          C.violet,
                          C.teal,
                          C.accent,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: C.accent2.withValues(alpha: .45),
                          blurRadius: 36,
                          offset: Offset(-t.dx * 10, 10),
                        ),
                      ],
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: C.bg,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        u.name.isEmpty ? '?' : u.name[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 46,
                          fontWeight: FontWeight.w900,
                          color: C.accent,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(u.name, style: T.h2),
                const SizedBox(height: 4),
                Text(u.email, style: T.small),
              ],
            ),
          ),
          const SizedBox(height: 26),
          Reveal(
            index: 1,
            child: Row(
              children: [
                _Stat(
                  'Rentals',
                  app.myBookings.length.toDouble(),
                  (v) => v.round().toString(),
                  Icons.receipt_long_rounded,
                  C.accent,
                ),
                const SizedBox(width: 12),
                _Stat(
                  'Saved',
                  app.favs.length.toDouble(),
                  (v) => v.round().toString(),
                  Icons.favorite_rounded,
                  C.danger,
                ),
                const SizedBox(width: 12),
                _Stat(
                  'Spent',
                  app.mySpent,
                  (v) => money(v.round()),
                  Icons.payments_rounded,
                  C.teal,
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Reveal(
            index: 2,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 10),
                    child: Text('APPEARANCE', style: T.label),
                  ),
                  ThemeSwitch(light: app.light, onChanged: app.setLight),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(bottom: 14),
            child: Text(
              'Tool photos: Wikimedia Commons contributors, CC licences.',
              textAlign: TextAlign.center,
              style: T.small,
            ),
          ),
          for (int i = 0; i < tiles.length; i++)
            Reveal(
              index: 2 + i,
              child: GestureDetector(
                onTap: tiles[i].$4,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Glass(
                    radius: 24,
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            gradient: i == 0 ? C.accentGradient : null,
                            color: i == 0 ? null : C.fg.withValues(alpha: .07),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            tiles[i].$1,
                            color: i == 0
                                ? const Color(0xFF1A1000)
                                : (i == 3 ? C.danger : Colors.white),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tiles[i].$2,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(tiles[i].$3, style: T.small),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded, color: C.muted),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final double value;
  final String Function(double) fmt;
  final IconData icon;
  final Color color;
  const _Stat(this.label, this.value, this.fmt, this.icon, this.color);
  @override
  Widget build(BuildContext context) => Expanded(
    child: Glass(
      radius: 24,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          CountUp(
            value: value,
            format: fmt,
            style: T.h3.copyWith(fontSize: 19),
          ),
          const SizedBox(height: 2),
          Text(label, style: T.small),
        ],
      ),
    ),
  );
}
