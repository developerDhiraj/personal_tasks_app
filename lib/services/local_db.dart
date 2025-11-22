import 'dart:convert';

import 'package:personal_task/models/task_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';


class TaskDatabase {
  static final TaskDatabase instance = TaskDatabase._init();
  static Database? _database;
  TaskDatabase._init();

    Future<Database> get database async {
      if (_database != null) return _database!;
      _database = await _initDB('task.db');
      return _database!;
    }

    Future<Database> _initDB(String filePath) async {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, filePath);
      return await openDatabase(path, version: 1, onCreate: _createDB);
    }

    Future _createDB(Database db, int version) async {
      await db.execute('''
      CREATE TABLE ${TaskFields.tableName}(
      ${TaskFields.id} INTEGER PRIMARY KEY AUTOINCREMENT,
      ${TaskFields.title} TEXT NOT NULL,
      ${TaskFields.isDone} INTEGER NOT NULL
      )
      ''');

      await db.execute('''
      CREATE TABLE user(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT
      )
      ''');
    }

    // Function to Save or Update User Data

    Future<void> saveUserData(String name) async {
      final db = await instance.database;
      final result = await db.query('user');
      if (result.isEmpty){
        await db.insert('user', {'name': name});
      } else {
        await db.update('user', {'name': name});
      }
      print("User data Saved : $name");

    }
    // Get User data

    Future<Map<String, dynamic>?>getUserData() async {
      final db = await instance.database;
      final result = await db.query('user');
      if (result.isNotEmpty){
        return result.first;
      }
      return null;
    }


    // Create
    Future<Task> create(Task task) async {
      final db = await instance.database;
      final id = await db.insert(TaskFields.tableName, task.toJson());
      return task.copy(id: id);
    }

    // Read one
    Future<Task?> readTask(int id) async {
      final db = await instance.database;
      final maps = await db.query(
        TaskFields.tableName,
        columns: TaskFields.values,
        where: '${TaskFields.id} = ?',
        whereArgs: [id]
      );
      if (maps.isNotEmpty){
        return Task.fromJson(maps.first);
      }else{
        return null;
      }
    }

    // Read All
    Future<List<Task>> readAllTask () async {
      final db = await instance.database;
      final result = await db.query(TaskFields.tableName);
      return result.map((json)=> Task.fromJson(json)).toList();
    }

    // Update
    Future<int> update(Task task) async {
      final db = await instance.database;
      return db.update(
          TaskFields.tableName,
          task.toJson(),
          where: '${TaskFields.id} = ?',
          whereArgs: [task.id]
      );
    }

    //Delete
    Future<int> delete(int id) async {
      final db = await  instance.database;
      return db.delete(
        TaskFields.tableName,
        where: '${TaskFields.id} = ?',
        whereArgs: [id],
      );
    }

    //Close
    Future close() async {
      final db = await instance.database;
      db.close();
    }

}
