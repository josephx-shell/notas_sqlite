import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'nota.dart';

/// Único lugar de la app que habla con SQLite.
class NotasDb {
  static Database? _db;

  /// Abre la base la primera vez y después reutiliza la misma conexión.
  static Future<Database> _abrir() async {
    if (_db != null) return _db!;
    final ruta = join(await getDatabasesPath(), 'notas.db');
    _db = await openDatabase(ruta, version: 1, onCreate: _crearTabla);
    return _db!;
  }

  /// Solo se ejecuta cuando el archivo notas.db todavía no existe.
  static Future<void> _crearTabla(Database db, int version) async {
    await db.execute('''
      CREATE TABLE notas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT NOT NULL,
        contenido TEXT NOT NULL,
        fecha INTEGER NOT NULL,
        importante INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  static Future<int> crear(Nota nota) async {
    final db = await _abrir();
    return db.insert('notas', nota.toMap());
  }

  /// Las importantes primero y, dentro de cada grupo, las más recientes.
  static Future<List<Nota>> listar() async {
    final db = await _abrir();
    final filas = await db.query(
      'notas',
      orderBy: 'importante DESC, fecha DESC',
    );
    return filas.map(Nota.fromMap).toList();
  }

  static Future<int> editar(Nota nota) async {
    final db = await _abrir();
    return db.update(
      'notas',
      nota.toMap(),
      where: 'id = ?',
      whereArgs: [nota.id],
    );
  }

  static Future<int> borrar(int id) async {
    final db = await _abrir();
    return db.delete('notas', where: 'id = ?', whereArgs: [id]);
  }

  /// Cierra la conexión. La usan las pruebas para simular cerrar la app.
  static Future<void> cerrar() async {
    await _db?.close();
    _db = null;
  }
}
