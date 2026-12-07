import 'package:cloud_firestore/cloud_firestore.dart';

class ItemCotizacion {
  String descripcion;
  double cantidad;
  double costoUnitario;

  ItemCotizacion({
    required this.descripcion,
    required this.cantidad,
    required this.costoUnitario,
  });

  double get subtotal => cantidad * costoUnitario;

  Map<String, dynamic> toMap() {
    return {
      'descripcion': descripcion,
      'cantidad': cantidad,
      'costoUnitario': costoUnitario,
    };
  }

  factory ItemCotizacion.fromMap(Map<String, dynamic> map) {
    return ItemCotizacion(
      descripcion: map['descripcion']?.toString() ?? '',
      cantidad: (map['cantidad'] as num?)?.toDouble() ?? 0.0,
      costoUnitario: (map['costoUnitario'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class Cotizacion {
  final String id;
  String cliente;
  String telefono;
  String correo;
  String detalleSolicitud;
  String estado; // 'Pendiente', 'Cotizada', 'Ganada'
  DateTime fecha;
  List<ItemCotizacion> items;
  double manoObra;
  double flete;
  double porcentajeMargen;
  bool incluirIgv;

  Cotizacion({
    required this.id,
    required this.cliente,
    this.telefono = '',
    this.correo = '',
    this.detalleSolicitud = '',
    this.estado = 'Pendiente',
    DateTime? fecha,
    List<ItemCotizacion>? items,
    this.manoObra = 0.0,
    this.flete = 0.0,
    this.porcentajeMargen = 25.0,
    this.incluirIgv = true,
  })  : fecha = fecha ?? DateTime.now(),
        items = items ?? [];

  double get costoMateriales =>
      items.fold(0.0, (sum, item) => sum + item.subtotal);

  double get costoBaseTotal => costoMateriales + manoObra + flete;

  double get gananciaNeta => costoBaseTotal * (porcentajeMargen / 100);

  double get subtotalVenta => costoBaseTotal + gananciaNeta;

  double get igv => incluirIgv ? subtotalVenta * 0.18 : 0.0;

  double get totalFinal => subtotalVenta + igv;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cliente': cliente,
      'telefono': telefono,
      'correo': correo,
      'detalleSolicitud': detalleSolicitud,
      'estado': estado,
      'fecha': Timestamp.fromDate(fecha),
      'items': items.map((item) => item.toMap()).toList(),
      'manoObra': manoObra,
      'flete': flete,
      'porcentajeMargen': porcentajeMargen,
      'incluirIgv': incluirIgv,
    };
  }

  factory Cotizacion.fromMap(Map<String, dynamic> map, {String? documentId}) {
    DateTime parsedFecha = DateTime.now();
    final rawFecha = map['fecha'];
    if (rawFecha is Timestamp) {
      parsedFecha = rawFecha.toDate();
    } else if (rawFecha is String) {
      parsedFecha = DateTime.tryParse(rawFecha) ?? DateTime.now();
    }

    final rawItems = map['items'] as List<dynamic>? ?? [];
    final parsedItems = rawItems
        .map((e) => ItemCotizacion.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();

    return Cotizacion(
      id: documentId ?? map['id']?.toString() ?? '',
      cliente: map['cliente']?.toString() ?? 'Sin nombre',
      telefono: map['telefono']?.toString() ?? '',
      correo: map['correo']?.toString() ?? '',
      detalleSolicitud: map['detalleSolicitud']?.toString() ?? '',
      estado: map['estado']?.toString() ?? 'Pendiente',
      fecha: parsedFecha,
      items: parsedItems,
      manoObra: (map['manoObra'] as num?)?.toDouble() ?? 0.0,
      flete: (map['flete'] as num?)?.toDouble() ?? 0.0,
      porcentajeMargen: (map['porcentajeMargen'] as num?)?.toDouble() ?? 25.0,
      incluirIgv: map['incluirIgv'] as bool? ?? true,
    );
  }
}
