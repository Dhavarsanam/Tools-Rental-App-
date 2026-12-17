import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/app_state.dart';
import '../models/models.dart';
import '../widgets/fx.dart';
import '../widgets/tool_card.dart';
import '../widgets/tool_visual.dart';
import 'tool_detail.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String _cat = 'All';
  String _q = '';
  final _pc = PageController(viewportFraction: .72);

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final all = app.tools;
    final filtered = all.where((t) {
      final okCat = _cat == 'All' || t.category == _cat;
      final q = _q.trim().toLowerCase();
      final okQ =
          q.isEmpty ||
          t.name.toLowerCase().contains(q) ||
          t.brand.toLowerCase().contains(q) ||
          t.category.toLowerCase().contains(q);
      return okCat && okQ;
    }).toList();
    final featured = ([
      ...all,
    ]..sort((a, b) => b.rating.compareTo(a.rating))).take(5).toList();
    final first = (app.user?.name ?? 'there').split(' ').first;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Reveal(
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: C.accentGradient,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            first.isEmpty ? '?' : first[0].toUpperCase(),
                            style: const TextStyle(
                              color: Color(0xFF1A1000),
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('GOOD TO SEE YOU', style: T.label),
                              const SizedBox(height: 2),
                              Text(
                                'Hi, $first 👋',
                                style: T.h3.copyWith(fontSize: 20),
                              ),
                            ],
                          ),
                        ),
                        CircleBtn(
                          icon: app.light
                              ? Icons.dark_mode_rounded
                              : Icons.light_mode_rounded,
                          onTap: () => app.setLight(!app.light),
                        ),
                        const SizedBox(width: 10),
                        CircleBtn(
                          icon: Icons.notifications_none_rounded,
                          onTap: () => toast(
                            context,
                            'You\'re all caught up',
                            icon: Icons.notifications_active_rounded,
                            color: C.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  Reveal(
                    index: 1,
                    child: Text.rich(
                      TextSpan(
                        style: T.h1.copyWith(fontSize: 34),
                        children: const [
                          TextSpan(text: 'Find the right\n'),
                          TextSpan(
                            text: 'tool',
                            style: TextStyle(color: C.accent),
                          ),
                          TextSpan(text: ' for the job'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Reveal(
                    index: 2,
                    child: Glass(
                      radius: 22,
                      padding: EdgeInsets.zero,
                      child: TextField(
                        onChanged: (v) => setState(() => _q = v),
                        decoration: InputDecoration(
                          hintText: 'Search drills, mowers, saws…',
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: C.muted,
                          ),
                          suffixIcon: _q.isEmpty
                              ? const Icon(Icons.tune_rounded, color: C.accent)
                              : null,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Reveal(
              index: 3,
              child: SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    for (final c in ['All', ...categories])
                      _CatChip(c, _cat == c, () => setState(() => _cat = c)),
                  ],
                ),
              ),
            ),
          ),
          if (_q.isEmpty && _cat == 'All') ...[
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(22, 26, 22, 4),
              sliver: SliverToBoxAdapter(child: SectionHeader('Top rated')),
            ),
            SliverToBoxAdapter(
              child: Reveal(
                index: 4,
                child: SizedBox(
                  height: 340,
                  child: PageView.builder(
                    controller: _pc,
                    clipBehavior: Clip.none,
                    itemCount: featured.length,
                    itemBuilder: (context, i) => AnimatedBuilder(
                      animation: _pc,
                      builder: (context, _) {
                        double page = i.toDouble();
                        if (_pc.hasClients && _pc.position.haveDimensions)
                          page = _pc.page ?? 0;
                        final d = (page - i).clamp(-1.0, 1.0);
                        return Transform(
                          alignment: d > 0
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, .0016)
                            ..rotateY(d * .55)
                            ..scaleByDouble(
                              1 - d.abs() * .1,
                              1 - d.abs() * .1,
                              1,
                              1,
                            ),
                          child: _FeaturedCard(featured[i], parallax: d),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 14),
            sliver: SliverToBoxAdapter(
              child: SectionHeader(
                _q.isEmpty && _cat == 'All'
                    ? 'Popular near you'
                    : '${filtered.length} result${filtered.length == 1 ? '' : 's'}',
              ),
            ),
          ),
          if (filtered.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Column(
                  children: [
                    Icon(Icons.search_off_rounded, size: 64, color: C.muted),
                    SizedBox(height: 12),
                    Text('No tools match your search', style: T.body),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 130),
              sliver: SliverLayoutBuilder(
                builder: (context, c) {
                  final cols = (c.crossAxisExtent / 200).floor().clamp(2, 5);
                  return SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: .74,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, i) =>
                          Reveal(index: i % 6, child: ToolCard(filtered[i])),
                      childCount: filtered.length,
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _CatChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _CatChip(this.label, this.selected, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          gradient: selected ? C.accentGradient : null,
          color: selected ? null : C.fg.withValues(alpha: .06),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: selected ? Colors.transparent : C.line),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: C.accent2.withValues(alpha: .35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Icon(
              categoryIcons[label] ?? Icons.build_rounded,
              size: 18,
              color: selected ? const Color(0xFF1A1000) : C.fg2,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: selected ? const Color(0xFF1A1000) : C.fg2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  final Tool tool;
  final double parallax;
  const _FeaturedCard(this.tool, {required this.parallax});

  @override
  Widget build(BuildContext context) {
    final p = palettes[tool.palette % palettes.length];
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        slideRoute(ToolDetailScreen(toolId: tool.id!)),
      ),
      child: Container(
        margin: const EdgeInsets.fromLTRB(8, 16, 8, 24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(34),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [p[1], p[2]],
          ),
          boxShadow: [
            BoxShadow(
              color: p[1].withValues(alpha: .45),
              blurRadius: 34,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(34),
          child: Stack(
            children: [
              Positioned(
                right: -50 + parallax * 40,
                top: -50,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: .10),
                  ),
                ),
              ),
              Positioned(
                left: -40 - parallax * 30,
                bottom: 80,
                child: Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: .07),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: .25),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 14,
                                color: C.accent,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${tool.rating}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Text(
                          tool.brand.toUpperCase(),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: .75),
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ],
                    ),
                    Expanded(
                      child: Center(
                        child: Transform.translate(
                          offset: Offset(parallax * -26, 0),
                          child: Floating(
                            amplitude: 6,
                            child: ToolVisual(tool: tool, size: 150),
                          ),
                        ),
                      ),
                    ),
                    Text(
                      tool.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: T.h3.copyWith(fontSize: 19, color: Colors.white),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          '${money(tool.price)} / day',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            'Rent',
                            style: TextStyle(
                              color: p[2],
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
