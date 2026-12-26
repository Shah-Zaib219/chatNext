import 'package:chat_nest/data/models/user_model.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

// Phone ke andar SQLite database.
// Is mein sirf ek row hoti hai: jo user abhi logged in hai.
class LocalDbService {
  static Database? _db;

  // Database kholo. Pehli dafa khulne par users table banti hai.
  static Future<Database> getDb() async {
    if (_db != null) return _db!;

    final path = join(await getDatabasesPath(), 'chat_nest.db');
    _db = await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE users ('
          'uid TEXT PRIMARY KEY, '
          'name TEXT, '
          'email TEXT, '
          'isOnline INTEGER, '
          'createdAt INTEGER, '
          'lastSeen INTEGER, '
          'fcmToken TEXT)',
        );
      },
      // Purane version wale phones mein fcmToken column add karo
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE users ADD COLUMN fcmToken TEXT');
        }
      },
    );
    return _db!;
  }

  // User save karo (purana user pehle hata do)
  static Future<void> saveUser(UserModel user) async {
    final db = await getDb();
    final data = user.toMap();
    data['isOnline'] = user.isOnline ? 1 : 0; // SQLite mein bool nahi hota
    await db.delete('users');
    await db.insert('users', data);
  }

  // Saved user lao (koi na ho to null)
  static Future<UserModel?> getUser() async {
    final db = await getDb();
    final rows = await db.query('users');
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  // Logout par user hata do
  static Future<void> clearUser() async {
    final db = await getDb();
    await db.delete('users');
  }
}
