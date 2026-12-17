import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/models.dart';

/// Offline SQLite database (sqflite). Works on Android/iOS natively and on
/// Windows/Linux/macOS through sqflite_common_ffi.
class AppDb {
  static Database? _db;

  static Future<Database> open() async {
    if (_db != null) return _db!;
    if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    final path = p.join(await getDatabasesPath(), 'tool_rental.db');
    _db = await openDatabase(
      path,
      version: 2,
      onUpgrade: (db, o, n) async {
        if (o < 2)
          await db.execute(
            "ALTER TABLE tools ADD COLUMN image TEXT NOT NULL DEFAULT ''",
          );
      },
      onCreate: (db, v) async {
        await db.execute('''CREATE TABLE users(
          id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL,
          email TEXT NOT NULL UNIQUE, password TEXT NOT NULL)''');
        await db.execute(
          '''CREATE TABLE tools(
          id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, category TEXT NOT NULL,
          brand TEXT NOT NULL, description TEXT NOT NULL, icon TEXT NOT NULL, specs TEXT NOT NULL,
          location TEXT NOT NULL, image TEXT NOT NULL DEFAULT '', price REAL NOT NULL, deposit REAL NOT NULL, rating REAL NOT NULL,
          reviews INTEGER NOT NULL, palette INTEGER NOT NULL, available INTEGER NOT NULL)''',
        );
        await db.execute(
          '''CREATE TABLE bookings(
          id INTEGER PRIMARY KEY AUTOINCREMENT, userId INTEGER NOT NULL, toolId INTEGER NOT NULL,
          start TEXT NOT NULL, end TEXT NOT NULL, days INTEGER NOT NULL, total REAL NOT NULL,
          status TEXT NOT NULL, payMethod TEXT NOT NULL, createdAt TEXT NOT NULL)''',
        );
        await db.execute(
          '''CREATE TABLE favorites(
          userId INTEGER NOT NULL, toolId INTEGER NOT NULL, PRIMARY KEY(userId, toolId))''',
        );
        await db.execute('CREATE TABLE kv(k TEXT PRIMARY KEY, v TEXT)');
        await _seed(db);
      },
    );
    await _applyImages(_db!);
    return _db!;
  }

  static Future<void> _seed(Database db) async {
    await db.insert(
      'users',
      const AppUser(
        name: 'Demo User',
        email: 'demo@toolrent.com',
        password: 'demo123',
      ).toMap()..remove('id'),
    );
    final batch = db.batch();
    for (final t in seedTools) {
      batch.insert('tools', t.toMap()..remove('id'));
    }
    await batch.commit(noResult: true);
    await _applyImages(db);
  }

  /// Wipes and re-seeds every table.
  static Future<void> reset() async {
    final db = await open();
    for (final t in ['users', 'tools', 'bookings', 'favorites', 'kv']) {
      await db.delete(t);
    }
    await db.delete('sqlite_sequence');
    await _seed(db);
  }

  static const seedTools = <Tool>[
    Tool(
      name: 'Impact Drill Pro 20V',
      category: 'Power Tools',
      brand: 'DeWalt',
      icon: 'drill',
      description:
          'Brushless hammer drill with two 5Ah batteries and a fast charger. Handles masonry, wood and steel with ease — ideal for weekend renovations and site work.',
      specs:
          'Power:20V Brushless;Torque:95 Nm;Speed:0-2,000 RPM;Weight:1.7 kg;Includes:2 batteries + case',
      location: 'Downtown Hub',
      price: 14,
      deposit: 60,
      rating: 4.9,
      reviews: 312,
      palette: 0,
    ),
    Tool(
      name: 'Angle Grinder 900W',
      category: 'Power Tools',
      brand: 'Bosch',
      icon: 'grinder',
      description:
          'Compact 125 mm grinder for cutting, grinding and polishing metal and stone. Includes guard, side handle and two spare discs.',
      specs:
          'Power:900 W;Disc:125 mm;Speed:11,000 RPM;Weight:1.9 kg;Includes:Guard + 2 discs',
      location: 'Westside Garage',
      price: 11,
      deposit: 45,
      rating: 4.7,
      reviews: 188,
      palette: 1,
    ),
    Tool(
      name: 'Rotary Hammer SDS+',
      category: 'Heavy Duty',
      brand: 'Makita',
      icon: 'hammer',
      description:
          'Professional SDS-Plus rotary hammer for concrete drilling and light chiselling. Anti-vibration handle keeps long jobs comfortable.',
      specs:
          'Power:1,100 W;Impact:3.2 J;Chuck:SDS-Plus;Weight:3.4 kg;Includes:3 bits + chisel',
      location: 'Downtown Hub',
      price: 22,
      deposit: 100,
      rating: 4.8,
      reviews: 144,
      palette: 2,
    ),
    Tool(
      name: 'Circular Saw 1500W',
      category: 'Power Tools',
      brand: 'Makita',
      icon: 'saw',
      description:
          'Precision 185 mm circular saw with laser guide and bevel cuts up to 45°. Perfect for decking, framing and sheet goods.',
      specs:
          'Power:1,500 W;Blade:185 mm;Bevel:0-45°;Weight:3.9 kg;Includes:2 blades',
      location: 'Riverside Depot',
      price: 16,
      deposit: 70,
      rating: 4.6,
      reviews: 97,
      palette: 3,
    ),
    Tool(
      name: 'Pressure Washer 2200 PSI',
      category: 'Cleaning',
      brand: 'Kärcher',
      icon: 'water',
      description:
          'Blast away grime from patios, cars and fences. Comes with 5 m hose, turbo nozzle and detergent tank.',
      specs:
          'Pressure:2,200 PSI;Flow:6.5 L/min;Hose:5 m;Weight:12 kg;Includes:Turbo nozzle',
      location: 'Westside Garage',
      price: 28,
      deposit: 90,
      rating: 4.8,
      reviews: 256,
      palette: 4,
    ),
    Tool(
      name: 'Cordless Lawn Mower',
      category: 'Garden',
      brand: 'Ryobi',
      icon: 'mower',
      description:
          '40V self-propelled mower with 46 cm deck and 60 L grass bag. Quiet, clean and strong enough for large lawns.',
      specs:
          'Battery:40V 6Ah;Deck:46 cm;Runtime:55 min;Weight:21 kg;Includes:Charger + bag',
      location: 'Greenfield Co-op',
      price: 24,
      deposit: 80,
      rating: 4.5,
      reviews: 121,
      palette: 5,
    ),
    Tool(
      name: 'Hedge Trimmer 60cm',
      category: 'Garden',
      brand: 'Stihl',
      icon: 'trimmer',
      description:
          'Lightweight, razor-sharp dual-action blades for tidy hedges. Low vibration and a rotating rear handle.',
      specs:
          'Blade:60 cm;Cut:24 mm;Battery:36V;Weight:3.1 kg;Includes:Blade cover',
      location: 'Greenfield Co-op',
      price: 12,
      deposit: 40,
      rating: 4.4,
      reviews: 74,
      palette: 5,
    ),
    Tool(
      name: 'Airless Paint Sprayer',
      category: 'Painting',
      brand: 'Graco',
      icon: 'paint',
      description:
          'Get a flawless finish on walls, ceilings and fences in a fraction of the time. Includes 7 m hose and 2 tips.',
      specs:
          'Pressure:3,000 PSI;Flow:1.2 L/min;Hose:7 m;Weight:9.5 kg;Includes:2 spray tips',
      location: 'Riverside Depot',
      price: 30,
      deposit: 110,
      rating: 4.7,
      reviews: 83,
      palette: 6,
    ),
    Tool(
      name: 'Laser Level 360°',
      category: 'Measuring',
      brand: 'Leica',
      icon: 'level',
      description:
          'Self-levelling green-beam laser projecting a full 360° line. Visible up to 30 m with a tripod included.',
      specs:
          'Range:30 m;Accuracy:±0.3 mm/m;Beam:Green 360°;Weight:0.9 kg;Includes:Tripod + case',
      location: 'Downtown Hub',
      price: 18,
      deposit: 85,
      rating: 4.9,
      reviews: 201,
      palette: 7,
    ),
    Tool(
      name: 'Tile Cutter Wet Saw',
      category: 'Heavy Duty',
      brand: 'Rubi',
      icon: 'tile',
      description:
          'Water-cooled diamond blade saw giving dust-free, chip-free cuts on porcelain, ceramic and natural stone.',
      specs:
          'Power:800 W;Blade:200 mm;Cut:Up to 60 cm;Weight:14 kg;Includes:Diamond blade',
      location: 'Westside Garage',
      price: 26,
      deposit: 95,
      rating: 4.6,
      reviews: 66,
      palette: 1,
    ),
    Tool(
      name: 'Mechanic Socket Set 120pc',
      category: 'Hand Tools',
      brand: 'Snap-on',
      icon: 'wrench',
      description:
          'Complete metric and imperial socket set with ratchets, extensions and hex keys in a rugged case.',
      specs:
          'Pieces:120;Drive:1/4", 3/8", 1/2";Finish:Chrome vanadium;Weight:6.2 kg;Includes:Hard case',
      location: 'Riverside Depot',
      price: 9,
      deposit: 50,
      rating: 4.8,
      reviews: 149,
      palette: 2,
    ),
    Tool(
      name: 'Portable Generator 3kW',
      category: 'Heavy Duty',
      brand: 'Honda',
      icon: 'power',
      description:
          'Whisper-quiet inverter generator for events, sites and emergencies. Delivers clean power for sensitive electronics.',
      specs: 'Output:3,000 W;Fuel:Petrol;Runtime:8 h;Noise:58 dB;Weight:26 kg',
      location: 'Greenfield Co-op',
      price: 45,
      deposit: 150,
      rating: 4.9,
      reviews: 233,
      palette: 3,
    ),
  ];
}

/// Real photos (Wikimedia Commons, CC-licensed) keyed by sample tool name.
/// Tools without an entry keep the 3D icon.
const _wm = 'https://commons.wikimedia.org/wiki/Special:FilePath/';
const seedImages = <String, String>{
  'Impact Drill Pro 20V': '${_wm}Cordless_Drill_-_unbranded.jpg?width=700',
  'Angle Grinder 900W': '${_wm}AngleGrinder.jpg?width=700',
  'Rotary Hammer SDS+':
      '${_wm}Dowen_Pagio_SDS_Plus_1100W_rotomartillo.jpg?width=700',
  'Circular Saw 1500W':
      '${_wm}Makita_5703R_Circular_Saw_(4887721500).jpg?width=700',
  'Pressure Washer 2200 PSI': '${_wm}KARCHER_5_85.jpg?width=700',
  'Cordless Lawn Mower': '${_wm}Kosilica_photo_Moma_SM.jpg?width=700',
  'Hedge Trimmer 60cm': '${_wm}Cordless_electric_hedge_trimmer_2.jpg?width=700',
  'Airless Paint Sprayer':
      '${_wm}Pompa-Airless-TECNOVER-Testarossa-Superquattromila.jpg?width=700',
  'Tile Cutter Wet Saw': '${_wm}Fliesenschneider-HighLine.jpg?width=700',
  'Mechanic Socket Set 120pc': '${_wm}Socket_wrench_and_sockets.JPG?width=700',
  'Portable Generator 3kW':
      '${_wm}Navigator_2026-08-12_Navigator_NG2000_02.jpg?width=700',
};

Future<void> _applyImages(Database db) async {
  final b = db.batch();
  seedImages.forEach(
    (name, url) => b.update(
      'tools',
      {'image': url},
      where: 'name = ? AND image = ?',
      whereArgs: [name, ''],
    ),
  );
  await b.commit(noResult: true);
}
