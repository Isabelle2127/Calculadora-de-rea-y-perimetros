import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:math';


void main() {
  runApp(MyApp());
}

////////////////////////////////////////////////////////////
/// APP PRINCIPAL
////////////////////////////////////////////////////////////
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora Polígonos',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: MainMenuPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

////////////////////////////////////////////////////////////
/// MENÚ PRINCIPAL
////////////////////////////////////////////////////////////
class MainMenuPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Menú Principal')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              child: Text('Calcular Perímetro'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PolygonPerimeterPage()),
              ),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              child: Text('Calcular Área'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PolygonAreaPage()),
              ),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              child: Text('Salir'),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text('Gracias'),
                    content: Text('¡Gracias por usar la aplicación :D! 👋'),
                    actions: [
                      TextButton(
                        onPressed: () => exit(0),
                        child: Text('Salir'),
                      )
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// PÁGINA DE PERÍMETRO
////////////////////////////////////////////////////////////
class PolygonPerimeterPage extends StatefulWidget {
  @override
  _PolygonPerimeterPageState createState() =>
      _PolygonPerimeterPageState();
}

class _PolygonPerimeterPageState
    extends State<PolygonPerimeterPage> {
  List<TextEditingController> xs = [];
  List<TextEditingController> ys = [];

  String result = '';

  @override
  void initState() {
    super.initState();
    addVertex(0, 0);
    addVertex(3, 0);
  }

  void addVertex(double x, double y) {
    xs.add(TextEditingController(text: x.toString()));
    ys.add(TextEditingController(text: y.toString()));
    setState(() {});
  }

  void removeLast() {
    if (xs.isNotEmpty) {
      xs.removeLast();
      ys.removeLast();
      setState(() {});
    }
  }

  double? parse(String s) =>
      double.tryParse(s.trim().replaceAll(',', '.'));

  void calculate() {
    if (xs.length < 2) {
      setState(() => result = 'Mínimo 2 puntos');
      return;
    }

    List<double> x = [];
    List<double> y = [];

    for (int i = 0; i < xs.length; i++) {
      var xi = parse(xs[i].text);
      var yi = parse(ys[i].text);

      if (xi == null || yi == null) {
        setState(() => result = 'Error en punto ${i + 1}');
        return;
      }
      x.add(xi);
      y.add(yi);
    }

    double p = 0;
    for (int i = 0; i < x.length; i++) {
      int j = (i + 1) % x.length;
      double dx = x[j] - x[i];
      double dy = y[j] - y[i];
      p += sqrt(dx * dx + dy * dy);
    }

    setState(() => result = 'Perímetro = ${p.toStringAsFixed(4)}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Perímetro')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: xs.length,
              itemBuilder: (_, i) => Row(
                children: [
                  SizedBox(
                    width: 150,
                    child: TextField(
                      controller: xs[i],
                      decoration:
                      InputDecoration(labelText: 'x${i + 1}'),
                    ),
                  ),
                  SizedBox(
                    width: 150,
                    child: TextField(
                      controller: ys[i],
                      decoration:
                      InputDecoration(labelText: 'y${i + 1}'),
                    ),
                  )
                ],
              ),
            ),
          ),
          ElevatedButton(onPressed: () => addVertex(0, 0), child: Text('Agregar punto')),
          ElevatedButton(onPressed: removeLast, child: Text('Eliminar último')),
          ElevatedButton(onPressed: calculate, child: Text('Calcular')),
          Text(result),
          ElevatedButton(
              child: Text('Ir a Área con mismos puntos'),
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => PolygonAreaPage()));
              })
        ],
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// PÁGINA DE ÁREA (SARRUS)
////////////////////////////////////////////////////////////
class PolygonAreaPage extends StatefulWidget {
  @override
  _PolygonAreaPageState createState() => _PolygonAreaPageState();
}

class _PolygonAreaPageState extends State<PolygonAreaPage> {
  List<TextEditingController> xs = [];
  List<TextEditingController> ys = [];
  String result = '';

  @override
  void initState() {
    super.initState();
    addVertex(0, 0);
    addVertex(4, 0);
    addVertex(2, 3);
  }

  // Agregar vértices
  void addVertex(double x, double y) {
    xs.add(TextEditingController(text: x.toString()));
    ys.add(TextEditingController(text: y.toString()));
    setState(() {});
  }

  // Conversión segura de texto a número
  double? parse(String s) =>
      double.tryParse(s.trim().replaceAll(',', '.'));

  // -------------------------------
  // REGLA DE SARRUS ADAPTADA
  // -------------------------------
  double calcularAreaSarrus(
      double x1, double y1,
      double x2, double y2,
      double x3, double y3) {

    double der1 = x1 * y2 * 1;
    double der2 = y1 * 1 * x3;
    double der3 = 1 * x2 * y3;

    double izq1 = 1 * y2 * x3;
    double izq2 = x1 * 1 * y3;
    double izq3 = y1 * x2 * 1;

    double p1 = der1 + der2 + der3;
    double p2 = izq1 + izq2 + izq3;

    double resta = p1 - p2;
    double area = resta.abs() / 2;

    return area;
  }

  // -------------------------------
  // CÁLCULO DEL ÁREA DEL POLÍGONO
  // -------------------------------
  void calculateArea() {
    if (xs.length < 3) {
      setState(() => result = 'Mínimo 3 puntos');
      return;
    }

    List<double> x = [];
    List<double> y = [];

    for (int i = 0; i < xs.length; i++) {
      var xi = parse(xs[i].text);
      var yi = parse(ys[i].text);
      if (xi == null || yi == null) return;
      x.add(xi);
      y.add(yi);
    }

    double area = 0;

    // Triangulación usando Sarrus
    for (int i = 1; i < x.length - 1; i++) {
      area += calcularAreaSarrus(
        x[0], y[0],
        x[i], y[i],
        x[i + 1], y[i + 1],
      );
    }

    setState(() => result = 'Área = ${area.toStringAsFixed(4)}');
  }

  // -------------------------------
  // CÁLCULO DEL PERÍMETRO
  // -------------------------------
  void calculatePerimeter() {
    if (xs.length < 2) {
      setState(() => result = 'Mínimo 2 puntos');
      return;
    }

    List<double> x = [];
    List<double> y = [];

    for (int i = 0; i < xs.length; i++) {
      var xi = parse(xs[i].text);
      var yi = parse(ys[i].text);
      if (xi == null || yi == null) return;
      x.add(xi);
      y.add(yi);
    }

    double perimetro = 0;

    // Distancia entre puntos consecutivos
    for (int i = 0; i < x.length - 1; i++) {
      double dx = x[i + 1] - x[i];
      double dy = y[i + 1] - y[i];
      perimetro += (dx * dx + dy * dy).sqrt();
    }

    // Cerrar el polígono (último con primero)
    double dx = x[0] - x[x.length - 1];
    double dy = y[0] - y[y.length - 1];
    perimetro += (dx * dx + dy * dy).sqrt();

    setState(() => result = 'Perímetro = ${perimetro.toStringAsFixed(4)}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Área y Perímetro')),
      body: Column(
        children: [
          // Lista de puntos
          Expanded(
            child: ListView.builder(
              itemCount: xs.length,
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 140,
                      child: TextField(
                        controller: xs[i],
                        decoration: InputDecoration(labelText: 'X${i + 1}'),
                      ),
                    ),
                    SizedBox(width: 10),
                    SizedBox(
                      width: 140,
                      child: TextField(
                        controller: ys[i],
                        decoration: InputDecoration(labelText: 'Y${i + 1}'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Botones más arriba y más grandes
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                SizedBox(
                  width: 250,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () => addVertex(0, 0),
                    child: Text('Agregar punto', style: TextStyle(fontSize: 18)),
                  ),
                ),
                SizedBox(height: 10),
                SizedBox(
                  width: 250,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: calculateArea,
                    child: Text('Calcular Área', style: TextStyle(fontSize: 18)),
                  ),
                ),
                SizedBox(height: 10),
                SizedBox(
                  width: 250,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: calculatePerimeter,
                    child: Text('Calcular Perímetro', style: TextStyle(fontSize: 18)),
                  ),
                ),
                SizedBox(height: 15),
                Text(
                  result,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Extensión para raíz cuadrada
extension SqrtExt on double {
  double sqrt() => (this >= 0) ? math.sqrt(this) : 0;
}


