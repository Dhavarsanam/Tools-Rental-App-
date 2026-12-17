import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/theme.dart';
import '../data/app_state.dart';
import '../models/models.dart';
import '../widgets/fx.dart';
import '../widgets/tool_visual.dart';

class CheckoutScreen extends StatefulWidget {
  final Tool tool;
  final DateTimeRange range;
  const CheckoutScreen({super.key, required this.tool, required this.range});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _method = 0;
  bool _busy = false;
  bool _done = false;
  String? _error;

  static const _methods = [
    (Icons.credit_card_rounded, 'Credit / Debit card', '•••• 4242'),
    (Icons.account_balance_wallet_rounded, 'ToolRent wallet', 'Balance \$240'),
    (Icons.qr_code_2_rounded, 'UPI / Bank transfer', 'Instant'),
    (Icons.payments_rounded, 'Pay at pickup', 'Cash or card'),
  ];

  int get _days => widget.range.duration.inDays + 1;
  double get _rent => widget.tool.price * _days;
  double get _fee => (_rent * .05);
  double get _total => _rent + _fee;

  Future<void> _pay() async {
    final app = AppScope.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    await Future.delayed(const Duration(milliseconds: 1600));
    final err = await app.createBooking(
      widget.tool,
      widget.range,
      _total,
      _methods[_method].$2,
    );
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _busy = false;
        _error = err;
      });
      return;
    }
    {
      setState(() {
        _busy = false;
        _done = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tool;
    final fmt = DateFormat('d MMM');
    return Scaffold(
      body: Aurora(
        child: Stack(
          children: [
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(22, 10, 22, 40),
                    physics: const BouncingScrollPhysics(),
                    children: [
                      Row(
                        children: [
                          CircleBtn(
                            icon: Icons.arrow_back_rounded,
                            onTap: () => Navigator.pop(context),
                          ),
                          const SizedBox(width: 16),
                          Text('Checkout', style: T.h2),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Reveal(
                        child: Glass(
                          radius: 28,
                          child: Row(
                            children: [
                              Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.identity()
                                  ..setEntry(3, 2, .002)
                                  ..rotateY(-.25),
                                child: ToolVisual(tool: t, size: 92),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(t.name, style: T.h3, maxLines: 2),
                                    const SizedBox(height: 4),
                                    Text(t.brand, style: T.small),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.event_rounded,
                                          size: 16,
                                          color: C.accent,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          '${fmt.format(widget.range.start)} → ${fmt.format(widget.range.end)}  ·  $_days d',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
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
                      const SizedBox(height: 26),
                      Reveal(
                        index: 1,
                        child: Text('Payment method', style: T.h3),
                      ),
                      const SizedBox(height: 12),
                      for (int i = 0; i < _methods.length; i++)
                        Reveal(
                          index: 2 + i,
                          child: GestureDetector(
                            onTap: () => setState(() => _method = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOutCubic,
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(22),
                                color: _method == i
                                    ? C.accent.withValues(alpha: .10)
                                    : C.fg.withValues(alpha: .05),
                                border: Border.all(
                                  color: _method == i ? C.accent : C.line,
                                  width: 1.6,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: C.fg.withValues(alpha: .07),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Icon(
                                      _methods[i].$1,
                                      color: _method == i ? C.accent : C.fg2,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _methods[i].$2,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Text(_methods[i].$3, style: T.small),
                                      ],
                                    ),
                                  ),
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: _method == i
                                          ? C.accentGradient
                                          : null,
                                      border: _method == i
                                          ? null
                                          : Border.all(color: C.muted),
                                    ),
                                    child: _method == i
                                        ? const Icon(
                                            Icons.check_rounded,
                                            size: 16,
                                            color: Color(0xFF1A1000),
                                          )
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 18),
                      Reveal(
                        index: 6,
                        child: Glass(
                          radius: 28,
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              _Line(
                                '${money(t.price)} × $_days day${_days > 1 ? 's' : ''}',
                                money(_rent),
                              ),
                              const SizedBox(height: 10),
                              _Line('Service fee (5%)', money(_fee)),
                              const SizedBox(height: 10),
                              _Line(
                                'Refundable deposit (at pickup)',
                                money(t.deposit),
                                muted: true,
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 14),
                                child: Divider(color: C.line, height: 1),
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Pay now', style: T.h3),
                                  Text(
                                    money(_total),
                                    style: const TextStyle(
                                      color: C.accent,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 24,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      if (_error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.event_busy_rounded,
                                color: C.danger,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _error!,
                                  style: T.small.copyWith(color: C.danger),
                                ),
                              ),
                            ],
                          ),
                        ),
                      Reveal(
                        index: 7,
                        child: GradButton(
                          label: 'Confirm & pay ${money(_total)}',
                          icon: Icons.lock_rounded,
                          loading: _busy,
                          onTap: _pay,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          'Secure demo checkout · no real payment is made',
                          style: T.small,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_done)
              _Success(
                onDone: () {
                  AppScope.of(context).tab.value = 2;
                  Navigator.of(context).popUntil((r) => r.isFirst);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final String a, b;
  final bool muted;
  const _Line(this.a, this.b, {this.muted = false});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(a, style: TextStyle(color: muted ? C.muted : C.fg2, fontSize: 14)),
      Text(
        b,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: muted ? C.muted : C.fg,
        ),
      ),
    ],
  );
}

class _Success extends StatefulWidget {
  final VoidCallback onDone;
  const _Success({required this.onDone});
  @override
  State<_Success> createState() => _SuccessState();
}

class _SuccessState extends State<_Success>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: C.bg.withValues(alpha: .94),
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) {
            final pop = Curves.elasticOut.transform((_c.value * 2).clamp(0, 1));
            final check = Curves.easeOut.transform(
              ((_c.value - .15) * 2.2).clamp(0, 1),
            );
            final txt = Curves.easeOut.transform(
              ((_c.value - .4) * 2).clamp(0, 1),
            );
            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _ConfettiPainter(_c.value)),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, .002)
                          ..rotateY((1 - pop) * math.pi)
                          ..scaleByDouble(pop, pop, pop, 1),
                        child: Container(
                          width: 130,
                          height: 130,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6EE7B7), Color(0xFF10B981)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: C.success.withValues(alpha: .55),
                                blurRadius: 60,
                              ),
                            ],
                          ),
                          child: CustomPaint(painter: _CheckPainter(check)),
                        ),
                      ),
                      const SizedBox(height: 34),
                      Opacity(
                        opacity: txt,
                        child: Transform.translate(
                          offset: Offset(0, (1 - txt) * 20),
                          child: Column(
                            children: [
                              Text('Request sent!', style: T.h1),
                              const SizedBox(height: 10),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 40),
                                child: Text(
                                  'The owner will confirm your booking shortly. Track it in My Rentals.',
                                  textAlign: TextAlign.center,
                                  style: T.body,
                                ),
                              ),
                              const SizedBox(height: 34),
                              SizedBox(
                                width: 260,
                                child: GradButton(
                                  label: 'View my rentals',
                                  icon: Icons.receipt_long_rounded,
                                  onTap: widget.onDone,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  final double t;
  _CheckPainter(this.t);
  @override
  void paint(Canvas canvas, Size s) {
    final path = Path()
      ..moveTo(s.width * .29, s.height * .52)
      ..lineTo(s.width * .45, s.height * .67)
      ..lineTo(s.width * .72, s.height * .36);
    final m = path.computeMetrics().first;
    canvas.drawPath(
      m.extractPath(0, m.length * t),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 11
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter o) => o.t != t;
}

class _ConfettiPainter extends CustomPainter {
  final double t;
  _ConfettiPainter(this.t);
  static final _rnd = math.Random(7);
  static final _parts = List.generate(
    70,
    (i) => (
      x: _rnd.nextDouble(),
      v: .5 + _rnd.nextDouble(),
      r: _rnd.nextDouble() * math.pi * 2,
      w: 6 + _rnd.nextDouble() * 6,
      c: [
        C.accent,
        C.accent2,
        C.teal,
        C.violet,
        C.success,
        Colors.white,
      ][i % 6],
      sway: _rnd.nextDouble() * 40,
    ),
  );

  @override
  void paint(Canvas canvas, Size s) {
    for (final p in _parts) {
      final y = -30 + t * (s.height + 60) * p.v;
      final x = p.x * s.width + math.sin(t * 8 + p.r) * p.sway;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.r + t * 10);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: p.w, height: p.w * 1.7),
          const Radius.circular(2),
        ),
        Paint()..color = p.c.withValues(alpha: (1 - t * .6).clamp(0, 1)),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter o) => o.t != t;
}
