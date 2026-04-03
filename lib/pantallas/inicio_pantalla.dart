import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widgets/tarjeta_producto.dart';
import 'detalle_producto_pantalla.dart';
import '../modelos/producto.dart';

class PantallaInicio extends StatefulWidget {
  const PantallaInicio({super.key});

  @override
  State<PantallaInicio> createState() => _PantallaInicioState();
}

class _PantallaInicioState extends State<PantallaInicio> {
  List<dynamic> productos = [];
  bool cargando = true;
  late RealtimeChannel canalProductos;

  @override
  void initState() {
    super.initState();
    cargarProductos();
    escucharProductos();
  }

  Future<void> cargarProductos() async {
    setState(() => cargando = true);

    try {
      final data = await Supabase.instance.client
          .from('productos')
          .select()
          .eq('disponible', true)
          .order('fecha_creacion', ascending: false);

      if (mounted) {
        setState(() {
          productos = data;
          cargando = false;
        });
      }
    } catch (e) {
      print("ERROR PRODUCTOS: $e");
      if (mounted) setState(() => cargando = false);
    }
  }

  void escucharProductos() {
    canalProductos = Supabase.instance.client
        .channel('productos-changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'productos',
          callback: (payload) {
            cargarProductos();
          },
        )
        .subscribe();
  }

  @override
  void dispose() {
    canalProductos.unsubscribe();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Inicio")),

      body: cargando
          ? const Center(child: CircularProgressIndicator())

          : productos.isEmpty
              ? const Center(child: Text("No hay productos disponibles"))

              : RefreshIndicator(
                  onRefresh: cargarProductos,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: productos.length,
                    itemBuilder: (context, i) {
                      final p = productos[i];

                     return TarjetaProducto(
  producto: Producto.fromMap(p),
  alTocar: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PantallaDetalleProducto(producto: p),
      ),
    );
  },
);

                    },
                  ),
                ),
    );
  }
}
