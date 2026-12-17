import 'dart:io' show File;

import 'package:flutter/material.dart';

import '../models/models.dart';

const toolIcons = <String, IconData>{
  'drill': Icons.hardware_rounded,
  'grinder': Icons.settings_suggest_rounded,
  'hammer': Icons.construction_rounded,
  'saw': Icons.carpenter_rounded,
  'water': Icons.water_drop_rounded,
  'mower': Icons.grass_rounded,
  'trimmer': Icons.yard_rounded,
  'paint': Icons.format_paint_rounded,
  'level': Icons.straighten_rounded,
  'tile': Icons.grid_view_rounded,
  'wrench': Icons.build_rounded,
  'power': Icons.bolt_rounded,
  'plumbing': Icons.plumbing_rounded,
  'electric': Icons.electrical_services_rounded,
  'roof': Icons.roofing_rounded,
  'robot': Icons.precision_manufacturing_rounded,
};

const categories = [
  'Power Tools',
  'Hand Tools',
  'Heavy Duty',
  'Garden',
  'Cleaning',
  'Painting',
  'Measuring',
];

const categoryIcons = <String, IconData>{
  'All': Icons.apps_rounded,
  'Power Tools': Icons.bolt_rounded,
  'Hand Tools': Icons.build_rounded,
  'Heavy Duty': Icons.construction_rounded,
  'Garden': Icons.yard_rounded,
  'Cleaning': Icons.water_drop_rounded,
  'Painting': Icons.format_paint_rounded,
  'Measuring': Icons.straighten_rounded,
};

/// (light, base, dark) colour triplets per palette index.
const palettes = <List<Color>>[
  [Color(0xFFFFD36B), Color(0xFFFFA81E), Color(0xFFB45F00)],
  [Color(0xFFFF9F8A), Color(0xFFFF5E4D), Color(0xFF9E1F14)],
  [Color(0xFF7DE3F4), Color(0xFF22B8D6), Color(0xFF0B6377)],
  [Color(0xFFC6A8FF), Color(0xFF8B5CF6), Color(0xFF4521A0)],
  [Color(0xFF8FF3C4), Color(0xFF2ED58F), Color(0xFF0B7A4A)],
  [Color(0xFFB9F27E), Color(0xFF7BD22E), Color(0xFF3D7A0A)],
  [Color(0xFFFFA6D5), Color(0xFFF0489F), Color(0xFF8E1659)],
  [Color(0xFF9DB8FF), Color(0xFF4F7BFF), Color(0xFF1B3399)],
];

Color paletteBase(int i) => palettes[i % palettes.length][1];

/// A faux-3D tool "trophy": glowing orb, ring, and an extruded icon whose
/// depth layers shift with [tilt] for parallax.
class ToolVisual extends StatelessWidget {
  final Tool tool;
  final double size;
  final Offset tilt;
  const ToolVisual({
    super.key,
    required this.tool,
    this.size = 120,
    this.tilt = Offset.zero,
  });

  @override
  Widget build(BuildContext context) {
    if (tool.image.isEmpty) return _orb(context);
    return _photo(context);
  }

  Widget _photo(BuildContext context) {
    final p = palettes[tool.palette % palettes.length];
    final dx = -tilt.dx * size * .05;
    final dy = -tilt.dy * size * .05;
    final box = size * .84;
    final r = BorderRadius.circular(size * .22);
    final provider = _provider(tool.image);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Container(
            width: box * .85,
            height: box * .85,
            decoration: BoxDecoration(
              borderRadius: r,
              boxShadow: [
                BoxShadow(
                  color: p[1].withValues(alpha: .5),
                  blurRadius: size * .3,
                ),
              ],
            ),
          ),
          Transform.translate(
            offset: Offset(dx * .6, dy * .6),
            child: Container(
              width: box,
              height: box,
              decoration: BoxDecoration(
                borderRadius: r,
                color: p[2],
                border: Border.all(
                  color: Colors.white.withValues(alpha: .45),
                  width: 1.4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .4),
                    blurRadius: size * .1,
                    offset: Offset(0, size * .05),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(size * .22 - 1.4),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Transform.translate(
                      offset: Offset(dx * 1.4, dy * 1.4),
                      child: Transform.scale(
                        scale: 1.12,
                        child: Image(
                          image: provider,
                          fit: BoxFit.cover,
                          frameBuilder: (c, child, frame, sync) =>
                              AnimatedOpacity(
                                opacity: frame == null ? 0 : 1,
                                duration: const Duration(milliseconds: 500),
                                child: child,
                              ),
                          errorBuilder: (c, e, s) => Center(
                            child: Icon(
                              toolIcons[tool.icon] ?? Icons.hardware_rounded,
                              size: size * .4,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white.withValues(alpha: .22),
                            Colors.transparent,
                            Colors.black.withValues(alpha: .18),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static ImageProvider _provider(String s) {
    if (s.startsWith('http'))
      return NetworkImage(
        s,
        headers: const {'User-Agent': 'ToolRentDemo/1.0 (Flutter demo app)'},
      );
    if (s.startsWith('assets/')) return AssetImage(s);
    return FileImage(File(s));
  }

  Widget _orb(BuildContext context) {
    final p = palettes[tool.palette % palettes.length];
    final icon = toolIcons[tool.icon] ?? Icons.hardware_rounded;
    final depth = 9;
    final iconSize = size * .5;
    final dx = -tilt.dx * size * .05;
    final dy = -tilt.dy * size * .05;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // glow
          Container(
            width: size * .72,
            height: size * .72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: p[1].withValues(alpha: .55),
                  blurRadius: size * .38,
                  spreadRadius: size * .02,
                ),
              ],
            ),
          ),
          // orb
          Transform.translate(
            offset: Offset(dx * .4, dy * .4),
            child: Container(
              width: size * .8,
              height: size * .8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-.4, -.5),
                  radius: 1.0,
                  colors: [p[0].withValues(alpha: .95), p[1], p[2]],
                  stops: const [0, .55, 1],
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: .35),
                  width: 1.2,
                ),
              ),
            ),
          ),
          // specular highlight
          Positioned(
            top: size * .17,
            left: size * .27,
            child: Transform.translate(
              offset: Offset(dx * .8, dy * .8),
              child: Transform.rotate(
                angle: -.55,
                child: Container(
                  width: size * .22,
                  height: size * .09,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(size),
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: .55),
                        Colors.white.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // extrusion layers
          for (int i = depth; i >= 1; i--)
            Transform.translate(
              offset: Offset(
                dx * (1 + i * .12) + i * size * .004,
                dy * (1 + i * .12) + i * size * .007,
              ),
              child: Icon(
                icon,
                size: iconSize,
                color: Color.lerp(p[2], Colors.black, .35 + i * .03),
              ),
            ),
          // front face
          Transform.translate(
            offset: Offset(dx, dy),
            child: ShaderMask(
              shaderCallback: (r) => const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, Color(0xFFE9ECF5)],
              ).createShader(r),
              child: Icon(icon, size: iconSize, color: Colors.white),
            ),
          ),
          // floor shadow
          Positioned(
            bottom: 0,
            child: Container(
              width: size * .5,
              height: size * .06,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .45),
                    blurRadius: size * .12,
                    spreadRadius: size * .02,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
