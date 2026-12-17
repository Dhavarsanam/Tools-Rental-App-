import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/app_state.dart';
import '../widgets/fx.dart';
import '../widgets/tool_card.dart';

class SavedTab extends StatelessWidget {
  const SavedTab({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final saved = app.tools.where((t) => app.favs.contains(t.id)).toList();
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
            sliver: SliverToBoxAdapter(
              child: Reveal(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('YOUR WISHLIST', style: T.label),
                    const SizedBox(height: 6),
                    Text('Saved tools', style: T.h1.copyWith(fontSize: 34)),
                  ],
                ),
              ),
            ),
          ),
          if (saved.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 120),
                child: Reveal(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Floating(
                        child: Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: C.danger.withValues(alpha: .12),
                            border: Border.all(
                              color: C.danger.withValues(alpha: .3),
                            ),
                          ),
                          child: const Icon(
                            Icons.favorite_border_rounded,
                            size: 50,
                            color: C.danger,
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text('Nothing saved yet', style: T.h2),
                      const SizedBox(height: 8),
                      Text(
                        'Tap the heart on any tool to keep it here.',
                        style: T.body,
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        width: 220,
                        child: GradButton(
                          label: 'Browse tools',
                          icon: Icons.explore_rounded,
                          onTap: () => app.tab.value = 0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 130),
              sliver: SliverLayoutBuilder(
                builder: (context, c) => SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: (c.crossAxisExtent / 200).floor().clamp(
                      2,
                      5,
                    ),
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: .74,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) =>
                        Reveal(index: i % 6, child: ToolCard(saved[i])),
                    childCount: saved.length,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
