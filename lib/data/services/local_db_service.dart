



import 'package:chat_nest/data/models/user_model.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class LocalDbService {
  LocalDbService._();
  static final LocalDbService instance=LocalDbService._();

  static const String _dbName='chat_nest.db';
  static const String _table='users';


  Database? _db;

//CREATE DATABASE

  Future<Database> get database async {
      return _db ??=await openDatabase(
        join(await getDatabasesPath(), _dbName),
        version: 1,
        onCreate: (db, version)=> db.execute('''
          CREATE TABLE $_table(
          uid TEXT PRIMARY KEY,
          name TEXT NOT NULL, 
          email TEXT NOT NULL,
          isOnline INTEGER NOT NULL,
          createdAt INTEGER NOT NULL,
          lastSeen INTEGER NOT NULL
          )
          '''
          ),

      );
  }

// Store Data

Future<void> saveUser(UserModel user) async{
  final db=await database;
  final map=user.toMap();

  map['isOnline']=user.isOnline?1:0;
await db.transaction((txn) async {
  await txn.delete(_table);
  await txn.insert(_table, map);
});

}




// Get Data (koi user saved na ho to null)

Future<UserModel?> getUser() async{
  final db=await database;
  final rows=await db.query(_table, limit: 1);
  return rows.isEmpty ? null : UserModel.fromMap(rows.first);
}


// Clear Data (logout)

Future<void> clearUser() async{
  final db=await database;
  await db.delete(_table);
}


}