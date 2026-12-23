import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notas_sqlite/main.dart';
import 'package:notas_sqlite/nota.dart';
import 'package:notas_sqlite/notas_db.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory carpeta;

  setUp(() async {
    // SQLite real, en un archivo temporal de la computadora.
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    carpeta = Directory.systemTemp.createTempSync('notas');
    await databaseFactory.setDatabasesPath(carpeta.path);
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    await NotasDb.cerrar();
    carpeta.deleteSync(recursive: true);
  });

  final fecha = DateTime(2026, 12, 22, 10, 30);

  test('toMap y fromMap convierten fecha y booleano', () {
    final nota = Nota(
      id: 1,
      titulo: 'A',
      contenido: 'B',
      fecha: fecha,
      importante: true,
    );
    final mapa = nota.toMap();
    expect(mapa['fecha'], fecha.millisecondsSinceEpoch);
    expect(mapa['importante'], 1);
    final vuelta = Nota.fromMap(mapa);
    expect(vuelta.fecha, fecha);
    expect(vuelta.importante, isTrue);
  });

  test('CRUD, apóstrofo y persistencia al reabrir la base', () async {
    final id = await NotasDb.crear(
      Nota(titulo: "Reunión con D'Angelo", contenido: '', fecha: fecha),
    );
    final otra = await NotasDb.crear(
      Nota(titulo: 'Otra', contenido: '', fecha: fecha),
    );
    await NotasDb.cerrar();
    expect(await NotasDb.listar(), hasLength(2));

    await NotasDb.editar(
      Nota(
        id: id,
        titulo: "Cena con D'Angelo",
        contenido: 'x',
        fecha: fecha,
        importante: true,
      ),
    );
    await NotasDb.cerrar();
    var notas = await NotasDb.listar();
    expect(notas.map((n) => n.titulo), ["Cena con D'Angelo", 'Otra']);
    expect(notas.first.importante, isTrue);

    await NotasDb.borrar(otra);
    notas = await NotasDb.listar();
    expect(notas.single.id, id);
  });

  testWidgets('crear, editar, borrar y modo oscuro desde la pantalla', (
    tester,
  ) async {
    // La base trabaja fuera del reloj simulado de las pruebas.
    Future<void> esperar() async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump(const Duration(milliseconds: 400));
      }
    }

    await tester.pumpWidget(const NotasApp(oscuroInicial: false));
    await esperar();
    expect(find.textContaining('No hay notas'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await esperar();
    await tester.tap(find.text('Guardar'));
    await esperar();
    expect(find.text('Escribe un título'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, "D'Angelo");
    await tester.tap(find.text('Guardar'));
    await esperar();
    expect(find.text("D'Angelo"), findsOneWidget);

    await tester.tap(find.text("D'Angelo"));
    await esperar();
    expect(find.text('Editar nota'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Editada');
    await tester.tap(find.text('Guardar'));
    await esperar();
    expect(find.text('Editada'), findsOneWidget);
    expect(find.text("D'Angelo"), findsNothing);

    await tester.tap(find.byTooltip('Borrar'));
    await esperar();
    await tester.tap(find.text('Cancelar'));
    await esperar();
    expect(find.text('Editada'), findsOneWidget);
    await tester.tap(find.byTooltip('Borrar'));
    await esperar();
    await tester.tap(find.widgetWithText(FilledButton, 'Borrar'));
    await esperar();
    expect(find.textContaining('No hay notas'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await esperar();
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('modo_oscuro'), isTrue);
  });
}
