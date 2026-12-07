import 'package:shared_preferences/shared_preferences.dart';

class EmpresaModel {
  String nombre;
  String ruc;
  String direccion;
  String telefono;
  String correo;
  String cuentaBancaria;
  String validezOferta;

  EmpresaModel({
    this.nombre = 'MI EMPRESA S.A.C.',
    this.ruc = '20600000001',
    this.direccion = 'Av. Principal 123, Perú',
    this.telefono = '999 888 777',
    this.correo = 'ventas@miempresa.pe',
    this.cuentaBancaria =
        'BCP Soles: 191-00000000-0-00 | CCI: 00219100000000000000',
    this.validezOferta = '15 días calendario',
  });

  Future<void> guardar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('emp_nombre', nombre);
    await prefs.setString('emp_ruc', ruc);
    await prefs.setString('emp_direccion', direccion);
    await prefs.setString('emp_telefono', telefono);
    await prefs.setString('emp_correo', correo);
    await prefs.setString('emp_banco', cuentaBancaria);
    await prefs.setString('emp_validez', validezOferta);
  }

  static Future<EmpresaModel> cargar() async {
    final prefs = await SharedPreferences.getInstance();
    return EmpresaModel(
      nombre: prefs.getString('emp_nombre') ?? 'MI EMPRESA S.A.C.',
      ruc: prefs.getString('emp_ruc') ?? '20600000001',
      direccion: prefs.getString('emp_direccion') ?? 'Av. Principal 123, Perú',
      telefono: prefs.getString('emp_telefono') ?? '999 888 777',
      correo: prefs.getString('emp_correo') ?? 'ventas@miempresa.pe',
      cuentaBancaria: prefs.getString('emp_banco') ??
          'BCP Soles: 191-00000000-0-00 | CCI: 00219100000000000000',
      validezOferta: prefs.getString('emp_validez') ?? '15 días calendario',
    );
  }
}
