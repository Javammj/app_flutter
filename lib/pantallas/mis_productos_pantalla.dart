import 'dart:io';
import 'package:flutter/material.dart';
import '../modelos/producto.dart';
import '../modelos/usuario.dart';
import '../servicios/servicio_imagenes.dart';
import 'editar_producto_pantalla.dart';

class PantallaMisProductos extends StatefulWidget {
  final Usuario usuarioActual;
  final List<Producto> productos;
  final void Function(Producto) agregarProducto;

  const PantallaMisProductos({
    super.key,
    required this.usuarioActual,
    required this.productos,
    required this.agregarProducto,
  });

  @override
  State<PantallaMisProductos> createState() => _PantallaMisProductosState();
}

class _PantallaMisProductosState extends State<PantallaMisProductos> {
  final controladorNombre = TextEditingController();
  final controladorDescripcion = TextEditingController();
  final controladorPrecio = TextEditingController();
  String imagenSeleccionada = "";

  void publicarProducto() {
    if (controladorNombre.text.isEmpty ||
        controladorDescripcion.text.isEmpty ||
        controladorPrecio.text.isEmpty ||
        imagenSeleccionada.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Completa todos los campos")),
      );
      return;
    }

    final precio = double.tryParse(controladorPrecio.text);
    if (precio == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Precio inválido")),
      );
      return;
    }

    final nuevo = Producto(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      idDueno: widget.usuarioActual.id,
      nombre: controladorNombre.text,
      descripcion: controladorDescripcion.text,
      precio: precio,
      imagen: imagenSeleccionada,
    );

    widget.agregarProducto(nuevo);

    controladorNombre.clear();
    controladorDescripcion.clear();
    controladorPrecio.clear();
    setState(() => imagenSeleccionada = "");

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Producto publicado")),
    );
  }

  void seleccionarImagen() async {
    final ruta = await ServicioImagenes.seleccionarImagen();
    if (ruta != null) {
      setState(() => imagenSeleccionada = ruta);
    }
  }

  @override
  Widget build(BuildContext context) {
    final misProductos =
        widget.productos.where((p) => p.idDueno == widget.usuarioActual.id).toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Mis productos")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "Publicar nuevo producto",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            TextField(
              controller: controladorNombre,
              decoration: const InputDecoration(labelText: "Nombre"),
            ),
            TextField(
              controller: controladorDescripcion,
              decoration: const InputDecoration(labelText: "Descripción"),
            ),
            TextField(
              controller: controladorPrecio,
              decoration: const InputDecoration(labelText: "Precio"),
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: seleccionarImagen,
              child: const Text("Cargar imagen"),
            ),

            if (imagenSeleccionada.isNotEmpty)
              Image.file(File(imagenSeleccionada), height: 120),

            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: publicarProducto,
              child: const Text("Publicar"),
            ),

            const Divider(),
            const Text(
              "Mis productos",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            ...misProductos.map((p) {
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  leading: p.imagen.isEmpty
                      ? const Icon(Icons.image)
                      : Image.file(File(p.imagen), width: 60, height: 60, fit: BoxFit.cover),
                  title: Text(p.nombre),
                  subtitle: Text(p.disponible ? "\$${p.precio}" : "AGOTADO"),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PantallaEditarProducto(producto: p),
                        ),
                      ).then((_) => setState(() {}));
                    },
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
