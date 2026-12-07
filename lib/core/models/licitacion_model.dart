class RequisitoLicitacion {
  String nombre;
  bool completado;

  RequisitoLicitacion({required this.nombre, this.completado = false});
}

class Licitacion {
  final String id;
  String titulo;
  String entidad;
  String fechaLimite;
  double montoReferencial;
  List<RequisitoLicitacion> requisitos;

  Licitacion({
    required this.id,
    required this.titulo,
    required this.entidad,
    required this.fechaLimite,
    required this.montoReferencial,
    required this.requisitos,
  });

  int get completadosCount => requisitos.where((r) => r.completado).length;
  double get progreso =>
      requisitos.isEmpty ? 0 : completadosCount / requisitos.length;
}
