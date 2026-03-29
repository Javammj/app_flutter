import 'package:flutter/material.dart';
import '../modelos/usuario.dart';
import '../modelos/producto.dart';
import '../servicios/servicio_chat.dart';
import 'tienda_pantalla.dart';
import 'mis_productos_pantalla.dart';
import 'perfil_pantalla.dart';

class PantallaHome extends StatefulWidget {
  final Usuario usuarioActual;

  const PantallaHome({super.key, required this.usuarioActual});

  @override
  State<PantallaHome> createState() => _PantallaHomeState();
}

class _PantallaHomeState extends State<PantallaHome> {
  int indice = 0;

  List<Usuario> usuarios = [];
  List<Producto> productos = [];

  @override
  void initState() {
    super.initState();

    usuarios = [widget.usuarioActual];

    productos = []; 
  }

  bool tieneMensajesNuevos() {
    final conversaciones =
        ServicioChat.obtenerConversacionesDe(widget.usuarioActual.id);

    return conversaciones.any((c) =>
        (c.comprador.id == widget.usuarioActual.id &&
            c.compradorTieneNuevos) ||
        (c.vendedor.id == widget.usuarioActual.id &&
            c.vendedorTieneNuevos));
  }

  @override
  Widget build(BuildContext context) {
    final paginas = [
      PantallaTienda(
        productos: productos,
        usuarioActual: widget.usuarioActual,
        buscarUsuario: (id) =>
            usuarios.firstWhere((u) => u.id == id),
      ),
      PantallaMisProductos(
        usuarioActual: widget.usuarioActual,
        productos: productos,
        agregarProducto: (p) => setState(() => productos.add(p)),
      ),
      PantallaPerfil(
        usuarioActual: widget.usuarioActual,
        tieneMensajes: tieneMensajesNuevos(),
      ),
    ];

    return Scaffold(
      body: paginas[indice],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: indice,
        onTap: (i) => setState(() => indice = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.store),
            label: "Tienda",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory),
            label: "Mis productos",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Perfil",
          ),
        ],
      ),
    );
  }
}
