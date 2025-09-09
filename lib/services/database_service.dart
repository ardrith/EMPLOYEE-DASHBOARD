import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/employee.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'employees.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE employees(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        position TEXT NOT NULL,
        department TEXT NOT NULL,
        joiningDate TEXT NOT NULL,
        isActive INTEGER NOT NULL,
        email TEXT NOT NULL,
        salary REAL NOT NULL
      )
    ''');

    await _insertSampleData(db);
  }

  Future<void> _insertSampleData(Database db) async {
    final sampleEmployees = [
      Employee(
        name: 'Ardrith',
        position: 'Senior Software Engineer',
        department: 'Engineering',
        joiningDate: DateTime(2018, 3, 15),
        isActive: true,
        email: 'ardrith@company.com',
        salary: 85000,
      ),
      Employee(
        name: 'Saniya',
        position: 'Product Manager',
        department: 'Product',
        joiningDate: DateTime(2017, 8, 22),
        isActive: true,
        email: 'sani@company.com',
        salary: 92000,
      ),
      Employee(
        name: 'Manoj',
        position: 'UX Designer',
        department: 'Design',
        joiningDate: DateTime(2021, 1, 10),
        isActive: true,
        email: 'manoj@company.com',
        salary: 72000,
      ),
      Employee(
        name: 'george john',
        position: 'Data Scientist',
        department: 'Analytics',
        joiningDate: DateTime(2019, 6, 5),
        isActive: true,
        email: 'itsmegeo@company.com',
        salary: 88000,
      ),
      Employee(
        name: 'David w',
        position: 'DevOps Engineer',
        department: 'Engineering',
        joiningDate: DateTime(2016, 11, 30),
        isActive: false,
        email: 'davidwilson@company.com',
        salary: 82000,
      ),
      Employee(
        name: 'Lisa mathew',
        position: 'HR Manager',
        department: 'Human Resources',
        joiningDate: DateTime(2015, 4, 18),
        isActive: true,
        email: 'lisathompson@company.com',
        salary: 75000,
      ),
      Employee(
        name: 'Anusree',
        position: 'Sales Director',
        department: 'Sales',
        joiningDate: DateTime(2023, 9, 12),
        isActive: true,
        email: 'anu123@company.com',
        salary: 95000,
      ),
      Employee(
        name: 'Akhil',
        position: 'Marketing Manager',
        department: 'Marketing',
        joiningDate: DateTime(2014, 7, 8),
        isActive: true,
        email: 'akhilkp@company.com',
        salary: 78000,
      ),
    ];

    for (Employee employee in sampleEmployees) {
      await db.insert('employees', employee.toMap());
    }
  }

  Future<List<Employee>> getAllEmployees() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('employees');
    return List.generate(maps.length, (i) => Employee.fromMap(maps[i]));
  }

  Future<int> insertEmployee(Employee employee) async {
    final db = await database;
    return await db.insert('employees', employee.toMap());
  }

  Future<int> updateEmployee(Employee employee) async {
    final db = await database;
    return await db.update(
      'employees',
      employee.toMap(),
      where: 'id = ?',
      whereArgs: [employee.id],
    );
  }

  Future<int> deleteEmployee(int id) async {
    final db = await database;
    return await db.delete('employees', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<String>> getDepartments() async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.rawQuery(
      'SELECT DISTINCT department FROM employees ORDER BY department'
    );
    return result.map((row) => row['department'] as String).toList();
  }
}