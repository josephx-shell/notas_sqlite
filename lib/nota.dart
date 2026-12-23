/// Modelo: representa una fila de la tabla "notas".
class Nota {
  final int? id; // null mientras la nota no se ha guardado
  final String titulo;
  final String contenido;
  final DateTime fecha;
  final bool importante;

  const Nota({
    this.id,
    required this.titulo,
    required this.contenido,
    required this.fecha,
    this.importante = false,
  });

  /// De objeto Dart a fila de SQLite.
  /// SQLite no tiene tipo fecha ni booleano, por eso se convierten a número.
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'contenido': contenido,
      'fecha': fecha.millisecondsSinceEpoch,
      'importante': importante ? 1 : 0,
    };
  }

  /// De fila de SQLite a objeto Dart (conversión inversa).
  factory Nota.fromMap(Map<String, Object?> map) {
    return Nota(
      id: map['id'] as int,
      titulo: map['titulo'] as String,
      contenido: map['contenido'] as String,
      fecha: DateTime.fromMillisecondsSinceEpoch(map['fecha'] as int),
      importante: map['importante'] == 1,
    );
  }
}
