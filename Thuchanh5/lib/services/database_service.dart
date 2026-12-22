import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../models/user_model.dart';

// Singleton: cả app chỉ có 1 đối tượng DatabaseService duy nhất
class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();
  DatabaseService._internal();

  Database? _db;

  Future<Database> get database async {
    _db ??= await initDatabase();
    return _db!;
  }

  // Định vị tệp users.db trong thư mục riêng của app và tạo bảng Users
  Future<Database> initDatabase() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/users.db';
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE Users (id TEXT PRIMARY KEY, name TEXT, email TEXT, age INTEGER)',
        );
      },
    );
  }

  Future<void> insertUser(UserModel user) async {
    final db = await database;
    await db.insert('Users', user.toMap());
  }

  Future<List<UserModel>> getUsers() async {
    final db = await database;
    final rows = await db.query('Users');
    return rows.map((row) => UserModel.fromJson(row)).toList();
  }

  Future<void> editUser(UserModel user) async {
    final db = await database;
    await db.update('Users', user.toMap(), where: 'id = ?', whereArgs: [user.id]);
  }

  Future<void> deleteUser(String id) async {
    final db = await database;
    await db.delete('Users', where: 'id = ?', whereArgs: [id]);
  }
}