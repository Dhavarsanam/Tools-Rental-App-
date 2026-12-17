import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/theme.dart';
import '../data/app_state.dart';
import '../widgets/fx.dart';
import '../widgets/tool_card.dart';
import '../widgets/tool_visual.dart';
import 'checkout.dart';

class ToolDetailScreen extends StatefulWidget {
  final int toolId;
  const ToolDetailScreen({super.key, required this.toolId});
  @override
  State<ToolDetailScreen> createState() => _ToolDetailScreenState();
}

class _ToolDetailScreenState extends State<ToolDetailScreen> {
  late DateTimeRange _range;

  @override
  void initState() {
    super.initState();
    final d = DateTime.now();
    final s = DateTime(d.year, d.month, d.day + 1);
    _range = DateTimeRange(start: s, end: s.add(const Duration(days: 1)));
  }

  int get _days => _range.duration.inDays + 1;

  Future<void> _pick() async {
    final now = DateTime.now();
    final r = await showDateRangePicker(
      context: context,
      initialDateRange: _range,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 180)),
      helpText: 'Choose rental period',
    );
    if (r != null) setState(() => _range = r);
  }

  void _quick(int days) => setState(
    () => _range = DateTimeRange(
      start: _range.start,
      end: _range.start.add(Duration(days: days - 1)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final tool = app.toolById(widget.toolId);
    if (tool == null)
      return const Scaffold(body: Center(child: Text('Tool not found')));
    final p = palettes[tool.palette % palettes.length];
    final fmt = DateFormat('EEE, d MMM');

    return Scaffold(
      body: Aurora(
        child: Stack(
          children: [
            // coloured halo behind the hero
            Positioned(
              top: -120,
              left: -60,
              right: -60,
              child: Container(
                height: 420,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      p[1].withValues(alpha: .55),
                      p[1].withValues(alpha: 0),
                    ],
                    radius: .75,
                  ),
                ),
              ),
            ),
            ListView(
              padding: EdgeInsets.zero,
              physics: const BouncingScrollPhysics(),
              children: [
                SizedBox(
                  height: 360,
                  child: SafeArea(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              CircleBtn(
                                icon: Icons.arrow_back_rounded,
                                onTap: () => Navigator.pop(context),
                              ),
                              Glass(
                                radius: 18,
                                padding: const EdgeInsets.all(6),
                                child: HeartButton(tool),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Tilt3D(
                              maxAngle: .55,
                              builder: (_, t) => Hero(
                                tag: 'tool-${tool.id}',
                                child: Floating(
                                  amplitude: 7,
                                  child: ToolVisual(
                                    tool: tool,
                                    size: 250,
                                    tilt: t,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 140),
                  decoration: BoxDecoration(
                    color: C.bg.withValues(alpha: .86),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(40),
                    ),
                    border: Border(
                      top: BorderSide(color: C.fg.withValues(alpha: .1)),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Reveal(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tool.brand.toUpperCase(),
                                    style: T.label.copyWith(color: p[1]),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    tool.name,
                                    style: T.h1.copyWith(fontSize: 27),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  money(tool.price),
                                  style: const TextStyle(
                                    color: C.accent,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 28,
                                  ),
                                ),
                                Text('per day', style: T.small),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Reveal(
                        index: 1,
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _Chip(
                              Icons.star_rounded,
                              '${tool.rating} (${tool.reviews})',
                              C.accent,
                            ),
                            _Chip(Icons.place_rounded, tool.location, C.teal),
                            _Chip(
                              tool.available
                                  ? Icons.check_circle_rounded
                                  : Icons.block_rounded,
                              tool.available ? 'Available' : 'Rented out',
                              tool.available ? C.success : C.danger,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 26),
                      Reveal(index: 2, child: Text('About', style: T.h3)),
                      const SizedBox(height: 8),
                      Reveal(
                        index: 2,
                        child: Text(tool.description, style: T.body),
                      ),
                      const SizedBox(height: 26),
                      Reveal(
                        index: 3,
                        child: Text('Specifications', style: T.h3),
                      ),
                      const SizedBox(height: 12),
                      Reveal(
                        index: 3,
                        child: LayoutBuilder(
                          builder: (context, c) {
                            final w = (c.maxWidth - 12) / 2;
                            return Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                for (final s in tool.specList)
                                  SizedBox(
                                    width: w,
                                    child: Glass(
                                      radius: 20,
                                      padding: const EdgeInsets.all(14),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            s.key.toUpperCase(),
                                            style: T.label,
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            s.value,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 26),
                      Reveal(
                        index: 4,
                        child: Text('Rental period', style: T.h3),
                      ),
                      const SizedBox(height: 12),
                      Reveal(
                        index: 4,
                        child: GestureDetector(
                          onTap: _pick,
                          child: Glass(
                            radius: 24,
                            child: Row(
                              children: [
                                Expanded(
                                  child: _DateCol(
                                    'PICK-UP',
                                    fmt.format(_range.start),
                                  ),
                                ),
                                Column(
                                  children: [
                                    const Icon(
                                      Icons.arrow_forward_rounded,
                                      color: C.accent,
                                    ),
                                    const SizedBox(height: 4),
                                    AnimatedSwitcher(
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      transitionBuilder: (c, a) =>
                                          ScaleTransition(scale: a, child: c),
                                      child: Text(
                                        '$_days day${_days > 1 ? 's' : ''}',
                                        key: ValueKey(_days),
                                        style: T.small,
                                      ),
                                    ),
                                  ],
                                ),
                                Expanded(
                                  child: _DateCol(
                                    'RETURN',
                                    fmt.format(_range.end),
                                    end: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Reveal(
                        index: 4,
                        child: Row(
                          children: [
                            for (final d in [1, 3, 7, 14])
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => _quick(d),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    margin: const EdgeInsets.only(right: 8),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 11,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _days == d
                                          ? C.accent.withValues(alpha: .18)
                                          : C.fg.withValues(alpha: .05),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: _days == d ? C.accent : C.line,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        d == 7
                                            ? '1 wk'
                                            : d == 14
                                            ? '2 wk'
                                            : '${d}d',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: _days == d ? C.accent : C.fg2,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // sticky booking bar
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: SafeArea(
                top: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Glass(
                      radius: 32,
                      opacity: .10,
                      padding: const EdgeInsets.fromLTRB(22, 12, 12, 12),
                      child: Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('TOTAL', style: T.label),
                              TweenAnimationBuilder<double>(
                                tween: Tween(end: tool.price * _days),
                                duration: const Duration(milliseconds: 500),
                                curve: Curves.easeOutCubic,
                                builder: (_, v, __) => Text(
                                  money(v.round()),
                                  style: T.h2.copyWith(fontSize: 26),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: GradButton(
                              label: tool.available
                                  ? 'Rent now'
                                  : 'Unavailable',
                              icon: Icons.flash_on_rounded,
                              onTap: tool.available
                                  ? () => Navigator.push(
                                      context,
                                      slideRoute(
                                        CheckoutScreen(
                                          tool: tool,
                                          range: _range,
                                        ),
                                      ),
                                    )
                                  : null,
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

class _Chip extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  const _Chip(this.icon, this.text, this.color);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: color.withValues(alpha: .3)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w700,
            fontSize: 12.5,
          ),
        ),
      ],
    ),
  );
}

class _DateCol extends StatelessWidget {
  final String label;
  final String value;
  final bool end;
  const _DateCol(this.label, this.value, {this.end = false});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: end ? CrossAxisAlignment.end : CrossAxisAlignment.start,
    children: [
      Text(label, style: T.label),
      const SizedBox(height: 6),
      Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
      ),
    ],
  );
}
