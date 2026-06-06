import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/database_helper.dart';
import '../models/movimiento.dart';

class EditarMovimientoScreen extends StatefulWidget {
  final Movimiento movimiento;

  const EditarMovimientoScreen({super.key, required this.movimiento});

  @override
  State<EditarMovimientoScreen> createState() => _EditarMovimientoScreenState();
}

class _EditarMovimientoScreenState extends State<EditarMovimientoScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController montoController;
  late TextEditingController descripcionController;

  late String tipo;
  late String categoria;
  late DateTime fechaSeleccionada;

  final List<String> categorias = [
    'Alimentación',
    'Transporte',
    'Salud',
    'Educación',
    'Servicios',
    'Entretenimiento',
    'Compras',
    'Otros',
  ];

  @override
  void initState() {
    super.initState();

    tipo = widget.movimiento.tipo;
    categoria = widget.movimiento.categoria;

    montoController = TextEditingController(
      text: widget.movimiento.monto.toString(),
    );

    descripcionController = TextEditingController(
      text: widget.movimiento.descripcion,
    );

    fechaSeleccionada = DateTime.parse(widget.movimiento.fecha);
  }

  Future<void> seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: fechaSeleccionada,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (fecha != null) {
      setState(() {
        fechaSeleccionada = fecha;
      });
    }
  }

  Future<void> actualizarMovimiento() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final movimientoActualizado = Movimiento(
      id: widget.movimiento.id,
      tipo: tipo,
      monto: double.parse(montoController.text),
      categoria: categoria,
      descripcion: descripcionController.text,
      fecha: DateFormat('yyyy-MM-dd').format(fechaSeleccionada),
    );

    await DatabaseHelper.instance.actualizarMovimiento(movimientoActualizado);

    if (!mounted) return;

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar Movimiento')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                value: tipo,
                decoration: const InputDecoration(
                  labelText: 'Tipo',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'ingreso', child: Text('Ingreso')),
                  DropdownMenuItem(value: 'gasto', child: Text('Gasto')),
                ],
                onChanged: (value) {
                  setState(() {
                    tipo = value!;
                  });
                },
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: montoController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Monto',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingrese un monto';
                  }

                  if (double.tryParse(value) == null) {
                    return 'Monto inválido';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 15),

              DropdownButtonFormField<String>(
                value: categoria,
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                  border: OutlineInputBorder(),
                ),
                items: categorias
                    .map(
                      (cat) => DropdownMenuItem(value: cat, child: Text(cat)),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    categoria = value!;
                  });
                },
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: descripcionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingrese una descripción';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 15),

              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(),
                ),
                title: const Text('Fecha'),
                subtitle: Text(
                  DateFormat('dd/MM/yyyy').format(fechaSeleccionada),
                ),
                trailing: const Icon(Icons.calendar_month),
                onTap: seleccionarFecha,
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: actualizarMovimiento,
                  icon: const Icon(Icons.edit),
                  label: const Text('Actualizar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    montoController.dispose();
    descripcionController.dispose();
    super.dispose();
  }
}
