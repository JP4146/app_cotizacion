import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'core/models/cotizacion_model.dart';
import 'core/models/empresa_model.dart';
import 'core/services/firestore_service.dart';
import 'features/auth/pin_lock_screen.dart';
import 'features/bandeja/bandeja_screen.dart';
import 'features/configuracion/empresa_screen.dart';
import 'features/cotizador/cotizador_screen.dart';
import 'features/licitaciones/licitaciones_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const CotizadorApp());
}

class CotizadorApp extends StatelessWidget {
  const CotizadorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cotizador Empresarial',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1E3A8A),
        scaffoldBackgroundColor: const Color(0xFFF3F4F6),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1E3A8A),
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
      ),
      home: const PinLockScreen(
        child: PrincipalScreen(),
      ),
    );
  }
}

class PrincipalScreen extends StatefulWidget {
  const PrincipalScreen({super.key});

  @override
  State<PrincipalScreen> createState() => _PrincipalScreenState();
}

class _PrincipalScreenState extends State<PrincipalScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  int _indiceActual = 0;
  EmpresaModel _empresa = EmpresaModel();
  Cotizacion? _cotizacionEnEdicion;

  @override
  void initState() {
    super.initState();
    _cargarEmpresa();
  }

  Future<void> _cargarEmpresa() async {
    final emp = await EmpresaModel.cargar();
    if (mounted) {
      setState(() => _empresa = emp);
    }
  }

  void _abrirCotizadorConDatos(Cotizacion cot) {
    setState(() {
      _cotizacionEnEdicion = cot;
      _indiceActual = 1;
    });
  }

  Future<void> _guardarCotizacion(Cotizacion cot) async {
    try {
      await _firestoreService.guardarCotizacion(cot);
      if (mounted) {
        setState(() {
          _cotizacionEnEdicion = null;
          _indiceActual =
              0; // Regresa automáticamente a la bandeja para verla guardada
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cotización guardada en la nube correctamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar en Firebase: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final titulos = [
      'Bandeja de Cotizaciones',
      'Cotizador Rápido',
      'Licitaciones'
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          titulos[_indiceActual],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, size: 28),
            tooltip: 'Configurar Membrete PDF',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EmpresaScreen(
                    empresa: _empresa,
                    onGuardar: (nueva) => setState(() => _empresa = nueva),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<List<Cotizacion>>(
        stream: _firestoreService.escucharCotizaciones(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  'Error de conexión con Firestore:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final cotizacionesNube = snapshot.data ?? [];

          final pantallas = [
            BandejaScreen(
              cotizaciones: cotizacionesNube,
              empresa: _empresa,
              onEditarCotizacion: _abrirCotizadorConDatos,
            ),
            CotizadorScreen(
              cotizacionInicial: _cotizacionEnEdicion,
              empresa: _empresa,
              onGuardarCotizacion: _guardarCotizacion,
            ),
            const LicitacionesScreen(),
          ];

          return pantallas[_indiceActual];
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceActual,
        onDestinationSelected: (idx) => setState(() {
          if (idx != 1) _cotizacionEnEdicion = null;
          _indiceActual = idx;
        }),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.inbox_outlined),
              selectedIcon: Icon(Icons.inbox),
              label: 'Bandeja'),
          NavigationDestination(
              icon: Icon(Icons.calculate_outlined),
              selectedIcon: Icon(Icons.calculate),
              label: 'Cotizar'),
          NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment),
              label: 'Licitaciones'),
        ],
      ),
    );
  }
}
