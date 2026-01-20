import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../providers/luggage_provider.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;
  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('luggage_capacity_v1.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    return await openDatabase(join(dbPath, filePath), version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE bags (
        id TEXT PRIMARY KEY, name TEXT, model TEXT, 
        weightLimit REAL, emptyWeight REAL, -- Persisting Capacity
        weightUnit TEXT, place TEXT, start TEXT, end TEXT
      )
    ''');
    await db.execute('CREATE TABLE items (id TEXT PRIMARY KEY, bagId TEXT, name TEXT, weight REAL, quantity INTEGER, category TEXT, iconCode INTEGER)');
  }

  Future<void> insertBag(Bag bag) async {
    final db = await database;
    await db.insert('bags', {
      'id': bag.id, 'name': bag.name, 'model': bag.model, 
      'weightLimit': bag.weightLimit, 'emptyWeight': bag.emptyWeight,
      'weightUnit': bag.weightUnit, 'place': bag.place, 
      'start': bag.start.toIso8601String(), 'end': bag.end.toIso8601String()
    });
  }

  Future<List<Bag>> fetchBags() async {
    final db = await database;
    final maps = await db.query('bags');
    List<Bag> bags = [];
    for (var m in maps) {
      final bag = Bag(
        id: m['id'] as String, name: m['name'] as String, model: m['model'] as String?, 
        weightLimit: m['weightLimit'] as double, emptyWeight: m['emptyWeight'] as double,
        weightUnit: m['weightUnit'] as String, place: m['place'] as String?, 
        start: DateTime.parse(m['start'] as String), end: DateTime.parse(m['end'] as String)
      );
      final items = await db.query('items', where: 'bagId = ?', whereArgs: [bag.id]);
      bag.items.addAll(items.map((i) => BagItem(id: i['id'] as String, name: i['name'] as String, category: i['category'] as String, weight: i['weight'] as double, quantity: i['quantity'] as int, icon: IconData(i['iconCode'] as int, fontFamily: 'MaterialIcons'))));
      bags.add(bag);
    }
    return bags;
  }

  Future<void> deleteBag(String id) async {
    final db = await database;
    await db.delete('bags', where: 'id = ?', whereArgs: [id]);
    await db.delete('items', where: 'bagId = ?', whereArgs: [id]);
  }

  Future<void> insertItem(String bagId, BagItem item) async {
    final db = await database;
    await db.insert('items', {'id': item.id, 'bagId': bagId, 'name': item.name, 'weight': item.weight, 'quantity': item.quantity, 'category': item.category, 'iconCode': item.icon.codePoint});
  }

  Future<void> deleteItem(String id) async {
    final db = await database;
    await db.delete('items', where: 'id = ?', whereArgs: [id]);
  }
}