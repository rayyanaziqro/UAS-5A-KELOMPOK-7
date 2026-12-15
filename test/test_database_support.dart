import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:wopadel/database/database_helper.dart';

void initializeTestDatabaseFactory() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
}

Future<int> resetTestDatabaseAndCreateUser() async {
  final database = await DatabaseHelper.instance.database;
  await database.delete('bookings');
  await database.delete('users', where: 'role != ?', whereArgs: ['admin']);
  return DatabaseHelper.instance.registerUser(
    'Test Customer',
    'customer@example.com',
    'test-password',
  );
}
