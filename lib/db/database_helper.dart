import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/memory.dart';
import '../models/medication.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  factory DatabaseHelper() => instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'kinnect.db');
    return openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE memories(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        imagePath TEXT NOT NULL,
        description TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE medications(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        time TEXT NOT NULL,
        imagePath TEXT,
        createdAt TEXT NOT NULL
      )
    ''');
  }

  // ── Memories ──────────────────────────────────────────────────────────────
  Future<int> insertMemory(Memory memory) async {
    final db = await database;
    return db.insert('memories', memory.toMap());
  }

  Future<List<Memory>> getMemories() async {
    final db = await database;
    final maps = await db.query('memories', orderBy: 'createdAt DESC');
    return maps.map(Memory.fromMap).toList();
  }

  Future<int> deleteMemory(int id) async {
    final db = await database;
    return db.delete('memories', where: 'id = ?', whereArgs: [id]);
  }

  // ── Medications ───────────────────────────────────────────────────────────
  Future<int> insertMedication(Medication medication) async {
    final db = await database;
    return db.insert('medications', medication.toMap());
  }

  Future<List<Medication>> getMedications() async {
    final db = await database;
    final maps = await db.query('medications', orderBy: 'createdAt DESC');
    return maps.map(Medication.fromMap).toList();
  }

  Future<int> deleteMedication(int id) async {
    final db = await database;
    return db.delete('medications', where: 'id = ?', whereArgs: [id]);
  }

  Future<Medication?> getFirstMedication() async {
    final db = await database;
    final maps = await db.query('medications', limit: 1);
    if (maps.isEmpty) return null;
    return Medication.fromMap(maps.first);
  }
}
