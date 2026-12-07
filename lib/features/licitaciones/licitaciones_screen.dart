import 'package:flutter/material.dart';
import '../../core/models/licitacion_model.dart';

class LicitacionesScreen extends StatefulWidget {
  const LicitacionesScreen({super.key});

  @override
  State<LicitacionesScreen> createState() => _LicitacionesScreenState();
}

class _LicitacionesScreenState extends State<LicitacionesScreen> {
  final List<Licitacion> _licitaciones = [
    Licitacion(
      id: 'LIC-001',
      titulo: 'Mantenimiento de Infraestructura Vial',
      entidad: 'Municipalidad Provincial',
      fechaLimite: '15/12/2026',
      montoReferencial: 48500.00,
      requisitos: [
        RequisitoLicitacion(
            nombre: 'Ficha RUC Activa y Habida', completado: true),
        RequisitoLicitacion(
            nombre: 'Vigencia de Poder (< 30 días)', completado: true),
        RequisitoLicitacion(nombre: 'Registro Nacional de Proveedores (RNP)'),
        RequisitoLicitacion(nombre: 'Anexo N° 1 - Declaración Jurada'),
        RequisitoLicitacion(nombre: 'Propuesta Económica Firmada'),
      ],
    ),
  ];

  void _nuevaLicitacionDialog() {
    final tituloCtrl = TextEditingController();
    final entidadCtrl = TextEditingController();
    final fechaCtrl = TextEditingController();
    final montoCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo Expediente'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: tituloCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Objeto / Obra')),
              TextField(
                  controller: entidadCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Entidad Convocante')),
              TextField(
                  controller: fechaCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Fecha Límite (dd/mm/aaaa)')),
              TextField(
                  controller: montoCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Monto Referencial (S/)')),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              if (tituloCtrl.text.isNotEmpty) {
                setState(() {
                  _licitaciones.add(Licitacion(
                    id: 'LIC-00${_licitaciones.length + 1}',
                    titulo: tituloCtrl.text.trim(),
                    entidad: entidadCtrl.text.trim(),
                    fechaLimite: fechaCtrl.text.trim(),
                    montoReferencial: double.tryParse(montoCtrl.text) ?? 0,
                    requisitos: [
                      RequisitoLicitacion(nombre: 'Ficha RUC Activa'),
                      RequisitoLicitacion(nombre: 'Vigencia de Poder'),
                      RequisitoLicitacion(nombre: 'RNP Vigente'),
                      RequisitoLicitacion(
                          nombre: 'Anexos y Propuesta Económica'),
                    ],
                  ));
                });
                Navigator.pop(ctx);
              }
            },
            child: const Text('Crear'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: _licitaciones.length,
        itemBuilder: (context, index) {
          final lic = _licitaciones[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(lic.titulo,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('${lic.entidad} • Entrega: ${lic.fechaLimite}',
                      style: const TextStyle(color: Colors.black54)),
                  const SizedBox(height: 6),
                  Text(
                      'Monto Ref: S/ ${lic.montoReferencial.toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E3A8A))),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: lic.progreso,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  const SizedBox(height: 4),
                  Text(
                      'Documentos listos: ${lic.completadosCount} de ${lic.requisitos.length}'),
                  const Divider(),
                  ...lic.requisitos.map((req) => CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(req.nombre,
                            style: TextStyle(
                              decoration: req.completado
                                  ? TextDecoration.lineThrough
                                  : null,
                            )),
                        value: req.completado,
                        onChanged: (val) =>
                            setState(() => req.completado = val ?? false),
                      )),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _nuevaLicitacionDialog,
        icon: const Icon(Icons.add),
        label: const Text('Nueva Licitación'),
      ),
    );
  }
}
