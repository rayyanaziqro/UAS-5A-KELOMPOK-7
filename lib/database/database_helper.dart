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
      return await openDatabase(filePath, version: 1, onCreate: _createDB);
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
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

    // Seed akun admin awal
    await db.insert('users', {
      'name': 'Admin WOPADEL',
      'email': 'admin@wopadel.id',
      'password': hashPassword('admin123'),
      'role': 'admin',
    });

    // Seed data lapangan awal
    await db.insert('courts', {
      'name': 'Court A - Panoramic',
      'description': 'Lapangan padel indoor kaca panoramic standar turnamen.',
      'price': 150000,
      'facilities': 'Lampu LED, Ruang Ganti, Air Mineral',
      'image': '',
      'status': 'Tersedia',
    });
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

  Future<bool> hasScheduleConflict({
    required int courtId,
    required String bookingDate,
    required String startTime,
    required String endTime,
  }) async {
    final db = await instance.database;
    final existing = await db.query(
      'bookings',
      where: "court_id = ? AND booking_date = ? AND status IN ('Pending', 'Confirmed')",
      whereArgs: [courtId, bookingDate],
    );

    final newStart = _parseHour(startTime);
    final newEnd = _parseHour(endTime);

    for (final row in existing) {
      final exStart = _parseHour(row['start_time'] as String);
      final exEnd = _parseHour(row['end_time'] as String);
      final overlap = (newStart < exEnd) && (newEnd > exStart);
      if (overlap) return true;
    }
    return false;
  }

  Future<int> createBooking(BookingModel booking) async {
    final db = await instance.database;
    final conflict = await hasScheduleConflict(
      courtId: booking.courtId,
      bookingDate: booking.bookingDate,
      startTime: booking.startTime,
      endTime: booking.endTime,
    );
    if (conflict) {
      throw Exception('Jadwal bentrok dengan pemesanan lain.');
    }
    return await db.insert('bookings', booking.toMap());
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
