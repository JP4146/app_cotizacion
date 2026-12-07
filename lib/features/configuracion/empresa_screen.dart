import 'package:flutter/material.dart';
import '../../core/models/empresa_model.dart';

class EmpresaScreen extends StatefulWidget {
  final EmpresaModel empresa;
  final Function(EmpresaModel) onGuardar;

  const EmpresaScreen({
    super.key,
    required this.empresa,
    required this.onGuardar,
  });

  @override
  State<EmpresaScreen> createState() => _EmpresaScreenState();
}

class _EmpresaScreenState extends State<EmpresaScreen> {
  late TextEditingController _nombreCtrl;
  late TextEditingController _rucCtrl;
  late TextEditingController _dirCtrl;
  late TextEditingController _telCtrl;
  late TextEditingController _correoCtrl;
  late TextEditingController _bancoCtrl;
  late TextEditingController _validezCtrl;

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController(text: widget.empresa.nombre);
    _rucCtrl = TextEditingController(text: widget.empresa.ruc);
    _dirCtrl = TextEditingController(text: widget.empresa.direccion);
    _telCtrl = TextEditingController(text: widget.empresa.telefono);
    _correoCtrl = TextEditingController(text: widget.empresa.correo);
    _bancoCtrl = TextEditingController(text: widget.empresa.cuentaBancaria);
    _validezCtrl = TextEditingController(text: widget.empresa.validezOferta);
  }

  Future<void> _guardarDatos() async {
    final actualizada = EmpresaModel(
      nombre: _nombreCtrl.text.trim(),
      ruc: _rucCtrl.text.trim(),
      direccion: _dirCtrl.text.trim(),
      telefono: _telCtrl.text.trim(),
      correo: _correoCtrl.text.trim(),
      cuentaBancaria: _bancoCtrl.text.trim(),
      validezOferta: _validezCtrl.text.trim(),
    );
    await actualizada.guardar();
    widget.onGuardar(actualizada);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Datos de la empresa guardados para los PDFs'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Membrete PDF de la Empresa')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _campo('Razón Social / Nombre', _nombreCtrl, Icons.business),
          _campo('RUC', _rucCtrl, Icons.badge, teclado: TextInputType.number),
          _campo('Dirección Fiscal', _dirCtrl, Icons.location_on),
          _campo('Teléfono / WhatsApp', _telCtrl, Icons.phone,
              teclado: TextInputType.phone),
          _campo('Correo Corporativo', _correoCtrl, Icons.email,
              teclado: TextInputType.emailAddress),
          _campo('Cuentas Bancarias (BCP / BBVA / CCI)', _bancoCtrl,
              Icons.account_balance,
              lineas: 2),
          _campo('Validez de Oferta por defecto', _validezCtrl, Icons.timer),
          const SizedBox(height: 20),
          SizedBox(
            height: 54,
            child: ElevatedButton.icon(
              onPressed: _guardarDatos,
              icon: const Icon(Icons.save, size: 24),
              label: const Text('GUARDAR MEMBRETE',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _campo(String label, TextEditingController ctrl, IconData icono,
      {TextInputType teclado = TextInputType.text, int lineas = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: ctrl,
        keyboardType: teclado,
        maxLines: lineas,
        style: const TextStyle(fontSize: 16),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icono),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }
}
