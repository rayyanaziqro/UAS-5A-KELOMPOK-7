import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/user.dart';
import '../models/court.dart';
import '../models/booking.dart';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('wopadel.db');
    return _database!;
  }

  String hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  Future<Database> _initDB(String filePath) async {
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
      return await openDatabase(
        filePath,
        version: 2,
        onCreate: _createDB,
        onUpgrade: _upgradeDB,
      );
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE courts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        price INTEGER NOT NULL,
        facilities TEXT NOT NULL,
        image TEXT,
        status TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE bookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        court_id INTEGER NOT NULL,
        booking_date TEXT NOT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT NOT NULL,
        total_price INTEGER NOT NULL,
        status TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id),
        FOREIGN KEY (court_id) REFERENCES courts (id)
      )
    ''');

    await db.insert('users', {
      'name': 'Admin WOPADEL',
      'email': 'admin@wopadel.id',
      'password': hashPassword('admin123'),
      'role': 'admin',
    });

    await _seedDefaultCourts(db);
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.update(
        'courts',
        {'name': 'Court A', 'image': 'asets/image/lapangana.jpg'},
        where: 'name = ?',
        whereArgs: ['Court A - Panoramic'],
      );
      await _seedDefaultCourts(db);
    }
  }

  Future<void> _seedDefaultCourts(DatabaseExecutor db) async {
    final defaults = [
      {
        'name': 'Court A',
        'description': 'Lapangan padel indoor kaca panoramic standar turnamen.',
        'price': 150000,
        'facilities': 'Indoor - Premium • Lampu LED, Ruang Ganti, Air Mineral',
        'image': 'asets/image/lapangana.jpg',
        'status': 'Tersedia',
      },
      {
        'name': 'Court B',
        'description':
            'Lapangan padel indoor premium dengan pencahayaan merata.',
        'price': 150000,
        'facilities': 'Indoor - Premium • Lampu LED, Ruang Ganti',
        'image': 'asets/image/lapanganb.jpg',
        'status': 'Tersedia',
      },
      {
        'name': 'Court C',
        'description': 'Lapangan padel outdoor untuk permainan santai.',
        'price': 100000,
        'facilities': 'Outdoor - Standard • Area terbuka',
        'image': 'asets/image/lapanganc.jpg',
        'status': 'Tersedia',
      },
    ];

    for (final court in defaults) {
      final existing = await db.query(
        'courts',
        where: 'name = ?',
        whereArgs: [court['name']],
        limit: 1,
      );
      if (existing.isEmpty) {
        await db.insert('courts', court);
      }
    }
  }

  Future<UserModel?> loginUser(String email, String password) async {
    final db = await instance.database;
    final hashed = hashPassword(password);
    final res = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email.trim(), hashed],
    );
    if (res.isEmpty) return null;
    return UserModel.fromMap(res.first);
  }

  Future<int> registerUser(String name, String email, String password) async {
    final db = await instance.database;
    final existing = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim()],
    );
    if (existing.isNotEmpty) {
      throw Exception('Email sudah terdaftar.');
    }
    return await db.insert('users', {
      'name': name.trim(),
      'email': email.trim(),
      'password': hashPassword(password),
      'role': 'user',
    });
  }

  Future<List<CourtModel>> getAllCourts() async {
    final db = await instance.database;
    final res = await db.query('courts', orderBy: 'id ASC');
    return res.map((e) => CourtModel.fromMap(e)).toList();
  }

  Future<CourtModel?> getCourtById(int courtId) async {
    final db = await instance.database;
    final rows = await db.query(
      'courts',
      where: 'id = ?',
      whereArgs: [courtId],
      limit: 1,
    );
    return rows.isEmpty ? null : CourtModel.fromMap(rows.first);
  }

  Future<int> insertCourt(CourtModel court) async {
    final db = await instance.database;
    return await db.insert('courts', court.toMap());
  }

  Future<int> updateCourt(CourtModel court) async {
    final db = await instance.database;
    return await db.update(
      'courts',
      court.toMap(),
      where: 'id = ?',
      whereArgs: [court.id],
    );
  }

  Future<int> deleteCourt(int id) async {
    final db = await instance.database;
    return await db.delete('courts', where: 'id = ?', whereArgs: [id]);
  }

  int _parseHour(String hhmm) => int.parse(hhmm.split(':').first);

  int _parseEndHour(String hhmm, int startHour) {
    final hour = _parseHour(hhmm);
    return hour == 0 && startHour > 0 ? 24 : hour;
  }

  Future<bool> hasScheduleConflict({
    required int courtId,
    required String bookingDate,
    required String startTime,
    required String endTime,
  }) async {
    final db = await instance.database;
    return _hasScheduleConflict(
      db,
      courtId: courtId,
      bookingDate: bookingDate,
      startTime: startTime,
      endTime: endTime,
    );
  }

  Future<bool> _hasScheduleConflict(
    DatabaseExecutor db, {
    required int courtId,
    required String bookingDate,
    required String startTime,
    required String endTime,
  }) async {
    final existing = await db.query(
      'bookings',
      where: "court_id = ? AND booking_date = ? AND status IN ('Pending', 'Confirmed')",
      whereArgs: [courtId, bookingDate],
    );
    final newStart = _parseHour(startTime);
    final newEnd = _parseEndHour(endTime, newStart);

    for (final row in existing) {
      final exStart = _parseHour(row['start_time'] as String);
      final exEnd = _parseEndHour(row['end_time'] as String, exStart);
      if (newStart < exEnd && newEnd > exStart) return true;
    }
    return false;
  }

  Future<int> createBooking(BookingModel booking) async {
    final ids = await createBookings([booking]);
    return ids.first;
  }

  Future<List<int>> createBookings(List<BookingModel> bookings) async {
    if (bookings.isEmpty) return [];
    final db = await instance.database;
    return db.transaction((transaction) async {
      final ids = <int>[];
      for (final booking in bookings) {
        final conflict = await _hasScheduleConflict(
          transaction,
          courtId: booking.courtId,
          bookingDate: booking.bookingDate,
          startTime: booking.startTime,
          endTime: booking.endTime,
        );
        if (conflict) {
          throw Exception('Jadwal bentrok dengan pemesanan lain.');
        }
        ids.add(await transaction.insert('bookings', booking.toMap()));
      }
      return ids;
    });
  }

  Future<List<BookingModel>> getUserBookings(int userId) async {
    final db = await instance.database;
    final res = await db.rawQuery(
      '''
      SELECT b.*, c.name AS court_name, u.name AS user_name
      FROM bookings b
      JOIN courts c ON b.court_id = c.id
      JOIN users u ON b.user_id = u.id
      WHERE b.user_id = ?
      ORDER BY b.id DESC
    ''',
      [userId],
    );
    return res.map((e) => BookingModel.fromMap(e)).toList();
  }

  Future<List<BookingModel>> getAllBookings() async {
    final db = await instance.database;
    final res = await db.rawQuery('''
      SELECT b.*, c.name AS court_name, u.name AS user_name
      FROM bookings b
      JOIN courts c ON b.court_id = c.id
      JOIN users u ON b.user_id = u.id
      ORDER BY b.id DESC
    ''');
    return res.map((e) => BookingModel.fromMap(e)).toList();
  }

  Future<List<BookingModel>> getBookingsForCourtDate({
    required int courtId,
    required String bookingDate,
  }) async {
    final db = await instance.database;
    final res = await db.rawQuery(
      '''
      SELECT b.*, c.name AS court_name, u.name AS user_name
      FROM bookings b
      JOIN courts c ON b.court_id = c.id
      JOIN users u ON b.user_id = u.id
      WHERE b.court_id = ? AND b.booking_date = ?
      ORDER BY b.start_time ASC
      ''',
      [courtId, bookingDate],
    );
    return res.map((e) => BookingModel.fromMap(e)).toList();
  }

  Future<int> updateBookingStatus(int bookingId, String status) async {
    final db = await instance.database;
    return await db.update(
      'bookings',
      {'status': status},
      where: 'id = ?',
      whereArgs: [bookingId],
    );
  }
}
