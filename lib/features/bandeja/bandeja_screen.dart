import 'package:flutter/material.dart';
import '../../core/models/cotizacion_model.dart';
import '../../core/models/empresa_model.dart';
import '../../core/services/share_service.dart';

class BandejaScreen extends StatefulWidget {
  final List<Cotizacion> cotizaciones;
  final EmpresaModel empresa;
  final Function(Cotizacion) onEditarCotizacion;

  const BandejaScreen({
    super.key,
    required this.cotizaciones,
    required this.empresa,
    required this.onEditarCotizacion,
  });

  @override
  State<BandejaScreen> createState() => _BandejaScreenState();
}

class _BandejaScreenState extends State<BandejaScreen> {
  String _filtro = 'Todas';

  @override
  Widget build(BuildContext context) {
    final listaFiltrada = _filtro == 'Todas'
        ? widget.cotizaciones
        : widget.cotizaciones.where((c) => c.estado == _filtro).toList();

    return Column(
      children: [
        // FILTROS RÁPIDOS
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: ['Todas', 'Pendiente', 'Cotizada', 'Ganada'].map((est) {
              final seleccionado = _filtro == est;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(est,
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: seleccionado ? Colors.white : Colors.black87)),
                  selected: seleccionado,
                  selectedColor: const Color(0xFF1E3A8A),
                  onSelected: (_) => setState(() => _filtro = est),
                ),
              );
            }).toList(),
          ),
        ),

        // LISTA DE TARJETAS
        Expanded(
          child: listaFiltrada.isEmpty
              ? const Center(
                  child: Text('No hay cotizaciones en esta vista',
                      style: TextStyle(fontSize: 16, color: Colors.grey)))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: listaFiltrada.length,
                  itemBuilder: (context, index) {
                    final cot = listaFiltrada[index];
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(cot.cliente,
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold)),
                                ),
                                _badgeEstado(cot.estado),
                              ],
                            ),
                            const SizedBox(height: 6),
                            if (cot.detalleSolicitud.isNotEmpty)
                              Text(cot.detalleSolicitud,
                                  style: const TextStyle(
                                      fontSize: 15, color: Colors.black87)),
                            const SizedBox(height: 10),
                            Text(
                              'Total: S/ ${cot.totalFinal.toStringAsFixed(2)}',
                              style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E3A8A)),
                            ),
                            const Divider(height: 22),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () =>
                                        widget.onEditarCotizacion(cot),
                                    icon: const Icon(Icons.calculate),
                                    label: const Text('Cotizar'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                IconButton.filled(
                                  onPressed: () =>
                                      ShareService.abrirWhatsApp(cot),
                                  style: IconButton.styleFrom(
                                      backgroundColor: Colors.green[700]),
                                  icon: const Icon(Icons.chat),
                                  tooltip: 'WhatsApp',
                                ),
                                const SizedBox(width: 6),
                                IconButton.filled(
                                  onPressed: () =>
                                      ShareService.compartirPdfNativo(
                                          cot, widget.empresa),
                                  style: IconButton.styleFrom(
                                      backgroundColor: Colors.red[700]),
                                  icon: const Icon(Icons.picture_as_pdf),
                                  tooltip: 'Enviar PDF',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _badgeEstado(String estado) {
    Color color = Colors.orange;
    if (estado == 'Cotizada') color = Colors.blue;
    if (estado == 'Ganada') color = Colors.green;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20)),
      child: Text(estado,
          style: TextStyle(color: color, fontWeight: FontWeight.bold)),
    );
  }
}
