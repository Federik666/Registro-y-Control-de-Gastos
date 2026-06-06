import 'package:flutter/material.dart';

import '../models/movimiento.dart';

class MovimientoCard extends StatelessWidget {
  final Movimiento movimiento;
  final VoidCallback? onLongPress;

  const MovimientoCard({super.key, required this.movimiento, this.onLongPress});

  @override
  Widget build(BuildContext context) {
    final bool esIngreso = movimiento.tipo.toLowerCase() == 'ingreso';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      elevation: 3,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: esIngreso
              ? Colors.green.shade100
              : Colors.red.shade100,
          child: Icon(
            esIngreso ? Icons.arrow_downward : Icons.arrow_upward,
            color: esIngreso ? Colors.green : Colors.red,
          ),
        ),

        title: Text(
          movimiento.descripcion,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),

        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(movimiento.categoria),
            Text(movimiento.fecha, style: const TextStyle(fontSize: 12)),
          ],
        ),

        trailing: Text(
          "B/. ${movimiento.monto.toStringAsFixed(2)}",
          style: TextStyle(
            color: esIngreso ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),

        onLongPress: onLongPress,
      ),
    );
  }
}
