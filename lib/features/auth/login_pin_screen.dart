import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../main.dart';

class LoginPinScreen extends StatefulWidget {
  const LoginPinScreen({super.key});

  @override
  State<LoginPinScreen> createState() => _LoginPinScreenState();
}

class _LoginPinScreenState extends State<LoginPinScreen> {
  final LocalAuthentication _auth = LocalAuthentication();
  String? _pinGuardado;
  String _pinIngresado = '';
  bool _esRegistro = false;
  String _mensaje = 'Ingresa tu clave de 6 dígitos';

  @override
  void initState() {
    super.initState();
    _verificarEstadoCuenta();
  }

  Future<void> _verificarEstadoCuenta() async {
    final prefs = await SharedPreferences.getInstance();
    final pin = prefs.getString('user_pin');
    setState(() {
      _pinGuardado = pin;
      if (pin == null) {
        _esRegistro = true;
        _mensaje = 'Crea tu clave nueva de 6 dígitos';
      } else {
        _intentarBiometria();
      }
    });
  }

  Future<void> _intentarBiometria() async {
    try {
      final puedeBiometria = await _auth.canCheckBiometrics;
      if (puedeBiometria) {
        final autenticado = await _auth.authenticate(
          localizedReason: 'Usa tu huella para ingresar al Cotizador',
          options: const AuthenticationOptions(biometricOnly: true),
        );
        if (autenticado && mounted) _irAlSistema();
      }
    } catch (_) {}
  }

  void _presionarNumero(String num) async {
    if (_pinIngresado.length >= 6) return;
    setState(() => _pinIngresado += num);

    if (_pinIngresado.length == 6) {
      if (_esRegistro) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_pin', _pinIngresado);
        if (mounted) _irAlSistema();
      } else {
        if (_pinIngresado == _pinGuardado) {
          _irAlSistema();
        } else {
          setState(() {
            _pinIngresado = '';
            _mensaje = 'Clave incorrecta. Intenta de nuevo';
          });
        }
      }
    }
  }

  void _borrarNumero() {
    if (_pinIngresado.isNotEmpty) {
      setState(() =>
          _pinIngresado = _pinIngresado.substring(0, _pinIngresado.length - 1));
    }
  }

  void _irAlSistema() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const PrincipalScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E3A8A),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SizedBox(height: 30),
            Column(
              children: [
                const Icon(Icons.lock_person, size: 64, color: Colors.white),
                const SizedBox(height: 16),
                Text(
                  _esRegistro ? 'Configura tu Acceso' : 'Bienvenido',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(_mensaje,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 16)),
                const SizedBox(height: 24),
                // CÍRCULOS DE PIN ESTILO YAPE
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(6, (index) {
                    final lleno = index < _pinIngresado.length;
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: lleno ? Colors.greenAccent : Colors.white24,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                    );
                  }),
                ),
              ],
            ),
            // TECLADO NUMÉRICO GRANDE
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 30),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                children: [
                  for (var fila in [
                    ['1', '2', '3'],
                    ['4', '5', '6'],
                    ['7', '8', '9'],
                  ])
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: fila.map((n) => _botonTeclado(n)).toList(),
                    ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        onPressed: _esRegistro ? null : _intentarBiometria,
                        icon: Icon(Icons.fingerprint,
                            size: 36,
                            color: _esRegistro
                                ? Colors.transparent
                                : const Color(0xFF1E3A8A)),
                      ),
                      _botonTeclado('0'),
                      IconButton(
                        onPressed: _borrarNumero,
                        icon: const Icon(Icons.backspace_outlined, size: 30),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _botonTeclado(String numero) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        onTap: () => _presionarNumero(numero),
        borderRadius: BorderRadius.circular(40),
        child: Container(
          width: 72,
          height: 72,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.grey[100],
          ),
          child: Text(
            numero,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
