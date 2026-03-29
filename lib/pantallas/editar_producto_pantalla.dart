import 'dart:io';
import 'package:flutter/material.dart';
import '../modelos/producto.dart';
import '../servicios/servicio_imagenes.dart';

class PantallaEditarProducto extends StatefulWidget {
  final Producto producto;

  const PantallaEditarProducto({super.key, required this.producto});

  @override
  State<PantallaEditarProducto> createState() => _PantallaEditarProductoState();
}

class _PantallaEditarProductoState extends State<PantallaEditarProducto> {
  late TextEditingController controladorNombre;
  late TextEditingController controladorDescripcion;
  late TextEditingController controladorPrecio;
  late bool disponible;
  late String imagen;

  @override
  void initState() {
    super.initState();
    controladorNombre = TextEditingController(text: widget.producto.nombre);
    controladorDescripcion = TextEditingController(text: widget.producto.descripcion);
    controladorPrecio = TextEditingController(text: widget.producto.precio.toString());
    disponible = widget.producto.disponible;
    imagen = widget.producto.imagen;
  }

  void guardarCambios() {
    widget.producto.nombre = controladorNombre.text;
    widget.producto.descripcion = controladorDescripcion.text;
    widget.producto.precio = double.tryParse(controladorPrecio.text) ?? widget.producto.precio;
    widget.producto.disponible = disponible;
    widget.producto.imagen = imagen;

    Navigator.pop(context);
  }

  void cambiarImagen() async {
    final ruta = await ServicioImagenes.seleccionarImagen();
    if (ruta != null) {
      setState(() => imagen = ruta);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Editar producto")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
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

            SwitchListTile(
              title: const Text("Disponible"),
              value: disponible,
              onChanged: (v) => setState(() => disponible = v),
            ),

            ElevatedButton(
              onPressed: cambiarImagen,
              child: const Text("Cambiar imagen"),
            ),

            if (imagen.isNotEmpty)
              Image.file(File(imagen), height: 120),

            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: guardarCambios,
              child: const Text("Guardar cambios"),
            ),
          ],
        ),
      ),
    );
  }
}
