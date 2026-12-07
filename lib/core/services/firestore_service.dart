import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cotizacion_model.dart';

class FirestoreService {
  final _coleccion = FirebaseFirestore.instance.collection('cotizaciones');

  Stream<List<Cotizacion>> escucharCotizaciones() {
    return _coleccion.orderBy('fecha', descending: true).snapshots().map(
        (snapshot) => snapshot.docs
            .map((doc) => Cotizacion.fromMap(doc.data(), documentId: doc.id))
            .toList());
  }

  Future<void> guardarCotizacion(Cotizacion cotizacion) async {
    final docRef = cotizacion.id.trim().isEmpty
        ? _coleccion.doc()
        : _coleccion.doc(cotizacion.id);

    final datos = cotizacion.toMap();
    datos['id'] = docRef.id;

    await docRef.set(datos, SetOptions(merge: true));
  }

  Future<void> eliminarCotizacion(String id) async {
    await _coleccion.doc(id).delete();
  }
}
