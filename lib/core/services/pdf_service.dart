import 'dart:io';
import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/cotizacion_model.dart';
import '../models/empresa_model.dart';

class PdfService {
  static Future<Uint8List> generarCotizacionPdf({
    required Cotizacion cotizacion,
    required EmpresaModel empresa,
    String? rutaLogoLocal,
    String formaPago = '50% Adelanto / 50% Contraentrega',
    String tiempoEntrega = '3 días hábiles',
  }) async {
    final pdf = pw.Document();
    final fechaStr = DateFormat('dd/MM/yyyy').format(cotizacion.fecha);

    pw.MemoryImage? logoImg;
    if (rutaLogoLocal != null && File(rutaLogoLocal).existsSync()) {
      logoImg = pw.MemoryImage(File(rutaLogoLocal).readAsBytesSync());
    }

    final factorVenta = cotizacion.costoMateriales > 0
        ? cotizacion.subtotalVenta / cotizacion.costoMateriales
        : 1.0;

    final filasTabla = cotizacion.items.asMap().entries.map((entry) {
      final idx = entry.key + 1;
      final item = entry.value;
      final pUnitVenta = item.costoUnitario * factorVenta;
      final totalItem = pUnitVenta * item.cantidad;
      return [
        '$idx',
        item.descripcion,
        item.cantidad.toStringAsFixed(item.cantidad % 1 == 0 ? 0 : 2),
        'S/ ${pUnitVenta.toStringAsFixed(2)}',
        'S/ ${totalItem.toStringAsFixed(2)}',
      ];
    }).toList();

    if (filasTabla.isEmpty && cotizacion.subtotalVenta > 0) {
      filasTabla.add([
        '1',
        cotizacion.detalleSolicitud.isNotEmpty
            ? cotizacion.detalleSolicitud
            : 'Servicio Especializado y Ejecución General',
        '1',
        'S/ ${cotizacion.subtotalVenta.toStringAsFixed(2)}',
        'S/ ${cotizacion.subtotalVenta.toStringAsFixed(2)}',
      ]);
    }

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // BANDA SUPERIOR DECORATIVA
              pw.Container(height: 6, color: PdfColors.blue900),
              pw.SizedBox(height: 12),

              // ENCABEZADO CORPORATIVO CON LOGO
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  if (logoImg != null)
                    pw.Container(
                      width: 65,
                      height: 65,
                      margin: const pw.EdgeInsets.only(right: 12),
                      child: pw.Image(logoImg, fit: pw.BoxFit.contain),
                    )
                  else
                    pw.Container(
                      width: 55,
                      height: 55,
                      margin: const pw.EdgeInsets.only(right: 12),
                      alignment: pw.Alignment.center,
                      decoration: pw.BoxDecoration(
                        color: PdfColors.blue900,
                        borderRadius: pw.BorderRadius.circular(8),
                      ),
                      child: pw.Text(
                        empresa.nombre.isNotEmpty
                            ? empresa.nombre.substring(0, 1).toUpperCase()
                            : 'E',
                        style: pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 26,
                            fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(empresa.nombre.toUpperCase(),
                            style: pw.TextStyle(
                                fontSize: 15,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.blue900)),
                        pw.Text('RUC: ${empresa.ruc}',
                            style: pw.TextStyle(
                                fontSize: 10, fontWeight: pw.FontWeight.bold)),
                        pw.Text(empresa.direccion,
                            style: const pw.TextStyle(fontSize: 9)),
                        pw.Text('Tel: ${empresa.telefono} | ${empresa.correo}',
                            style: const pw.TextStyle(fontSize: 9)),
                      ],
                    ),
                  ),
                  pw.Container(
                    padding: const pw.EdgeInsets.all(10),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.blue50,
                      border:
                          pw.Border.all(color: PdfColors.blue900, width: 1.5),
                      borderRadius: pw.BorderRadius.circular(6),
                    ),
                    child: pw.Column(
                      children: [
                        pw.Text('PROPUESTA ECONÓMICA',
                            style: pw.TextStyle(
                                fontSize: 9,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.blue900)),
                        pw.SizedBox(height: 3),
                        pw.Text('N° ${cotizacion.id}',
                            style: pw.TextStyle(
                                fontSize: 12, fontWeight: pw.FontWeight.bold)),
                        pw.Text('Fecha: $fechaStr',
                            style: const pw.TextStyle(fontSize: 9)),
                      ],
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 14),

              // BLOQUE DATOS DEL CLIENTE Y CONDICIONES
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      flex: 3,
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('SEÑORES:',
                              style: pw.TextStyle(
                                  fontSize: 8,
                                  color: PdfColors.grey700,
                                  fontWeight: pw.FontWeight.bold)),
                          pw.Text(cotizacion.cliente.toUpperCase(),
                              style: pw.TextStyle(
                                  fontSize: 11,
                                  fontWeight: pw.FontWeight.bold)),
                          if (cotizacion.telefono.isNotEmpty)
                            pw.Text('Teléfono: ${cotizacion.telefono}',
                                style: const pw.TextStyle(fontSize: 9)),
                          if (cotizacion.correo.isNotEmpty)
                            pw.Text('Correo: ${cotizacion.correo}',
                                style: const pw.TextStyle(fontSize: 9)),
                        ],
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('CONDICIONES COMERCIALES:',
                              style: pw.TextStyle(
                                  fontSize: 8,
                                  color: PdfColors.grey700,
                                  fontWeight: pw.FontWeight.bold)),
                          pw.Text('Pago: $formaPago',
                              style: const pw.TextStyle(fontSize: 9)),
                          pw.Text('Entrega: $tiempoEntrega',
                              style: const pw.TextStyle(fontSize: 9)),
                          pw.Text('Validez: ${empresa.validezOferta}',
                              style: const pw.TextStyle(fontSize: 9)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 16),

              // TABLA DE ÍTEMS NUMERADA
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white,
                    fontSize: 9),
                cellStyle: const pw.TextStyle(fontSize: 9.5),
                headerDecoration:
                    const pw.BoxDecoration(color: PdfColors.blue900),
                oddRowDecoration:
                    const pw.BoxDecoration(color: PdfColors.grey100),
                cellAlignments: {
                  0: pw.Alignment.center,
                  1: pw.Alignment.centerLeft,
                  2: pw.Alignment.center,
                  3: pw.Alignment.centerRight,
                  4: pw.Alignment.centerRight,
                },
                headers: [
                  'ITEM',
                  'DESCRIPCIÓN DEL BIEN / SERVICIO',
                  'CANT.',
                  'P. UNIT.',
                  'TOTAL'
                ],
                data: filasTabla,
              ),
              pw.SizedBox(height: 16),

              // TOTALES Y CUENTAS BANCARIAS EN PARALELO
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Expanded(
                    flex: 3,
                    child: pw.Container(
                      padding: const pw.EdgeInsets.all(10),
                      margin: const pw.EdgeInsets.only(right: 16),
                      decoration: pw.BoxDecoration(
                        color: PdfColors.grey100,
                        borderRadius: pw.BorderRadius.circular(4),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('CUENTAS BANCARIAS PARA DEPÓSITO:',
                              style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 9,
                                  color: PdfColors.blue900)),
                          pw.SizedBox(height: 4),
                          pw.Text(empresa.cuentaBancaria,
                              style: const pw.TextStyle(fontSize: 9)),
                        ],
                      ),
                    ),
                  ),
                  pw.Container(
                    width: 195,
                    padding: const pw.EdgeInsets.all(10),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.blue900),
                      borderRadius: pw.BorderRadius.circular(4),
                    ),
                    child: pw.Column(
                      children: [
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('Subtotal:',
                                style: const pw.TextStyle(fontSize: 10)),
                            pw.Text(
                                'S/ ${cotizacion.subtotalVenta.toStringAsFixed(2)}',
                                style: const pw.TextStyle(fontSize: 10)),
                          ],
                        ),
                        if (cotizacion.incluirIgv) ...[
                          pw.SizedBox(height: 4),
                          pw.Row(
                            mainAxisAlignment:
                                pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Text('IGV (18%):',
                                  style: const pw.TextStyle(fontSize: 10)),
                              pw.Text('S/ ${cotizacion.igv.toStringAsFixed(2)}',
                                  style: const pw.TextStyle(fontSize: 10)),
                            ],
                          ),
                        ],
                        pw.Divider(color: PdfColors.blue900),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('TOTAL:',
                                style: pw.TextStyle(
                                    fontWeight: pw.FontWeight.bold,
                                    fontSize: 12)),
                            pw.Text(
                              'S/ ${cotizacion.totalFinal.toStringAsFixed(2)}',
                              style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold,
                                  fontSize: 13,
                                  color: PdfColors.blue900),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              pw.Spacer(),

              // BLOQUE DE FIRMA CORPORATIVA
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Column(
                    children: [
                      pw.Container(
                          width: 180, height: 1, color: PdfColors.grey700),
                      pw.SizedBox(height: 4),
                      pw.Text(empresa.nombre.toUpperCase(),
                          style: pw.TextStyle(
                              fontSize: 9, fontWeight: pw.FontWeight.bold)),
                      pw.Text('Gerencia / Área Comercial',
                          style: const pw.TextStyle(
                              fontSize: 8, color: PdfColors.grey700)),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }
}
