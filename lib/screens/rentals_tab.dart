import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/theme.dart';
import '../data/app_state.dart';
import '../models/models.dart';
import '../widgets/fx.dart';
import '../widgets/tool_visual.dart';
import 'tool_detail.dart';

Color statusColor(BookingStatus s) => switch (s) {
  BookingStatus.pending => C.accent,
  BookingStatus.approved => C.teal,
  BookingStatus.completed => C.success,
  BookingStatus.rejected => C.danger,
  BookingStatus.cancelled => C.muted,
};

String statusLabel(BookingStatus s) => switch (s) {
  BookingStatus.pending => 'PENDING',
  BookingStatus.approved => 'ACTIVE',
  BookingStatus.completed => 'RETURNED',
  BookingStatus.rejected => 'DECLINED',
  BookingStatus.cancelled => 'CANCELLED',
};

class RentalsTab extends StatefulWidget {
  const RentalsTab({super.key});
  @override
  State<RentalsTab> createState() => _RentalsTabState();
}

class _RentalsTabState extends State<RentalsTab> {
  int _seg = 0;
  static const _segs = ['Current', 'History', 'Cancelled'];

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final mine = app.myBookings;
    final list = mine.where((b) {
      switch (_seg) {
        case 0:
          return b.status == BookingStatus.pending ||
              b.status == BookingStatus.approved;
        case 1:
          return b.status == BookingStatus.completed;
        default:
          return b.status == BookingStatus.cancelled ||
              b.status == BookingStatus.rejected;
      }
    }).toList();

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
            child: Reveal(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('BOOKINGS', style: T.label),
                  const SizedBox(height: 6),
                  Text('My rentals', style: T.h1.copyWith(fontSize: 34)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Reveal(
              index: 1,
              child: Glass(
                radius: 22,
                padding: const EdgeInsets.all(5),
                child: LayoutBuilder(
                  builder: (context, c) {
                    final w = c.maxWidth / _segs.length;
                    return Stack(
                      children: [
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 380),
                          curve: Curves.easeOutBack,
                          left: _seg * w,
                          width: w,
                          top: 0,
                          bottom: 0,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: C.accentGradient,
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            for (int i = 0; i < _segs.length; i++)
                              Expanded(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => setState(() => _seg = i),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    child: Center(
                                      child: AnimatedDefaultTextStyle(
                                        duration: const Duration(
                                          milliseconds: 250,
                                        ),
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13.5,
                                          color: _seg == i
                                              ? const Color(0xFF1A1000)
                                              : C.fg3,
                                        ),
                                        child: Text(_segs[i]),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              child: list.isEmpty
                  ? _Empty(key: ValueKey('e$_seg'), seg: _seg)
                  : ListView.builder(
                      key: ValueKey('l$_seg'),
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(22, 4, 22, 130),
                      itemCount: list.length,
                      itemBuilder: (_, i) => Reveal(
                        index: i,
                        child: BookingCard(list[i], showActions: true),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final int seg;
  const _Empty({super.key, required this.seg});
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.only(bottom: 120),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Floating(
            child: Icon(
              [
                Icons.inventory_2_outlined,
                Icons.history_rounded,
                Icons.event_busy_outlined,
              ][seg],
              size: 76,
              color: C.muted,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            [
              'No active rentals',
              'No past rentals yet',
              'Nothing cancelled',
            ][seg],
            style: T.h3,
          ),
          const SizedBox(height: 6),
          Text('Your bookings will show up here.', style: T.body),
        ],
      ),
    ),
  );
}

class BookingCard extends StatelessWidget {
  final Booking b;
  final bool showActions;
  final bool ownerMode;
  const BookingCard(
    this.b, {
    super.key,
    this.showActions = false,
    this.ownerMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final tool = app.toolById(b.toolId);
    if (tool == null) return const SizedBox.shrink();
    final f = DateFormat('d MMM');
    final c = statusColor(b.status);

    Widget action(String label, IconData ic, Color col, VoidCallback onTap) =>
        Expanded(
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: col.withValues(alpha: .13),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: col.withValues(alpha: .35)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(ic, size: 18, color: col),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: TextStyle(
                      color: col,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

    final actions = <Widget>[];
    if (ownerMode && b.status == BookingStatus.pending) {
      actions
        ..add(
          action('Decline', Icons.close_rounded, C.danger, () {
            app.setStatus(b, BookingStatus.rejected);
            toast(
              context,
              'Request declined',
              icon: Icons.block_rounded,
              color: C.danger,
            );
          }),
        )
        ..add(const SizedBox(width: 10))
        ..add(
          action('Approve', Icons.check_rounded, C.success, () {
            app.setStatus(b, BookingStatus.approved);
            toast(context, 'Request approved');
          }),
        );
    } else if (ownerMode && b.status == BookingStatus.approved) {
      actions.add(
        action('Mark returned', Icons.assignment_return_rounded, C.success, () {
          app.setStatus(b, BookingStatus.completed);
          toast(context, 'Marked as returned');
        }),
      );
    } else if (!ownerMode && b.status == BookingStatus.pending) {
      actions.add(
        action('Cancel request', Icons.close_rounded, C.danger, () {
          app.setStatus(b, BookingStatus.cancelled);
          toast(
            context,
            'Booking cancelled',
            icon: Icons.event_busy_rounded,
            color: C.muted,
          );
        }),
      );
    } else if (!ownerMode && b.status == BookingStatus.approved) {
      actions.add(
        action('Return tool', Icons.assignment_return_rounded, C.teal, () {
          app.setStatus(b, BookingStatus.completed);
          toast(context, 'Thanks! Tool returned.');
        }),
      );
    } else if (!ownerMode && b.status == BookingStatus.completed) {
      actions.add(
        action(
          'Rent again',
          Icons.replay_rounded,
          C.accent,
          () => Navigator.push(
            context,
            slideRoute(ToolDetailScreen(toolId: tool.id!)),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Glass(
        radius: 28,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, .002)
                    ..rotateY(-.3),
                  child: ToolVisual(tool: tool, size: 78),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              tool.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: T.h3.copyWith(fontSize: 16),
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusPill(statusLabel(b.status), c),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.event_rounded, size: 15, color: C.muted),
                          const SizedBox(width: 6),
                          Text(
                            '${f.format(b.start)} – ${f.format(b.end)} · ${b.days}d',
                            style: T.small,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            money(b.total),
                            style: const TextStyle(
                              color: C.accent,
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '· ${b.payMethod}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: T.small,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (showActions && actions.isNotEmpty) ...[
              const SizedBox(height: 14),
              Row(children: actions),
            ],
          ],
        ),
      ),
    );
  }
}
