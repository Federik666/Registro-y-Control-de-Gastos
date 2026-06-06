import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/movimiento.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('gastos.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();

    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE movimientos(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tipo TEXT NOT NULL,
        monto REAL NOT NULL,
        categoria TEXT NOT NULL,
        descripcion TEXT NOT NULL,
        fecha TEXT NOT NULL
      )
    ''');
  }

  // INSERTAR
  Future<int> insertarMovimiento(Movimiento movimiento) async {
    final db = await instance.database;

    return await db.insert('movimientos', movimiento.toMap());
  }

  // OBTENER TODOS
  Future<List<Movimiento>> obtenerMovimientos() async {
    final db = await instance.database;

    final result = await db.query('movimientos', orderBy: 'fecha DESC');

    return result.map((e) => Movimiento.fromMap(e)).toList();
  }

  // ACTUALIZAR
  Future<int> actualizarMovimiento(Movimiento movimiento) async {
    final db = await instance.database;

    return await db.update(
      'movimientos',
      movimiento.toMap(),
      where: 'id = ?',
      whereArgs: [movimiento.id],
    );
  }

  // ELIMINAR
  Future<int> eliminarMovimiento(int id) async {
    final db = await instance.database;

    return await db.delete('movimientos', where: 'id = ?', whereArgs: [id]);
  }

  // TOTAL INGRESOS
  Future<double> obtenerTotalIngresos() async {
    final db = await instance.database;

    final result = await db.rawQuery('''
      SELECT SUM(monto) as total
      FROM movimientos
      WHERE tipo = 'ingreso'
    ''');

    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  // TOTAL GASTOS
  Future<double> obtenerTotalGastos() async {
    final db = await instance.database;

    final result = await db.rawQuery('''
      SELECT SUM(monto) as total
      FROM movimientos
      WHERE tipo = 'gasto'
    ''');

    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  // SALDO DISPONIBLE
  Future<double> obtenerSaldo() async {
    final ingresos = await obtenerTotalIngresos();
    final gastos = await obtenerTotalGastos();

    return ingresos - gastos;
  }

  Future close() async {
    final db = await instance.database;

    db.close();
  }
}
