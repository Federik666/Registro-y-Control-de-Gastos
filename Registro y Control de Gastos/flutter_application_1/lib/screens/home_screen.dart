import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/movimiento.dart';
import '../widgets/movimiento_card.dart';
import 'agregar_movimiento_screen.dart';
import 'editar_movimiento_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Movimiento> movimientos = [];

  double totalIngresos = 0;
  double totalGastos = 0;
  double saldo = 0;

  @override
  void initState() {
    super.initState();
    cargarDatos();
  }

  Future<void> cargarDatos() async {
    final lista = await DatabaseHelper.instance.obtenerMovimientos();

    final ingresos = await DatabaseHelper.instance.obtenerTotalIngresos();

    final gastos = await DatabaseHelper.instance.obtenerTotalGastos();

    final saldoActual = await DatabaseHelper.instance.obtenerSaldo();

    setState(() {
      movimientos = lista;
      totalIngresos = ingresos;
      totalGastos = gastos;
      saldo = saldoActual;
    });
  }

  Widget construirTarjetaResumen(String titulo, double valor, Color color) {
    return Expanded(
      child: Card(
        elevation: 3,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(titulo, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(
                "B/. ${valor.toStringAsFixed(2)}",
                style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> eliminarMovimiento(int id) async {
    await DatabaseHelper.instance.eliminarMovimiento(id);
    await cargarDatos();
  }

  Future<void> mostrarOpciones(Movimiento movimiento) async {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('Editar'),
                onTap: () async {
                  Navigator.pop(context);

                  final resultado = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          EditarMovimientoScreen(movimiento: movimiento),
                    ),
                  );

                  if (resultado == true) {
                    cargarDatos();
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Eliminar'),
                onTap: () async {
                  Navigator.pop(context);

                  final confirmar = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Eliminar'),
                      content: const Text('¿Deseas eliminar este registro?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('No'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Sí'),
                        ),
                      ],
                    ),
                  );

                  if (confirmar == true && movimiento.id != null) {
                    await eliminarMovimiento(movimiento.id!);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registro y Control de Gastos')),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                construirTarjetaResumen(
                  "Ingresos",
                  totalIngresos,
                  Colors.green,
                ),
                construirTarjetaResumen("Gastos", totalGastos, Colors.red),
                construirTarjetaResumen("Saldo", saldo, Colors.blue),
              ],
            ),
          ),

          Expanded(
            child: movimientos.isEmpty
                ? const Center(child: Text("No hay movimientos registrados"))
                : ListView.builder(
                    itemCount: movimientos.length,
                    itemBuilder: (context, index) {
                      final movimiento = movimientos[index];

                      return MovimientoCard(
                        movimiento: movimiento,
                        onLongPress: () => mostrarOpciones(movimiento),
                      );
                    },
                  ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final resultado = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AgregarMovimientoScreen()),
          );

          if (resultado == true) {
            cargarDatos();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
