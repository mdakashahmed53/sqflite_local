import 'package:local_storage/Model/task_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

class TaskDatabase {
  static Database? _database;

  static Future<Database> getDB() async {
    if (_database != null) return _database!;

    _database = await openDatabase(
      p.join(await getDatabasesPath(), 'tasks.db'),
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE tasks(id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT, isDone INTEGER)',
        );
      },
      version: 2,
    );
    return _database!;
  }

  // get database
  static Future<void> insertTask(TaskModel task) async {
    final db = await getDB();
    db.insert(
      'tasks',
      task.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // read method

  static Future<List<TaskModel>> getTask() async {
    final db = await getDB();
    final List<Map<String, dynamic>> maps = await db.query('tasks');
    return List.generate(maps.length, (i) => TaskModel.fromMap(maps[i]));
  }

  // delete method

  static Future<void> deleteTask(int id) async {
    final db = await getDB();
    db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  // toggle update

  static Future<void> toggleTaskUpdate(TaskModel task) async {
    final db = await getDB();
    db.update('tasks', task.toMap(), where: 'id = ?', whereArgs: [task.id]);
  }

  // task update

  static Future<void> updateTask(TaskModel task) async {
    final db = await getDB();
    await db.update('tasks', task.toMap(), where: 'id=?', whereArgs: [task.id]);
  }
}
