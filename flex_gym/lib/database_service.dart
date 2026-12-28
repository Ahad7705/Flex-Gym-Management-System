import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  DatabaseService._();

  static final DatabaseService instance = DatabaseService._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'flex_gym.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE members (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            email TEXT NOT NULL,
            phone TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE memberships (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            member_name TEXT NOT NULL,
            membership_type TEXT NOT NULL,
            months INTEGER NOT NULL,
            monthly_fee REAL NOT NULL,
            total_fee REAL NOT NULL
          )
        ''');
      },
    );
  }

  // INSERT MEMBER
  Future<int> insertMember(
      String name,
      String email,
      String phone,
      ) async {
    final db = await database;

    return await db.insert('members', {
      'name': name,
      'email': email,
      'phone': phone,
    });
  }

  // VIEW MEMBERS
  Future<List<Map<String, dynamic>>> getMembers() async {
    final db = await database;

    return await db.query(
      'members',
      orderBy: 'id DESC',
    );
  }

  // UPDATE MEMBER
  Future<int> updateMember(
      int id,
      String name,
      String email,
      String phone,
      ) async {
    final db = await database;

    return await db.update(
      'members',
      {
        'name': name,
        'email': email,
        'phone': phone,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // DELETE MEMBER
  Future<int> deleteMember(int id) async {
    final db = await database;

    return await db.delete(
      'members',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // INSERT MEMBERSHIP
  Future<int> insertMembership(
      String memberName,
      String membershipType,
      int months,
      double monthlyFee,
      double totalFee,
      ) async {
    final db = await database;

    return await db.insert('memberships', {
      'member_name': memberName,
      'membership_type': membershipType,
      'months': months,
      'monthly_fee': monthlyFee,
      'total_fee': totalFee,
    });
  }

  // VIEW MEMBERSHIPS
  Future<List<Map<String, dynamic>>> getMemberships() async {
    final db = await database;

    return await db.query(
      'memberships',
      orderBy: 'id DESC',
    );
  }

  // UPDATE MEMBERSHIP
  Future<int> updateMembership(
      int id,
      String memberName,
      String membershipType,
      int months,
      double monthlyFee,
      double totalFee,
      ) async {
    final db = await database;

    return await db.update(
      'memberships',
      {
        'member_name': memberName,
        'membership_type': membershipType,
        'months': months,
        'monthly_fee': monthlyFee,
        'total_fee': totalFee,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // DELETE MEMBERSHIP
  Future<int> deleteMembership(int id) async {
    final db = await database;

    return await db.delete(
      'memberships',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // TOTAL MEMBERS
  Future<int> getTotalMembers() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM members',
    );

    return (result.first['total'] as num).toInt();
  }

  // TOTAL MEMBERSHIPS
  Future<int> getTotalMemberships() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM memberships',
    );

    return (result.first['total'] as num).toInt();
  }

  // TOTAL REVENUE
  Future<double> getTotalRevenue() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT SUM(total_fee) AS total FROM memberships',
    );

    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }
}
