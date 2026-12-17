import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../core/theme.dart';

String money(num v) => NumberFormat.currency(
  symbol: '\$',
  decimalDigits: v % 1 == 0 ? 0 : 2,
).format(v);

Route<T> slideRoute<T>(Widget page) => PageRouteBuilder<T>(
  transitionDuration: const Duration(milliseconds: 520),
  reverseTransitionDuration: const Duration(milliseconds: 380),
  pageBuilder: (_, __, ___) => page,
  transitionsBuilder: (_, a, __, child) {
    final c = CurvedAnimation(
      parent: a,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: c,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, .06),
          end: Offset.zero,
        ).animate(c),
        child: ScaleTransition(
          scale: Tween(begin: .96, end: 1.0).animate(c),
          child: child,
        ),
      ),
    );
  },
);

void toast(
  BuildContext context,
  String msg, {
  IconData icon = Icons.check_circle_rounded,
  Color color = C.success,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        content: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(msg)),
          ],
        ),
      ),
    );
}

// ---------------------------------------------------------------------------
/// Slowly drifting colour blobs behind everything.
class Aurora extends StatefulWidget {
  final Widget child;
  const Aurora({super.key, required this.child});
  @override
  State<Aurora> createState() => _AuroraState();
}

class _AuroraState extends State<Aurora> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _blob(
    double size,
    Color color,
    double ax,
    double ay,
    double phase,
    Size s,
  ) {
    final t = _c.value * 2 * math.pi + phase;
    return Positioned(
      left: s.width * (.5 + ax * math.sin(t)) - size / 2,
      top: s.height * (.5 + ay * math.cos(t * .8)) - size / 2,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: C.light ? .20 : .28),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: ColoredBox(color: C.bg)),
        Positioned.fill(
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, __) => LayoutBuilder(
                builder: (_, box) {
                  final s = Size(box.maxWidth, box.maxHeight);
                  return Stack(
                    children: [
                      _blob(460, C.accent2, .35, .30, 0, s),
                      _blob(420, C.violet, .40, .35, 2.2, s),
                      _blob(380, C.teal, .30, .40, 4.1, s),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

// ---------------------------------------------------------------------------
class Glass extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final double blur;
  final double opacity;
  const Glass({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 24,
    this.blur = 22,
    this.opacity = .06,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            color: Colors.white.withValues(alpha: opacity),
            border: Border.all(
              color: C.light
                  ? const Color(0x140E1118)
                  : Colors.white.withValues(alpha: .10),
            ),
            boxShadow: C.light
                ? [
                    BoxShadow(
                      color: const Color(0xFF3B4663).withValues(alpha: .08),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ]
                : null,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: C.light
                  ? [
                      Colors.white.withValues(alpha: .92),
                      Colors.white.withValues(alpha: .62),
                    ]
                  : [
                      Colors.white.withValues(alpha: opacity + .04),
                      Colors.white.withValues(alpha: opacity - .03),
                    ],
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
/// Staggered fade + rise entrance.
class Reveal extends StatefulWidget {
  final Widget child;
  final int index;
  final double dy;
  const Reveal({super.key, required this.child, this.index = 0, this.dy = 28});
  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 60 * widget.index.clamp(0, 12)), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return AnimatedBuilder(
      animation: a,
      builder: (_, child) => Opacity(
        opacity: a.value,
        child: Transform.translate(
          offset: Offset(0, (1 - a.value) * widget.dy),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}

// ---------------------------------------------------------------------------
/// Gentle levitation for hero objects.
class Floating extends StatefulWidget {
  final Widget child;
  final double amplitude;
  final Duration duration;
  const Floating({
    super.key,
    required this.child,
    this.amplitude = 8,
    this.duration = const Duration(seconds: 3),
  });
  @override
  State<Floating> createState() => _FloatingState();
}

class _FloatingState extends State<Floating>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) {
        final v = Curves.easeInOut.transform(_c.value);
        return Transform.translate(
          offset: Offset(0, (v - .5) * 2 * widget.amplitude),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

// ---------------------------------------------------------------------------
/// Perspective tilt that follows the finger / mouse and springs back.
/// Uses raw pointer events so it never fights with scrolling.
class Tilt3D extends StatefulWidget {
  final Widget Function(BuildContext context, Offset tilt) builder;
  final double maxAngle;
  final double scaleOnPress;
  const Tilt3D({
    super.key,
    required this.builder,
    this.maxAngle = .22,
    this.scaleOnPress = 1.0,
  });
  @override
  State<Tilt3D> createState() => _Tilt3DState();
}

class _Tilt3DState extends State<Tilt3D> with SingleTickerProviderStateMixin {
  late final AnimationController _back =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 700),
      )..addListener(() {
        setState(
          () => _tilt = Offset.lerp(
            _from,
            Offset.zero,
            Curves.elasticOut.transform(_back.value),
          )!,
        );
      });
  Offset _tilt = Offset.zero;
  Offset _from = Offset.zero;
  bool _down = false;

  @override
  void dispose() {
    _back.dispose();
    super.dispose();
  }

  void _set(Offset local) {
    final box = context.size;
    if (box == null || box.isEmpty) return;
    _back.stop();
    setState(() {
      _tilt = Offset(
        ((local.dx / box.width) - .5).clamp(-.5, .5) * 2,
        ((local.dy / box.height) - .5).clamp(-.5, .5) * 2,
      );
    });
  }

  void _release() {
    _down = false;
    _from = _tilt;
    _back.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final m = Matrix4.identity()
      ..setEntry(3, 2, .0012)
      ..rotateX(-_tilt.dy * widget.maxAngle)
      ..rotateY(_tilt.dx * widget.maxAngle);
    final pressed = _down || _tilt != Offset.zero;
    return MouseRegion(
      onHover: (e) => _set(e.localPosition),
      onExit: (_) => _release(),
      child: Listener(
        onPointerDown: (e) {
          _down = true;
          _set(e.localPosition);
        },
        onPointerMove: (e) => _set(e.localPosition),
        onPointerUp: (_) => _release(),
        onPointerCancel: (_) => _release(),
        child: Transform(
          alignment: Alignment.center,
          transform: m,
          child: AnimatedScale(
            scale: pressed ? widget.scaleOnPress : 1,
            duration: const Duration(milliseconds: 200),
            child: widget.builder(context, _tilt),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
class GradButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool loading;
  final Gradient gradient;
  final double height;
  const GradButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.loading = false,
    this.gradient = C.accentGradient,
    this.height = 58,
  });
  @override
  State<GradButton> createState() => _GradButtonState();
}

class _GradButtonState extends State<GradButton>
    with SingleTickerProviderStateMixin {
  bool _down = false;
  late final AnimationController _shine = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat();

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null && !widget.loading;
    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _down = true) : null,
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: enabled
          ? () {
              HapticFeedback.lightImpact();
              widget.onTap!();
            }
          : null,
      child: AnimatedScale(
        scale: _down ? .96 : 1,
        duration: const Duration(milliseconds: 140),
        child: AnimatedOpacity(
          opacity: widget.onTap == null ? .45 : 1,
          duration: const Duration(milliseconds: 200),
          child: Container(
            height: widget.height,
            decoration: BoxDecoration(
              gradient: widget.gradient,
              borderRadius: BorderRadius.circular(widget.height / 2.4),
              boxShadow: [
                BoxShadow(
                  color: C.accent2.withValues(alpha: .45),
                  blurRadius: 26,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(widget.height / 2.4),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _shine,
                      builder: (_, __) => FractionallySizedBox(
                        alignment: Alignment(-2 + _shine.value * 4, 0),
                        widthFactor: .35,
                        child: Transform(
                          transform: Matrix4.skewX(-.5),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withValues(alpha: 0),
                                  Colors.white.withValues(alpha: .28),
                                  Colors.white.withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: widget.loading
                        ? const SizedBox(
                            key: ValueKey('l'),
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              color: Color(0xFF1A1000),
                            ),
                          )
                        : Row(
                            key: const ValueKey('t'),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (widget.icon != null) ...[
                                Icon(
                                  widget.icon,
                                  color: const Color(0xFF1A1000),
                                  size: 22,
                                ),
                                const SizedBox(width: 10),
                              ],
                              Text(
                                widget.label,
                                style: const TextStyle(
                                  color: Color(0xFF1A1000),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: .2,
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
class CircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;
  const CircleBtn({
    super.key,
    required this.icon,
    required this.onTap,
    this.color,
  });
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Glass(
        radius: 18,
        padding: const EdgeInsets.all(12),
        child: Icon(icon, size: 22, color: color ?? C.fg),
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  final String text;
  final Color color;
  const StatusPill(this.text, this.color, {super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .15),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withValues(alpha: .35)),
    ),
    child: Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: .4,
      ),
    ),
  );
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const SectionHeader(this.title, {super.key, this.action, this.onAction});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(title, style: T.h2),
      if (action != null)
        GestureDetector(
          onTap: onAction,
          child: Text(
            action!,
            style: const TextStyle(
              color: C.accent,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
    ],
  );
}

class CountUp extends StatelessWidget {
  final double value;
  final String Function(double) format;
  final TextStyle style;
  const CountUp({
    super.key,
    required this.value,
    required this.format,
    required this.style,
  });
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: value),
    duration: const Duration(milliseconds: 1200),
    curve: Curves.easeOutCubic,
    builder: (_, v, __) => Text(format(v), style: style),
  );
}

/// White (primary) / Black (secondary) theme picker.
class ThemeSwitch extends StatelessWidget {
  final bool light;
  final ValueChanged<bool> onChanged;
  const ThemeSwitch({super.key, required this.light, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Widget seg(bool isLight, IconData icon, String label) {
      final sel = light == isLight;
      return Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            HapticFeedback.selectionClick();
            onChanged(isLight);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(vertical: 13),
            decoration: BoxDecoration(
              gradient: sel ? C.accentGradient : null,
              borderRadius: BorderRadius.circular(18),
              boxShadow: sel
                  ? [
                      BoxShadow(
                        color: C.accent2.withValues(alpha: .35),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 19,
                  color: sel ? const Color(0xFF1A1000) : C.fg3,
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: sel ? const Color(0xFF1A1000) : C.fg3,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Glass(
      radius: 24,
      padding: const EdgeInsets.all(6),
      child: Row(
        children: [
          seg(true, Icons.light_mode_rounded, 'White'),
          seg(false, Icons.dark_mode_rounded, 'Black'),
        ],
      ),
    );
  }
}
