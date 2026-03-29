import 'dart:io';
import 'package:flutter/material.dart';
import '../modelos/usuario.dart';
import '../servicios/servicio_imagenes.dart';
import '../widgets/icono_mensajes.dart';
import 'lista_conversaciones_pantalla.dart';

class PantallaPerfil extends StatefulWidget {
  final Usuario usuarioActual;
  final bool tieneMensajes;

  const PantallaPerfil({
    super.key,
    required this.usuarioActual,
    required this.tieneMensajes,
  });

  @override
  State<PantallaPerfil> createState() => _PantallaPerfilState();
}

class _PantallaPerfilState extends State<PantallaPerfil> {
  late TextEditingController controladorNombre;
  late TextEditingController controladorDescripcion;
  late String foto;

  @override
  void initState() {
    super.initState();
    controladorNombre = TextEditingController(text: widget.usuarioActual.nombre);
    controladorDescripcion = TextEditingController(text: widget.usuarioActual.descripcion);
    foto = widget.usuarioActual.fotoPerfil;
  }

  void cambiarFoto() async {
    final ruta = await ServicioImagenes.seleccionarImagen();
    if (ruta != null) {
      setState(() => foto = ruta);
      widget.usuarioActual.fotoPerfil = ruta;
    }
  }

  void guardar() {
    widget.usuarioActual.nombre = controladorNombre.text;
    widget.usuarioActual.descripcion = controladorDescripcion.text;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Perfil actualizado")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mi perfil"),
        actions: [
          IconoMensajes(
            tieneNuevos: widget.tieneMensajes,
            alPresionar: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PantallaListaConversaciones(
                    usuarioActual: widget.usuarioActual,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: cambiarFoto,
              child: CircleAvatar(
                radius: 45,
                backgroundImage:
                    foto.isNotEmpty ? FileImage(File(foto)) : null,
                child: foto.isEmpty ? Text(widget.usuarioActual.nombre[0]) : null,
              ),
            ),

            TextField(
              controller: controladorNombre,
              decoration: const InputDecoration(labelText: "Nombre"),
            ),
            TextField(
              controller: controladorDescripcion,
              decoration: const InputDecoration(labelText: "Descripción"),
            ),

            const SizedBox(height: 16),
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
