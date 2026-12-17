import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' show ConflictAlgorithm;

import '../models/models.dart';
import 'app_db.dart';

class AppState extends ChangeNotifier {
  AppUser? user;
  List<Tool> tools = [];
  List<Booking> bookings = [];
  Set<int> favs = {};
  bool ready = false;
  bool get light => C.light;
  final tab = ValueNotifier<int>(0);

  Future<void> init() async {
    final db = await AppDb.open();
    final kv = await db.query('kv', where: 'k = ?', whereArgs: ['uid']);
    if (kv.isNotEmpty) {
      final u = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [int.parse(kv.first['v'] as String)],
      );
      if (u.isNotEmpty) user = AppUser.fromMap(u.first);
    }
    final th = await db.query('kv', where: 'k = ?', whereArgs: ['theme']);
    if (th.isNotEmpty) C.light = th.first['v'] != 'dark';
    _applyChrome();
    await _reload();
    await Future.delayed(
      const Duration(milliseconds: 2300),
    ); // let the splash play
    ready = true;
    notifyListeners();
  }

  void _applyChrome() => SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: C.light ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: C.light
          ? Brightness.dark
          : Brightness.light,
    ),
  );

  Future<void> setLight(bool v) async {
    if (C.light == v) return;
    C.light = v;
    _applyChrome();
    final db = await AppDb.open();
    await db.insert('kv', {
      'k': 'theme',
      'v': v ? 'light' : 'dark',
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    notifyListeners();
  }

  Future<void> _reload() async {
    final db = await AppDb.open();
    tools = (await db.query(
      'tools',
      orderBy: 'id DESC',
    )).map(Tool.fromMap).toList();
    bookings = (await db.query(
      'bookings',
      orderBy: 'id DESC',
    )).map(Booking.fromMap).toList();
    if (user != null) {
      final f = await db.query(
        'favorites',
        where: 'userId = ?',
        whereArgs: [user!.id],
      );
      favs = f.map((e) => e['toolId'] as int).toSet();
    } else {
      favs = {};
    }
    notifyListeners();
  }

  Tool? toolById(int id) {
    for (final t in tools) {
      if (t.id == id) return t;
    }
    return null;
  }

  List<Booking> get myBookings =>
      bookings.where((b) => b.userId == user?.id).toList();
  double get mySpent => myBookings
      .where(
        (b) =>
            b.status != BookingStatus.cancelled &&
            b.status != BookingStatus.rejected,
      )
      .fold(0.0, (s, b) => s + b.total);
  int get pendingRequests =>
      bookings.where((b) => b.status == BookingStatus.pending).length;
  double get earnings => bookings
      .where(
        (b) =>
            b.status == BookingStatus.approved ||
            b.status == BookingStatus.completed,
      )
      .fold(0.0, (s, b) => s + b.total);

  // ---- auth -------------------------------------------------------------
  Future<String?> login(String email, String password) async {
    final db = await AppDb.open();
    final r = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email.trim().toLowerCase(), password],
    );
    if (r.isEmpty) return 'Incorrect email or password';
    user = AppUser.fromMap(r.first);
    await db.insert('kv', {
      'k': 'uid',
      'v': '${user!.id}',
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    tab.value = 0;
    await _reload();
    return null;
  }

  Future<String?> register(String name, String email, String password) async {
    final db = await AppDb.open();
    final e = email.trim().toLowerCase();
    final ex = await db.query('users', where: 'email = ?', whereArgs: [e]);
    if (ex.isNotEmpty) return 'An account with this email already exists';
    await db.insert(
      'users',
      AppUser(name: name.trim(), email: e, password: password).toMap()
        ..remove('id'),
    );
    return login(e, password);
  }

  Future<void> logout() async {
    final db = await AppDb.open();
    await db.delete('kv', where: 'k = ?', whereArgs: ['uid']);
    user = null;
    await _reload();
  }

  Future<void> resetDemo() async {
    await AppDb.reset();
    user = null;
    await _reload();
  }

  // ---- favourites -------------------------------------------------------
  Future<void> toggleFav(int toolId) async {
    final db = await AppDb.open();
    if (favs.contains(toolId)) {
      favs.remove(toolId);
      await db.delete(
        'favorites',
        where: 'userId = ? AND toolId = ?',
        whereArgs: [user!.id, toolId],
      );
    } else {
      favs.add(toolId);
      await db.insert('favorites', {
        'userId': user!.id,
        'toolId': toolId,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    notifyListeners();
  }

  // ---- tools (owner panel) ---------------------------------------------
  Future<void> saveTool(Tool t) async {
    final db = await AppDb.open();
    if (t.id == null) {
      await db.insert('tools', t.toMap()..remove('id'));
    } else {
      await db.update(
        'tools',
        t.toMap()..remove('id'),
        where: 'id = ?',
        whereArgs: [t.id],
      );
    }
    await _reload();
  }

  Future<void> deleteTool(int id) async {
    final db = await AppDb.open();
    await db.delete('tools', where: 'id = ?', whereArgs: [id]);
    await db.delete('favorites', where: 'toolId = ?', whereArgs: [id]);
    await _reload();
  }

  // ---- bookings ---------------------------------------------------------
  Future<String?> createBooking(
    Tool tool,
    DateTimeRange range,
    double total,
    String pay,
  ) async {
    final clash = bookings.any(
      (x) =>
          x.toolId == tool.id &&
          (x.status == BookingStatus.pending ||
              x.status == BookingStatus.approved) &&
          !range.end.isBefore(x.start) &&
          !range.start.isAfter(x.end),
    );
    if (clash) return "This tool is already requested for those dates";
    final db = await AppDb.open();
    final b = Booking(
      userId: user!.id!,
      toolId: tool.id!,
      start: range.start,
      end: range.end,
      days: range.duration.inDays + 1,
      total: total,
      status: BookingStatus.pending,
      payMethod: pay,
      createdAt: DateTime.now(),
    );
    await db.insert('bookings', b.toMap()..remove('id'));
    await _reload();
    return null;
  }

  Future<void> setStatus(Booking b, BookingStatus s) async {
    final db = await AppDb.open();
    await db.update(
      'bookings',
      {'status': s.name},
      where: 'id = ?',
      whereArgs: [b.id],
    );
    await _reload();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
