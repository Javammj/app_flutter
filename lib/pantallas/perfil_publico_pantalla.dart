import 'dart:io';
import 'package:flutter/material.dart';
import '../modelos/usuario.dart';
import '../modelos/producto.dart';

class PantallaPerfilPublico extends StatelessWidget {
  final Usuario usuario;
  final List<Producto> productos;

  const PantallaPerfilPublico({
    super.key,
    required this.usuario,
    required this.productos,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Perfil de ${usuario.nombre}")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 45,
              backgroundImage:
                  usuario.fotoPerfil.isNotEmpty ? FileImage(File(usuario.fotoPerfil)) : null,
              child: usuario.fotoPerfil.isEmpty ? Text(usuario.nombre[0]) : null,
            ),

            const SizedBox(height: 8),
            Text(usuario.nombre, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(usuario.descripcion),

            const SizedBox(height: 16),
            const Text("Productos publicados:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

            Expanded(
              child: ListView(
                children: productos.map((p) {
                  return ListTile(
                    leading: p.imagen.isEmpty
                        ? const Icon(Icons.image)
                        : Image.file(File(p.imagen), width: 60, height: 60, fit: BoxFit.cover),
                    title: Text(p.nombre),
                    subtitle: Text(p.disponible ? "\$${p.precio}" : "AGOTADO"),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
