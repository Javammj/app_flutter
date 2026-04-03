import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PantallaEditarProducto extends StatefulWidget {
  final Map<String, dynamic> producto;

  const PantallaEditarProducto({super.key, required this.producto});

  @override
  State<PantallaEditarProducto> createState() => _PantallaEditarProductoState();
}

class _PantallaEditarProductoState extends State<PantallaEditarProducto> {
  late TextEditingController nombreCtrl;
  late TextEditingController descripcionCtrl;
  late TextEditingController precioCtrl;

  File? nuevaImagen;
  bool cargando = false;

  @override
  void initState() {
    super.initState();
    nombreCtrl = TextEditingController(text: widget.producto['nombre']);
    descripcionCtrl = TextEditingController(text: widget.producto['descripcion']);
    precioCtrl = TextEditingController(text: widget.producto['precio'].toString());
  }

  Future<void> seleccionarImagen() async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(source: ImageSource.gallery);

    if (xfile != null) {
      setState(() => nuevaImagen = File(xfile.path));
    }
  }

  Future<String?> subirNuevaImagen() async {
    if (nuevaImagen == null) return widget.producto['imagen_url'];

    final uid = Supabase.instance.client.auth.currentUser!.id;
    final nombreArchivo = "${uid}_${DateTime.now().millisecondsSinceEpoch}.jpg";

    final bytes = await nuevaImagen!.readAsBytes();

    await Supabase.instance.client.storage
        .from('productos')
        .uploadBinary(
          nombreArchivo,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );

    return Supabase.instance.client.storage
        .from('productos')
        .getPublicUrl(nombreArchivo);
  }

  Future<void> guardarCambios() async {
    if (nombreCtrl.text.trim().isEmpty ||
        descripcionCtrl.text.trim().isEmpty ||
        precioCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Completa todos los campos")),
      );
      return;
    }

    final precio = double.tryParse(precioCtrl.text);
    if (precio == null || precio < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Precio inválido")),
      );
      return;
    }

    setState(() => cargando = true);

    try {
      final nuevaUrl = await subirNuevaImagen();

      await Supabase.instance.client
          .from('productos')
          .update({
            'nombre': nombreCtrl.text.trim(),
            'descripcion': descripcionCtrl.text.trim(),
            'precio': precio,
            'imagen_url': nuevaUrl,
          })
          .eq('id', widget.producto['id']);

      Navigator.pop(context, true);

    } catch (e) {
      print("ERROR EDITAR PRODUCTO: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error al guardar cambios: $e")),
        );
      }
    }

    setState(() => cargando = false);
  }

  Future<void> eliminarProducto() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar producto"),
        content: const Text("¿Seguro que deseas eliminar este producto? Esta acción no se puede deshacer."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Eliminar"),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    setState(() => cargando = true);

    try {
      await Supabase.instance.client
          .from('productos')
          .delete()
          .eq('id', widget.producto['id']);

      setState(() => cargando = false);
      Navigator.pop(context, true);

    } catch (e) {
      setState(() => cargando = false);
      print("ERROR ELIMINAR PRODUCTO: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error al eliminar producto: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Editar producto"),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: eliminarProducto,
          )
        ],
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: seleccionarImagen,
                    child: nuevaImagen != null
                        ? Image.file(nuevaImagen!, height: 180)
                        : (widget.producto['imagen_url'] != null
                            ? Image.network(widget.producto['imagen_url'], height: 180, errorBuilder: (context, error, stackTrace) => const Icon(Icons.error, size: 50))
                            : Container(
                                height: 180,
                                color: Colors.grey[300],
                                child: const Icon(Icons.add_a_photo, size: 50),
                              )),
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller: nombreCtrl,
                    decoration: const InputDecoration(labelText: "Nombre"),
                  ),
                  TextField(
                    controller: descripcionCtrl,
                    decoration: const InputDecoration(labelText: "Descripción"),
                    maxLines: 3,
                  ),
                  TextField(
                    controller: precioCtrl,
                    decoration: const InputDecoration(labelText: "Precio"),
                    keyboardType: TextInputType.number,
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: guardarCambios,
                    child: cargando
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Guardar cambios"),
                  ),
                ],
              ),
            ),
    );
  }
}
