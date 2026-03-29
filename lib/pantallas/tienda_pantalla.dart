import 'package:flutter/material.dart';
import '../modelos/producto.dart';
import '../modelos/usuario.dart';
import '../widgets/tarjeta_producto.dart';
import 'detalle_producto_pantalla.dart';

class PantallaTienda extends StatelessWidget {
  final List<Producto> productos;
  final Usuario usuarioActual;
  final Usuario Function(String) buscarUsuario;

  const PantallaTienda({
    super.key,
    required this.productos,
    required this.usuarioActual,
    required this.buscarUsuario,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tienda")),
      body: productos.isEmpty
          ? const Center(
              child: Text(
                "Aún no hay productos publicados",
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView(
              children: productos.map((producto) {
                final dueno = buscarUsuario(producto.idDueno);

                return TarjetaProducto(
                  producto: producto,
                  alTocar: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PantallaDetalleProducto(
                          producto: producto,
                          dueno: dueno,
                          usuarioActual: usuarioActual,
                          todosLosProductos: productos,
                        ),
                      ),
                    );
                  },
                );
              }).toList(),
            ),
    );
  }
}
