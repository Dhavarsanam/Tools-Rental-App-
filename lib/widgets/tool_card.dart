import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme.dart';
import '../data/app_state.dart';
import '../models/models.dart';
import '../screens/tool_detail.dart';
import 'fx.dart';
import 'tool_visual.dart';

class HeartButton extends StatelessWidget {
  final Tool tool;
  const HeartButton(this.tool, {super.key});
  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final on = app.favs.contains(tool.id);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        app.toggleFav(tool.id!);
      },
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 380),
          transitionBuilder: (c, a) => ScaleTransition(
            scale: CurvedAnimation(parent: a, curve: Curves.elasticOut),
            child: c,
          ),
          child: Icon(
            on ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            key: ValueKey(on),
            size: 22,
            color: on ? C.danger : C.fg2,
          ),
        ),
      ),
    );
  }
}

class ToolCard extends StatelessWidget {
  final Tool tool;
  const ToolCard(this.tool, {super.key});

  @override
  Widget build(BuildContext context) {
    final p = palettes[tool.palette % palettes.length];
    return Tilt3D(
      maxAngle: .2,
      builder: (context, tilt) => GestureDetector(
        onTap: () => Navigator.push(
          context,
          slideRoute(ToolDetailScreen(toolId: tool.id!)),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [p[1].withValues(alpha: .28), C.surface, C.surface],
              stops: const [0, .55, 1],
            ),
            border: Border.all(color: C.fg.withValues(alpha: .09)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .45),
                blurRadius: 24,
                offset: Offset(-tilt.dx * 8, 14 - tilt.dy * 8),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (!tool.available)
                    const StatusPill('RENTED', C.danger)
                  else
                    _Rating(tool.rating),
                  HeartButton(tool),
                ],
              ),
              Expanded(
                child: Center(
                  child: Hero(
                    tag: 'tool-${tool.id}',
                    child: Opacity(
                      opacity: tool.available ? 1 : .45,
                      child: ToolVisual(tool: tool, size: 118, tilt: tilt),
                    ),
                  ),
                ),
              ),
              Text(
                tool.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: T.h3.copyWith(fontSize: 15),
              ),
              const SizedBox(height: 2),
              Text(tool.brand, style: T.small),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    money(tool.price),
                    style: const TextStyle(
                      color: C.accent,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                  Text(' /day', style: T.small),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      gradient: C.accentGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.arrow_outward_rounded,
                      size: 16,
                      color: Color(0xFF1A1000),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Rating extends StatelessWidget {
  final double rating;
  const _Rating(this.rating);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: C.fg.withValues(alpha: .08),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 14, color: C.accent),
        const SizedBox(width: 3),
        Text(
          rating.toStringAsFixed(1),
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}
