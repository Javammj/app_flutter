import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PantallaPublicarProducto extends StatefulWidget {
  const PantallaPublicarProducto({super.key});

  @override
  State<PantallaPublicarProducto> createState() => _PantallaPublicarProductoState();
}

class _PantallaPublicarProductoState extends State<PantallaPublicarProducto> {
  final nombreCtrl = TextEditingController();
  final descripcionCtrl = TextEditingController();
  final precioCtrl = TextEditingController();

  File? imagen;
  bool cargando = false;

  Future<void> seleccionarImagen() async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(source: ImageSource.gallery);

    if (xfile != null) {
      setState(() => imagen = File(xfile.path));
    }
  }

  Future<String?> subirImagen() async {
    if (imagen == null) return null;

    final uid = Supabase.instance.client.auth.currentUser!.id;
    final nombreArchivo = "${uid}_${DateTime.now().millisecondsSinceEpoch}.jpg";

    final bytes = await imagen!.readAsBytes();

    final response = await Supabase.instance.client.storage
        .from('productos')
        .uploadBinary(nombreArchivo, bytes);

    if (response.isEmpty) return null;

    return Supabase.instance.client.storage
        .from('productos')
        .getPublicUrl(nombreArchivo);
  }

  Future<void> publicar() async {
    if (nombreCtrl.text.isEmpty ||
        descripcionCtrl.text.isEmpty ||
        precioCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Completa todos los campos")),
      );
      return;
    }

    setState(() => cargando = true);

    try {
      final imagenUrl = await subirImagen();
      final uid = Supabase.instance.client.auth.currentUser!.id;

      await Supabase.instance.client.from('productos').insert({
        'id_dueno': uid,
        'nombre': nombreCtrl.text.trim(),
        'descripcion': descripcionCtrl.text.trim(),
        'precio': double.parse(precioCtrl.text),
        'imagen_url': imagenUrl,
      });

      if (mounted) {
        setState(() => cargando = false);
        Navigator.pop(context);
      }
    } catch (e) {
      print("ERROR PUBLICAR: $e");
      if (mounted) {
        setState(() => cargando = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error al publicar: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Publicar producto")),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: seleccionarImagen,
                    child: imagen == null
                        ? Container(
                            height: 180,
                            width: double.infinity,
                            color: Colors.grey[300],
                            child: const Icon(Icons.add_a_photo, size: 50),
                          )
                        : Image.file(imagen!, height: 180),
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
                    onPressed: publicar,
                    child: const Text("Publicar"),
                  ),
                ],
              ),
            ),
    );
  }
}
