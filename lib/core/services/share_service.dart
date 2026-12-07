import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/cotizacion_model.dart';
import '../models/empresa_model.dart';
import 'pdf_service.dart';

class ShareService {
  static Future<void> compartirPdfNativo(
      Cotizacion cotizacion, EmpresaModel empresa) async {
    final bytes = await PdfService.generarCotizacionPdf(
      cotizacion: cotizacion,
      empresa: empresa,
    );
    final nombreArchivo =
        'Cotizacion_${cotizacion.id}_${cotizacion.cliente.replaceAll(' ', '_')}.pdf';
    await Printing.sharePdf(bytes: bytes, filename: nombreArchivo);
  }

  static void abrirVistaPreviaPdf(
      BuildContext context, Cotizacion cotizacion, EmpresaModel empresa) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: Text('Vista Previa - ${cotizacion.id}'),
          ),
          body: PdfPreview(
            build: (format) => PdfService.generarCotizacionPdf(
              cotizacion: cotizacion,
              empresa: empresa,
            ),
            canChangeOrientation: false,
            canChangePageFormat: false,
            canDebug: false,
            pdfFileName:
                'Cotizacion_${cotizacion.id}_${cotizacion.cliente.replaceAll(' ', '_')}.pdf',
          ),
        ),
      ),
    );
  }

  static Future<void> abrirWhatsApp(Cotizacion cotizacion) async {
    final limpio = cotizacion.telefono.replaceAll(RegExp(r'[^0-9]'), '');
    final numero = limpio.startsWith('51') ? limpio : '51$limpio';
    final mensaje = Uri.encodeComponent(
      'Hola ${cotizacion.cliente}, te envío la cotización N° ${cotizacion.id} por un total de S/ ${cotizacion.totalFinal.toStringAsFixed(2)}. Quedo atento a tus comentarios.',
    );
    final url = Uri.parse('https://wa.me/$numero?text=$mensaje');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  static Future<void> abrirCorreo(Cotizacion cotizacion) async {
    final asunto = Uri.encodeComponent(
        'Cotización N° ${cotizacion.id} - ${cotizacion.cliente}');
    final cuerpo = Uri.encodeComponent(
      'Estimado(a) ${cotizacion.cliente},\n\nAdjunto remitimos nuestra propuesta económica por el monto total de S/ ${cotizacion.totalFinal.toStringAsFixed(2)}.\n\nSaludos cordiales.',
    );
    final url =
        Uri.parse('mailto:${cotizacion.correo}?subject=$asunto&body=$cuerpo');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }
}
