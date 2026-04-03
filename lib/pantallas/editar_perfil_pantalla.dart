import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditarPerfilPantalla extends StatefulWidget {
  final Map<String, dynamic> perfil;

  const EditarPerfilPantalla({super.key, required this.perfil});

  @override
  State<EditarPerfilPantalla> createState() => _EditarPerfilPantallaState();
}

class _EditarPerfilPantallaState extends State<EditarPerfilPantalla> {
  final nombreCtrl = TextEditingController();
  final descripcionCtrl = TextEditingController();
  File? nuevaFoto;
  bool cargando = false;

  @override
  void initState() {
    super.initState();
    nombreCtrl.text = widget.perfil['nombre'] ?? "";
    descripcionCtrl.text = widget.perfil['descripcion'] ?? "";
  }

  Future<void> seleccionarFoto() async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(source: ImageSource.gallery);

    if (xfile != null) {
      setState(() => nuevaFoto = File(xfile.path));
    }
  }

  Future<String?> subirFoto() async {
    if (nuevaFoto == null) return widget.perfil['foto_perfil'];

    final uid = Supabase.instance.client.auth.currentUser!.id;
    final nombreArchivo = "perfil_$uid.jpg";
    final bytes = await nuevaFoto!.readAsBytes();

    await Supabase.instance.client.storage
        .from('perfiles')
        .uploadBinary(
          nombreArchivo,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );

    return Supabase.instance.client.storage
        .from('perfiles')
        .getPublicUrl(nombreArchivo);
  }

  Future<void> guardar() async {
    setState(() => cargando = true);

    try {
      final fotoUrl = await subirFoto();

      await Supabase.instance.client
          .from('perfiles')
          .update({
            'nombre': nombreCtrl.text.trim(),
            'descripcion': descripcionCtrl.text.trim(),
            'foto_perfil': fotoUrl,
          })
          .eq('id', widget.perfil['id']);

      setState(() => cargando = false);
      Navigator.pop(context, true);
    } catch (e) {
      setState(() => cargando = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error al guardar: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final fotoActual = widget.perfil['foto_perfil'];

    final tieneFoto = fotoActual != null && fotoActual.toString().isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text("Editar perfil")),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: seleccionarFoto,
                    child: CircleAvatar(
                      radius: 50,
                      backgroundImage: nuevaFoto != null
                          ? FileImage(nuevaFoto!)
                          : (tieneFoto
                              ? NetworkImage(fotoActual)
                              : null),
                      child: (nuevaFoto == null && !tieneFoto)
                          ? const Icon(Icons.person, size: 50)
                          : null,
                    ),
                  ),

                  const SizedBox(height: 20),

                  TextField(
                    controller: nombreCtrl,
                    decoration: const InputDecoration(labelText: "Nombre"),
                  ),

                  TextField(
                    controller: descripcionCtrl,
                    decoration: const InputDecoration(labelText: "Descripción"),
                    maxLines: 3,
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: guardar,
                    child: const Text("Guardar cambios"),
                  ),
                ],
              ),
            ),
    );
  }
}
