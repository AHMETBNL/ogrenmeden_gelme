import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/flashcard.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('flashcards.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const integerType = 'INTEGER NOT NULL';

    await db.execute('''
CREATE TABLE flashcards (
  id $idType,
  question $textType,
  answer $textType,
  level $integerType,
  nextReviewTime $textType,
  createdAt $textType,
  totalReviews $integerType DEFAULT 0,
  correctReviews $integerType DEFAULT 0
  )
''');
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      try {
        await db.execute('ALTER TABLE flashcards ADD COLUMN totalReviews INTEGER DEFAULT 0');
      } catch (e) {
        print("totalReviews might already exist: $e");
      }
      try {
        await db.execute('ALTER TABLE flashcards ADD COLUMN correctReviews INTEGER DEFAULT 0');
      } catch (e) {
        print("correctReviews might already exist: $e");
      }
    }
  }

  Future<Flashcard> create(Flashcard flashcard) async {
    final db = await instance.database;
    final id = await db.insert('flashcards', flashcard.toMap());
    return flashcard.copyWith(id: id);
  }

  Future<Flashcard> readFlashcard(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'flashcards',
      columns: ['id', 'question', 'answer', 'level', 'nextReviewTime', 'createdAt', 'totalReviews', 'correctReviews'],
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Flashcard.fromMap(maps.first);
    } else {
      throw Exception('ID $id not found');
    }
  }

  Future<List<Flashcard>> readAllFlashcards() async {
    final db = await instance.database;
    final orderBy = 'nextReviewTime ASC';
    final result = await db.query('flashcards', orderBy: orderBy);
    return result.map((json) => Flashcard.fromMap(json)).toList();
  }

  Future<List<Flashcard>> readDueFlashcards() async {
    final db = await instance.database;
    final now = DateTime.now().toIso8601String();
    final result = await db.query(
      'flashcards',
      where: 'nextReviewTime <= ?',
      whereArgs: [now],
      orderBy: 'nextReviewTime ASC',
    );
    return result.map((json) => Flashcard.fromMap(json)).toList();
  }

  Future<int> update(Flashcard flashcard) async {
    final db = await instance.database;
    return db.update(
      'flashcards',
      flashcard.toMap(),
      where: 'id = ?',
      whereArgs: [flashcard.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete(
      'flashcards',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
