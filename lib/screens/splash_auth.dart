import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/app_state.dart';
import '../widgets/fx.dart';
import '../widgets/tool_visual.dart';
import '../models/models.dart';
import 'shell.dart';

/// Decides what to show once the database is ready.
class Gate extends StatelessWidget {
  const Gate({super.key});
  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 700),
      switchInCurve: Curves.easeOutCubic,
      child: !app.ready
          ? const SplashScreen(key: ValueKey('splash'))
          : app.user == null
          ? const AuthScreen(key: ValueKey('auth'))
          : const Shell(key: ValueKey('shell')),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Aurora(
        child: Center(
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) {
              final t = Curves.easeOutBack.transform(_c.value.clamp(0, 1));
              final txt = Curves.easeOut.transform(
                ((_c.value - .45) / .55).clamp(0, 1),
              );
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, .0015)
                      ..rotateY((1 - t) * math.pi * 1.5)
                      ..scaleByDouble(.4 + .6 * t, .4 + .6 * t, 1, 1),
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        gradient: C.accentGradient,
                        borderRadius: BorderRadius.circular(38),
                        boxShadow: [
                          BoxShadow(
                            color: C.accent2.withValues(alpha: .6),
                            blurRadius: 60,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.hardware_rounded,
                        size: 62,
                        color: Color(0xFF1A1000),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Opacity(
                    opacity: txt,
                    child: Transform.translate(
                      offset: Offset(0, (1 - txt) * 16),
                      child: Column(
                        children: [
                          Text('ToolRent', style: T.h1),
                          SizedBox(height: 6),
                          Text(
                            'RENT ANYTHING. BUILD EVERYTHING.',
                            style: T.label,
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
      ),
    );
  }
}

class AuthScreen extends StatefulWidget {
  final bool register;
  const AuthScreen({super.key, this.register = false});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool get _register => widget.register;
  bool _busy = false;
  bool _obscure = true;
  String? _error;
  final _name = TextEditingController();
  late final _email = TextEditingController(
    text: widget.register ? "" : "demo@toolrent.com",
  );
  late final _pass = TextEditingController(text: widget.register ? "" : "demo123");

  Future<void> _submit() async {
    final app = AppScope.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    String? err;
    if (_register) {
      if (_name.text.trim().isEmpty ||
          !_email.text.contains('@') ||
          _pass.text.length < 6) {
        err = 'Enter your name, a valid email and a 6+ character password';
      } else {
        err = await app.register(_name.text, _email.text, _pass.text);
      }
    } else {
      err = await app.login(_email.text, _pass.text);
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = err;
    });
    if (err == null && _register) {
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    const demo = Tool(
      name: '',
      category: '',
      brand: '',
      description: '',
      icon: 'drill',
      specs: '',
      location: '',
      price: 0,
      deposit: 0,
      palette: 0,
    );
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Aurora(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Reveal(
                      child: Tilt3D(
                        maxAngle: .5,
                        builder: (_, t) => Floating(
                          child: ToolVisual(tool: demo, size: 170, tilt: t),
                        ),
                      ),
                    ),
                    Reveal(
                      index: 1,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 350),
                        child: Text(
                          _register ? 'Create your\naccount' : 'Welcome\nback',
                          key: ValueKey(_register),
                          textAlign: TextAlign.center,
                          style: T.h1.copyWith(fontSize: 34),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Reveal(
                      index: 2,
                      child: Text(
                        'Pro-grade tools, delivered to your door.',
                        style: T.body,
                      ),
                    ),
                    const SizedBox(height: 28),
                    Reveal(
                      index: 3,
                      child: Glass(
                        radius: 30,
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            AnimatedSize(
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeOutCubic,
                              child: _register
                                  ? Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 14,
                                      ),
                                      child: TextField(
                                        controller: _name,
                                        textCapitalization:
                                            TextCapitalization.words,
                                        decoration: const InputDecoration(
                                          hintText: 'Full name',
                                          prefixIcon: Icon(
                                            Icons.person_outline_rounded,
                                          ),
                                        ),
                                      ),
                                    )
                                  : const SizedBox(width: double.infinity),
                            ),
                            TextField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                hintText: 'Email',
                                prefixIcon: Icon(Icons.mail_outline_rounded),
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: _pass,
                              obscureText: _obscure,
                              onSubmitted: (_) => _submit(),
                              decoration: InputDecoration(
                                hintText: 'Password',
                                prefixIcon: const Icon(
                                  Icons.lock_outline_rounded,
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscure
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                  ),
                                  onPressed: () =>
                                      setState(() => _obscure = !_obscure),
                                ),
                              ),
                            ),
                            AnimatedSize(
                              duration: const Duration(milliseconds: 250),
                              child: _error == null
                                  ? const SizedBox(width: double.infinity)
                                  : Padding(
                                      padding: const EdgeInsets.only(top: 12),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.error_outline_rounded,
                                            color: C.danger,
                                            size: 18,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              _error!,
                                              style: const TextStyle(
                                                color: C.danger,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              child: GradButton(
                                label: _register ? 'Create account' : 'Sign in',
                                loading: _busy,
                                onTap: _submit,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Reveal(
                      index: 4,
                      child: TextButton(
                        onPressed: () => _register
                            ? Navigator.of(context).pop()
                            : Navigator.of(context).push(
                                slideRoute(const AuthScreen(register: true)),
                              ),
                        child: Text.rich(
                          TextSpan(
                            text: _register
                                ? 'Already have an account? '
                                : 'New here? ',
                            style: TextStyle(color: C.muted),
                            children: [
                              TextSpan(
                                text: _register ? 'Sign in' : 'Create account',
                                style: const TextStyle(
                                  color: C.accent,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
