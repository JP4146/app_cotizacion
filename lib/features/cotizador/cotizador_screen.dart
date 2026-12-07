import 'package:flutter/material.dart';
import '../../core/models/cotizacion_model.dart';
import '../../core/models/empresa_model.dart';
import '../../core/services/share_service.dart';

class CotizadorScreen extends StatefulWidget {
  final Cotizacion? cotizacionInicial;
  final EmpresaModel empresa;
  final Function(Cotizacion) onGuardarCotizacion;

  const CotizadorScreen({
    super.key,
    this.cotizacionInicial,
    required this.empresa,
    required this.onGuardarCotizacion,
  });

  @override
  State<CotizadorScreen> createState() => _CotizadorScreenState();
}

class _CotizadorScreenState extends State<CotizadorScreen> {
  late Cotizacion _cot;
  final _clienteCtrl = TextEditingController();
  final _telCtrl = TextEditingController();
  final _correoCtrl = TextEditingController();
  final _manoObraCtrl = TextEditingController();
  final _fleteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _iniciarDatos();
  }

  @override
  void didUpdateWidget(covariant CotizadorScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.cotizacionInicial != oldWidget.cotizacionInicial) {
      _iniciarDatos();
    }
  }

  void _iniciarDatos() {
    _cot = widget.cotizacionInicial ??
        Cotizacion(
          id: 'COT-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
          cliente: '',
        );
    _clienteCtrl.text = _cot.cliente;
    _telCtrl.text = _cot.telefono;
    _correoCtrl.text = _cot.correo;
    _manoObraCtrl.text = _cot.manoObra == 0 ? '' : _cot.manoObra.toString();
    _fleteCtrl.text = _cot.flete == 0 ? '' : _cot.flete.toString();
  }

  void _agregarItemDialog() {
    final descCtrl = TextEditingController();
    final cantCtrl = TextEditingController(text: '1');
    final precioCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Agregar Material / Ítem'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: 'Descripción'),
            ),
            TextField(
              controller: cantCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Cantidad'),
            ),
            TextField(
              controller: precioCtrl,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'Costo Unitario Base (S/)'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              final cant = double.tryParse(cantCtrl.text) ?? 1;
              final costo = double.tryParse(precioCtrl.text) ?? 0;
              if (descCtrl.text.isNotEmpty && costo > 0) {
                setState(() {
                  _cot.items.add(ItemCotizacion(
                    descripcion: descCtrl.text.trim(),
                    cantidad: cant,
                    costoUnitario: costo,
                  ));
                });
                Navigator.pop(ctx);
              }
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
  }

  void _sincronizarCampos() {
    _cot.cliente = _clienteCtrl.text.trim().isEmpty
        ? 'Cliente General'
        : _clienteCtrl.text.trim();
    _cot.telefono = _telCtrl.text.trim();
    _cot.correo = _correoCtrl.text.trim();
    _cot.manoObra = double.tryParse(_manoObraCtrl.text) ?? 0.0;
    _cot.flete = double.tryParse(_fleteCtrl.text) ?? 0.0;
    _cot.estado = 'Cotizada';
  }

  @override
  Widget build(BuildContext context) {
    _cot.manoObra = double.tryParse(_manoObraCtrl.text) ?? 0.0;
    _cot.flete = double.tryParse(_fleteCtrl.text) ?? 0.0;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('1. Datos del Cliente',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        TextField(
          controller: _clienteCtrl,
          decoration: const InputDecoration(
            labelText: 'Nombre o Empresa del Cliente',
            border: OutlineInputBorder(),
            filled: true,
            fillColor: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _telCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'WhatsApp',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _correoCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Correo',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // ÍTEMS Y COSTOS
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('2. Materiales / Servicios',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ElevatedButton.icon(
              onPressed: _agregarItemDialog,
              icon: const Icon(Icons.add),
              label: const Text('Añadir Ítem'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ..._cot.items.asMap().entries.map((entry) {
          final idx = entry.key;
          final item = entry.value;
          return Card(
            child: ListTile(
              title: Text(item.descripcion,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                  '${item.cantidad} x S/ ${item.costoUnitario.toStringAsFixed(2)}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('S/ ${item.subtotal.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => setState(() => _cot.items.removeAt(idx)),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _manoObraCtrl,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Mano de Obra (S/)',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _fleteCtrl,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Flete / Movilidad (S/)',
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // MARGEN DE GANANCIA RÁPIDO
        const Text('3. Margen de Ganancia e Impuestos',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [15.0, 25.0, 35.0, 45.0].map((porc) {
            final activo = _cot.porcentajeMargen == porc;
            return ChoiceChip(
              label: Text('${porc.toInt()}%',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: activo ? Colors.white : Colors.black)),
              selected: activo,
              selectedColor: Colors.green[700],
              onSelected: (_) => setState(() => _cot.porcentajeMargen = porc),
            );
          }).toList(),
        ),
        SwitchListTile(
          title: const Text('Incluir IGV (18%)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          value: _cot.incluirIgv,
          onChanged: (val) => setState(() => _cot.incluirIgv = val),
        ),

        // RESUMEN FINANCIERO EN VIVO
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E3A8A),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              _filaResumen(
                  'Costo Base Empresa:',
                  'S/ ${_cot.costoBaseTotal.toStringAsFixed(2)}',
                  Colors.white70),
              _filaResumen(
                  'Tu Ganancia Neta (${_cot.porcentajeMargen.toInt()}%):',
                  '+ S/ ${_cot.gananciaNeta.toStringAsFixed(2)}',
                  Colors.greenAccent),
              if (_cot.incluirIgv)
                _filaResumen('IGV (18%):', 'S/ ${_cot.igv.toStringAsFixed(2)}',
                    Colors.white70),
              const Divider(color: Colors.white30),
              _filaResumen('PRECIO FINAL AL CLIENTE:',
                  'S/ ${_cot.totalFinal.toStringAsFixed(2)}', Colors.white,
                  grande: true),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // BOTONES DE VISTA PREVIA Y ENVÍO DIRECTO
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 56,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF1E3A8A), width: 2),
                    foregroundColor: const Color(0xFF1E3A8A),
                  ),
                  onPressed: () {
                    _sincronizarCampos();
                    widget.onGuardarCotizacion(_cot);
                    ShareService.abrirVistaPreviaPdf(
                        context, _cot, widget.empresa);
                  },
                  icon: const Icon(Icons.visibility, size: 24),
                  label: const Text('VER PDF',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: 56,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[700],
                      foregroundColor: Colors.white),
                  onPressed: () async {
                    _sincronizarCampos();
                    widget.onGuardarCotizacion(_cot);
                    await ShareService.compartirPdfNativo(_cot, widget.empresa);
                  },
                  icon: const Icon(Icons.send, size: 24),
                  label: const Text('ENVIAR PDF',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _filaResumen(String titulo, String valor, Color color,
      {bool grande = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(titulo,
              style: TextStyle(
                  color: color,
                  fontSize: grande ? 16 : 14,
                  fontWeight: grande ? FontWeight.bold : FontWeight.normal)),
          Text(valor,
              style: TextStyle(
                  color: color,
                  fontSize: grande ? 20 : 15,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
