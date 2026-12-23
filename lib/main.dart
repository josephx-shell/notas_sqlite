import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'lista_page.dart';

Future<void> main() async {
  // Necesario para usar plugins antes de runApp.
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  // La primera vez no hay nada guardado: se usa false (modo claro).
  final oscuro = prefs.getBool('modo_oscuro') ?? false;
  runApp(NotasApp(oscuroInicial: oscuro));
}

class NotasApp extends StatefulWidget {
  final bool oscuroInicial;

  const NotasApp({super.key, required this.oscuroInicial});

  @override
  State<NotasApp> createState() => _NotasAppState();
}

class _NotasAppState extends State<NotasApp> {
  late bool _oscuro = widget.oscuroInicial;

  Future<void> _cambiarModo(bool valor) async {
    setState(() => _oscuro = valor); // cambia la pantalla
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('modo_oscuro', valor); // lo recuerda al cerrar
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mis notas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      themeMode: _oscuro ? ThemeMode.dark : ThemeMode.light,
      home: ListaPage(oscuro: _oscuro, alCambiarModo: _cambiarModo),
    );
  }
}
