import 'package:flutter/material.dart';

import 'nota.dart';
import 'notas_db.dart';

/// Sirve para crear (nota == null) y para editar (nota != null).
class EditorPage extends StatefulWidget {
  final Nota? nota;

  const EditorPage({super.key, this.nota});

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  final _formKey = GlobalKey<FormState>();
  late final _titulo = TextEditingController(text: widget.nota?.titulo);
  late final _contenido = TextEditingController(text: widget.nota?.contenido);
  late bool _importante = widget.nota?.importante ?? false;
  bool _guardando = false;

  @override
  void dispose() {
    _titulo.dispose();
    _contenido.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    // _guardando evita crear la nota dos veces con un doble toque.
    if (_guardando || !_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);

    final nota = Nota(
      id: widget.nota?.id,
      titulo: _titulo.text.trim(),
      contenido: _contenido.text.trim(),
      fecha: DateTime.now(), // fecha de la última modificación
      importante: _importante,
    );
    if (nota.id == null) {
      await NotasDb.crear(nota);
    } else {
      await NotasDb.editar(nota);
    }
    // true le avisa a la lista que debe recargarse.
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.nota == null ? 'Nueva nota' : 'Editar nota'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titulo,
              decoration: const InputDecoration(
                labelText: 'Título',
                border: OutlineInputBorder(),
              ),
              validator: (texto) =>
                  (texto ?? '').trim().isEmpty ? 'Escribe un título' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _contenido,
              minLines: 5,
              maxLines: 10,
              decoration: const InputDecoration(
                labelText: 'Contenido',
                border: OutlineInputBorder(),
              ),
            ),
            SwitchListTile(
              title: const Text('Importante'),
              value: _importante,
              onChanged: (valor) => setState(() => _importante = valor),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _guardando ? null : _guardar,
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
