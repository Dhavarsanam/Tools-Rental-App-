import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme.dart';
import '../data/app_state.dart';
import '../widgets/fx.dart';
import 'home_tab.dart';
import 'profile_tab.dart';
import 'rentals_tab.dart';
import 'saved_tab.dart';

class Shell extends StatelessWidget {
  const Shell({super.key});

  static const _items = [
    (Icons.home_rounded, Icons.home_outlined, 'Home'),
    (Icons.favorite_rounded, Icons.favorite_border_rounded, 'Saved'),
    (Icons.receipt_long_rounded, Icons.receipt_long_outlined, 'Rentals'),
    (Icons.person_rounded, Icons.person_outline_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Scaffold(
      extendBody: true,
      body: Aurora(
        child: Stack(
          children: [
            ValueListenableBuilder<int>(
              valueListenable: app.tab,
              builder: (_, i, __) => AnimatedSwitcher(
                duration: const Duration(milliseconds: 380),
                switchInCurve: Curves.easeOutCubic,
                transitionBuilder: (c, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, .03),
                      end: Offset.zero,
                    ).animate(a),
                    child: c,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey(i),
                  child: [
                    const HomeTab(),
                    const SavedTab(),
                    const RentalsTab(),
                    const ProfileTab(),
                  ][i],
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 18 + MediaQuery.of(context).padding.bottom * .5,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Glass(
                    radius: 32,
                    padding: const EdgeInsets.all(8),
                    opacity: .09,
                    child: ValueListenableBuilder<int>(
                      valueListenable: app.tab,
                      builder: (_, sel, __) => Row(
                        children: [
                          for (int i = 0; i < _items.length; i++)
                            Expanded(
                              flex: sel == i ? 21 : 10,
                              child: _NavItem(
                                selected: sel == i,
                                icon: sel == i ? _items[i].$1 : _items[i].$2,
                                label: _items[i].$3,
                                badge: i == 1 ? app.favs.length : 0,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  app.tab.value = i;
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String label;
  final int badge;
  final VoidCallback onTap;
  const _NavItem({
    required this.selected,
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutBack,
        height: 52,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(
          gradient: selected ? C.accentGradient : null,
          borderRadius: BorderRadius.circular(26),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: C.accent2.withValues(alpha: .4),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedScale(
                    scale: selected ? 1.1 : 1,
                    duration: const Duration(milliseconds: 300),
                    child: Icon(
                      icon,
                      size: 24,
                      color: selected ? const Color(0xFF1A1000) : C.fg3,
                    ),
                  ),
                  if (badge > 0 && !selected)
                    Positioned(
                      right: -6,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: C.danger,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$badge',
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              Flexible(
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 300),
                  child: selected
                      ? Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.clip,
                            style: const TextStyle(
                              color: Color(0xFF1A1000),
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
