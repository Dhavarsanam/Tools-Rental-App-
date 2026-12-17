import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/app_state.dart';
import '../models/models.dart';
import '../widgets/fx.dart';
import '../widgets/tool_visual.dart';
import 'rentals_tab.dart';

class OwnerDashboard extends StatefulWidget {
  const OwnerDashboard({super.key});
  @override
  State<OwnerDashboard> createState() => _OwnerDashboardState();
}

class _OwnerDashboardState extends State<OwnerDashboard> {
  int _seg = 0;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final reqs = app.bookings
        .where(
          (b) =>
              b.status == BookingStatus.pending ||
              b.status == BookingStatus.approved,
        )
        .toList();

    return Scaffold(
      floatingActionButton: _seg == 0
          ? Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: SizedBox(
                width: 190,
                child: GradButton(
                  label: 'Add tool',
                  icon: Icons.add_rounded,
                  height: 56,
                  onTap: () =>
                      Navigator.push(context, slideRoute(const ToolEditor())),
                ),
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: Aurora(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 10, 22, 0),
                    child: Row(
                      children: [
                        CircleBtn(
                          icon: Icons.arrow_back_rounded,
                          onTap: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 16),
                        Text('Owner dashboard', style: T.h2),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Reveal(
                      child: Row(
                        children: [
                          _Kpi(
                            'Earnings',
                            app.earnings,
                            (v) => money(v.round()),
                            Icons.trending_up_rounded,
                            C.success,
                          ),
                          const SizedBox(width: 12),
                          _Kpi(
                            'Listings',
                            app.tools.length.toDouble(),
                            (v) => v.round().toString(),
                            Icons.inventory_2_rounded,
                            C.accent,
                          ),
                          const SizedBox(width: 12),
                          _Kpi(
                            'Pending',
                            app.pendingRequests.toDouble(),
                            (v) => v.round().toString(),
                            Icons.hourglass_top_rounded,
                            C.violet,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Glass(
                      radius: 20,
                      padding: const EdgeInsets.all(5),
                      child: Row(
                        children: [
                          for (int i = 0; i < 2; i++)
                            Expanded(
                              child: GestureDetector(
                                onTap: () => setState(() => _seg = i),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: _seg == i
                                        ? C.accentGradient
                                        : null,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Center(
                                    child: Text(
                                      ['My listings', 'Requests'][i],
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: _seg == i
                                            ? const Color(0xFF1A1000)
                                            : C.fg3,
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
                  const SizedBox(height: 14),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: _seg == 0
                          ? ListView.builder(
                              key: const ValueKey('listings'),
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(
                                22,
                                4,
                                22,
                                110,
                              ),
                              itemCount: app.tools.length,
                              itemBuilder: (_, i) => Reveal(
                                index: i % 8,
                                child: _ListingTile(app.tools[i]),
                              ),
                            )
                          : reqs.isEmpty
                          ? Center(
                              child: Text(
                                'No requests right now',
                                style: T.body,
                              ),
                            )
                          : ListView.builder(
                              key: const ValueKey('reqs'),
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(22, 4, 22, 40),
                              itemCount: reqs.length,
                              itemBuilder: (_, i) => Reveal(
                                index: i,
                                child: BookingCard(
                                  reqs[i],
                                  showActions: true,
                                  ownerMode: true,
                                ),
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
    );
  }
}

class _Kpi extends StatelessWidget {
  final String label;
  final double value;
  final String Function(double) fmt;
  final IconData icon;
  final Color color;
  const _Kpi(this.label, this.value, this.fmt, this.icon, this.color);
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [color.withValues(alpha: .22), color.withValues(alpha: .05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: color.withValues(alpha: .3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 12),
          CountUp(
            value: value,
            format: fmt,
            style: T.h2.copyWith(fontSize: 21),
          ),
          Text(label, style: T.small),
        ],
      ),
    ),
  );
}

class _ListingTile extends StatelessWidget {
  final Tool tool;
  const _ListingTile(this.tool);

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Dismissible(
      key: ValueKey('tool-${tool.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async =>
          await showDialog<bool>(
            context: context,
            builder: (c) => AlertDialog(
              backgroundColor: C.surface2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              title: Text('Delete "${tool.name}"?'),
              content: const Text('This listing will be removed permanently.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(c, false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(c, true),
                  child: const Text(
                    'Delete',
                    style: TextStyle(color: C.danger),
                  ),
                ),
              ],
            ),
          ) ??
          false,
      onDismissed: (_) {
        app.deleteTool(tool.id!);
        toast(
          context,
          'Listing deleted',
          icon: Icons.delete_rounded,
          color: C.danger,
        );
      },
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.only(right: 26),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: C.danger.withValues(alpha: .25),
          borderRadius: BorderRadius.circular(26),
        ),
        child: const Icon(Icons.delete_rounded, color: C.danger, size: 28),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: GestureDetector(
          onTap: () =>
              Navigator.push(context, slideRoute(ToolEditor(tool: tool))),
          child: Glass(
            radius: 26,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ToolVisual(tool: tool, size: 70),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tool.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${tool.category} · ${money(tool.price)}/day',
                        style: T.small,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tool.available ? 'Available' : 'Unavailable',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: tool.available ? C.success : C.danger,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: tool.available,
                  activeThumbColor: const Color(0xFF1A1000),
                  activeTrackColor: C.accent,
                  onChanged: (v) => app.saveTool(tool.copyWith(available: v)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
class ToolEditor extends StatefulWidget {
  final Tool? tool;
  const ToolEditor({super.key, this.tool});
  @override
  State<ToolEditor> createState() => _ToolEditorState();
}

class _ToolEditorState extends State<ToolEditor> {
  late final _name = TextEditingController(text: widget.tool?.name);
  late final _brand = TextEditingController(text: widget.tool?.brand);
  late final _desc = TextEditingController(text: widget.tool?.description);
  late final _price = TextEditingController(
    text: widget.tool?.price.toStringAsFixed(0),
  );
  late final _deposit = TextEditingController(
    text: widget.tool?.deposit.toStringAsFixed(0),
  );
  late final _loc = TextEditingController(
    text: widget.tool?.location ?? 'Downtown Hub',
  );
  late final _img = TextEditingController(text: widget.tool?.image);
  late String _cat = widget.tool?.category ?? categories.first;
  late String _icon = widget.tool?.icon ?? 'drill';
  late int _pal = widget.tool?.palette ?? 0;
  String? _error;

  Tool get _preview => Tool(
    name: _name.text,
    category: _cat,
    brand: _brand.text,
    description: '',
    icon: _icon,
    specs: '',
    location: '',
    image: _img.text.trim(),
    price: 0,
    deposit: 0,
    palette: _pal,
  );

  Future<void> _save() async {
    final price = double.tryParse(_price.text);
    if (_name.text.trim().isEmpty ||
        _brand.text.trim().isEmpty ||
        price == null ||
        price <= 0) {
      setState(
        () => _error = 'Name, brand and a valid daily price are required',
      );
      return;
    }
    final app = AppScope.of(context);
    final base = widget.tool;
    final t = Tool(
      id: base?.id,
      name: _name.text.trim(),
      category: _cat,
      brand: _brand.text.trim(),
      description: _desc.text.trim().isEmpty
          ? 'No description provided.'
          : _desc.text.trim(),
      icon: _icon,
      specs: base?.specs ?? 'Condition:Excellent;Includes:Standard accessories',
      location: _loc.text.trim().isEmpty ? 'Downtown Hub' : _loc.text.trim(),
      image: _img.text.trim(),
      price: price,
      deposit: double.tryParse(_deposit.text) ?? 0,
      rating: base?.rating ?? 5.0,
      reviews: base?.reviews ?? 0,
      palette: _pal,
      available: base?.available ?? true,
    );
    await app.saveTool(t);
    if (mounted) {
      Navigator.pop(context);
      toast(context, base == null ? 'Tool listed' : 'Changes saved');
    }
  }

  Widget _label(String s) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 8),
    child: Text(s, style: T.label),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Aurora(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(22, 10, 22, 40),
                children: [
                  Row(
                    children: [
                      CircleBtn(
                        icon: Icons.arrow_back_rounded,
                        onTap: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        widget.tool == null ? 'New listing' : 'Edit listing',
                        style: T.h2,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: Tilt3D(
                      maxAngle: .5,
                      builder: (_, t) => Floating(
                        amplitude: 5,
                        child: ToolVisual(tool: _preview, size: 170, tilt: t),
                      ),
                    ),
                  ),
                  _label('NAME'),
                  TextField(
                    controller: _name,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'e.g. Impact Drill Pro',
                    ),
                  ),
                  _label('BRAND'),
                  TextField(
                    controller: _brand,
                    decoration: const InputDecoration(hintText: 'e.g. DeWalt'),
                  ),
                  _label('CATEGORY'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final c in categories)
                        GestureDetector(
                          onTap: () => setState(() => _cat = c),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: _cat == c
                                  ? C.accent.withValues(alpha: .18)
                                  : C.fg.withValues(alpha: .05),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _cat == c ? C.accent : C.line,
                              ),
                            ),
                            child: Text(
                              c,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: _cat == c ? C.accent : C.fg2,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  _label('PRICE PER DAY  /  DEPOSIT (\$)'),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _price,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            hintText: 'Price',
                            prefixIcon: Icon(Icons.attach_money_rounded),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _deposit,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            hintText: 'Deposit',
                            prefixIcon: Icon(Icons.shield_outlined),
                          ),
                        ),
                      ),
                    ],
                  ),
                  _label('PICK-UP LOCATION'),
                  TextField(
                    controller: _loc,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.place_outlined),
                    ),
                  ),
                  _label('PHOTO URL (OPTIONAL)'),
                  TextField(
                    controller: _img,
                    onChanged: (_) => setState(() {}),
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      hintText: 'https://…/photo.jpg',
                      prefixIcon: Icon(Icons.image_outlined),
                    ),
                  ),
                  _label('DESCRIPTION'),
                  TextField(
                    controller: _desc,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText:
                          'Describe the tool, what is included, condition…',
                    ),
                  ),
                  _label('ICON'),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final e in toolIcons.entries)
                        GestureDetector(
                          onTap: () => setState(() => _icon = e.key),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: _icon == e.key
                                  ? C.accent.withValues(alpha: .18)
                                  : C.fg.withValues(alpha: .05),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _icon == e.key ? C.accent : C.line,
                              ),
                            ),
                            child: Icon(
                              e.value,
                              color: _icon == e.key ? C.accent : C.fg2,
                            ),
                          ),
                        ),
                    ],
                  ),
                  _label('COLOUR'),
                  Row(
                    children: [
                      for (int i = 0; i < palettes.length; i++)
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _pal = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              height: 38,
                              margin: const EdgeInsets.only(right: 6),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                gradient: LinearGradient(
                                  colors: [palettes[i][0], palettes[i][2]],
                                ),
                                border: Border.all(
                                  color: _pal == i
                                      ? Colors.white
                                      : Colors.transparent,
                                  width: 2.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(_error!, style: const TextStyle(color: C.danger)),
                  ],
                  const SizedBox(height: 26),
                  GradButton(
                    label: widget.tool == null
                        ? 'Publish listing'
                        : 'Save changes',
                    icon: Icons.check_rounded,
                    onTap: _save,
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
