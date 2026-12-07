import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PinLockScreen extends StatefulWidget {
  final Widget child;
  const PinLockScreen({super.key, required this.child});

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  final LocalAuthentication _localAuth = LocalAuthentication();
  static const String _pinKey = 'app_pin_seguridad';

  bool _cargando = true;
  bool _autenticado = false;
  bool _esConfiguracionInicial = false;
  bool _biometriaDisponible = false;

  String? _pinGuardado;
  String? _pinTemporalConfirmacion;
  String _pinIngresado = '';
  String _mensajeError = '';

  @override
  void initState() {
    super.initState();
    _inicializarSeguridad();
  }

  Future<void> _inicializarSeguridad() async {
    final prefs = await SharedPreferences.getInstance();
    final pin = prefs.getString(_pinKey);

    bool puedeBiometria = false;
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final isSupported = await _localAuth.isDeviceSupported();
      puedeBiometria = canCheck || isSupported;
    } catch (_) {
      puedeBiometria = false;
    }

    if (!mounted) return;
    setState(() {
      _pinGuardado = pin;
      _esConfiguracionInicial = (pin == null || pin.isEmpty);
      _biometriaDisponible = puedeBiometria;
      _cargando = false;
    });

    // Si ya tiene PIN y biometría disponible, lanza huella automáticamente al abrir
    if (!_esConfiguracionInicial && _biometriaDisponible) {
      _autenticarConBiometria();
    }
  }

  Future<void> _autenticarConBiometria() async {
    try {
      final didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'Usa tu huella o rostro para ingresar al Cotizador',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
      if (didAuthenticate && mounted) {
        setState(() => _autenticado = true);
      }
    } catch (_) {
      // Si el usuario cancela la huella, puede ingresar su PIN manualmente
    }
  }

  void _presionarNumero(String digito) {
    if (_pinIngresado.length >= 6) return;
    HapticFeedback.lightImpact();

    setState(() {
      _mensajeError = '';
      _pinIngresado += digito;
    });

    if (_pinIngresado.length == 6) {
      _validarPinCompleto();
    }
  }

  void _borrarDigito() {
    if (_pinIngresado.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() {
      _mensajeError = '';
      _pinIngresado = _pinIngresado.substring(0, _pinIngresado.length - 1);
    });
  }

  Future<void> _validarPinCompleto() async {
    await Future.delayed(const Duration(milliseconds: 120));

    if (_esConfiguracionInicial) {
      if (_pinTemporalConfirmacion == null) {
        // Primer ingreso del PIN nuevo -> pide confirmarlo
        setState(() {
          _pinTemporalConfirmacion = _pinIngresado;
          _pinIngresado = '';
        });
      } else {
        // Confirmación del PIN nuevo
        if (_pinIngresado == _pinTemporalConfirmacion) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_pinKey, _pinIngresado);
          if (!mounted) return;
          setState(() {
            _pinGuardado = _pinIngresado;
            _autenticado = true;
          });
        } else {
          HapticFeedback.heavyImpact();
          setState(() {
            _mensajeError = 'Los PIN no coinciden. Intenta de nuevo.';
            _pinTemporalConfirmacion = null;
            _pinIngresado = '';
          });
        }
      }
    } else {
      // Validación de ingreso normal
      if (_pinIngresado == _pinGuardado) {
        setState(() => _autenticado = true);
      } else {
        HapticFeedback.heavyImpact();
        setState(() {
          _mensajeError = 'PIN incorrecto';
          _pinIngresado = '';
        });
      }
    }
  }

  String get _tituloPantalla {
    if (_esConfiguracionInicial) {
      return _pinTemporalConfirmacion == null
          ? 'Crea tu clave PIN de 6 dígitos'
          : 'Confirma tu clave PIN';
    }
    return 'Ingresa tu clave PIN';
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Scaffold(
        backgroundColor: Color(0xFF1E3A8A),
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    if (_autenticado) {
      return widget.child;
    }

    return Scaffold(
      backgroundColor: const Color(0xFF1E3A8A),
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 2),
            const Icon(Icons.lock_outline, size: 54, color: Colors.white),
            const SizedBox(height: 16),
            Text(
              _tituloPantalla,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 28),
            // 6 círculos indicadores tipo Yape
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(6, (index) {
                final activo = index < _pinIngresado.length;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: activo ? Colors.white : Colors.white24,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 22,
              child: Text(
                _mensajeError,
                style: const TextStyle(
                  color: Color(0xFFFCA5A5),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Spacer(),
            // Teclado numérico en pantalla
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 36),
              child: Column(
                children: [
                  _filaTeclado(['1', '2', '3']),
                  const SizedBox(height: 16),
                  _filaTeclado(['4', '5', '6']),
                  const SizedBox(height: 16),
                  _filaTeclado(['7', '8', '9']),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Botón Huella (solo si ya creó PIN y el teléfono tiene sensor)
                      if (!_esConfiguracionInicial && _biometriaDisponible)
                        _botonAccion(
                          icon: Icons.fingerprint,
                          onTap: _autenticarConBiometria,
                        )
                      else
                        const SizedBox(width: 72, height: 72),
                      _botonNumero('0'),
                      _botonAccion(
                        icon: Icons.backspace_outlined,
                        onTap: _borrarDigito,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Spacer(flex: 2),
          ],
        ),
      ),
    );
  }

  Widget _filaTeclado(List<String> numeros) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: numeros.map((n) => _botonNumero(n)).toList(),
    );
  }

  Widget _botonNumero(String numero) {
    return InkWell(
      onTap: () => _presionarNumero(numero),
      borderRadius: BorderRadius.circular(36),
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.12),
        ),
        alignment: Alignment.center,
        child: Text(
          numero,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _botonAccion({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(36),
      child: SizedBox(
        width: 72,
        height: 72,
        child: Icon(icon, color: Colors.white, size: 30),
      ),
    );
  }
}
