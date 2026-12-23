import 'package:flutter/material.dart';

import 'editor_page.dart';
import 'nota.dart';
import 'notas_db.dart';

class ListaPage extends StatefulWidget {
  final bool oscuro;
  final ValueChanged<bool> alCambiarModo;

  const ListaPage({
    super.key,
    required this.oscuro,
    required this.alCambiarModo,
  });

  @override
  State<ListaPage> createState() => _ListaPageState();
}

class _ListaPageState extends State<ListaPage> {
  List<Nota> _notas = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  /// Lee las notas de SQLite y redibuja la pantalla.
  Future<void> _cargar() async {
    final notas = await NotasDb.listar();
    if (!mounted) return;
    setState(() {
      _notas = notas;
      _cargando = false;
    });
  }

  /// Sin nota abre el editor vacío (crear); con nota, lo abre para editar.
  Future<void> _abrirEditor([Nota? nota]) async {
    final guardada = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => EditorPage(nota: nota)),
    );
    if (guardada == true) await _cargar();
  }

  Future<void> _borrar(Nota nota) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Borrar nota?'),
        content: Text('Se borrará "${nota.titulo}".'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (confirmado != true) return;
    await NotasDb.borrar(nota.id!);
    await _cargar();
  }

  String _formatearFecha(DateTime f) {
    String dos(int n) => n.toString().padLeft(2, '0');
    return '${dos(f.day)}/${dos(f.month)}/${f.year} ${dos(f.hour)}:${dos(f.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis notas'),
        actions: [
          Icon(widget.oscuro ? Icons.dark_mode : Icons.light_mode),
          Switch(value: widget.oscuro, onChanged: widget.alCambiarModo),
          const SizedBox(width: 8),
        ],
      ),
      body: _construirCuerpo(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirEditor(),
        tooltip: 'Nueva nota',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _construirCuerpo() {
    if (_cargando) return const Center(child: CircularProgressIndicator());
    if (_notas.isEmpty) {
      return const Center(
        child: Text(
          'No hay notas todavía.\nToca + para crear la primera.',
          textAlign: TextAlign.center,
        ),
      );
    }
    return ListView.builder(
      // Espacio al final para que el botón + no tape la última nota.
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: _notas.length,
      itemBuilder: (context, i) {
        final nota = _notas[i];
        return ListTile(
          leading: Icon(nota.importante ? Icons.star : Icons.notes),
          title: Text(nota.titulo),
          subtitle: Text(
            [
              if (nota.contenido.isNotEmpty) nota.contenido,
              _formatearFecha(nota.fecha),
            ].join('\n'),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Borrar',
            onPressed: () => _borrar(nota),
          ),
          onTap: () => _abrirEditor(nota),
        );
      },
    );
  }
}
