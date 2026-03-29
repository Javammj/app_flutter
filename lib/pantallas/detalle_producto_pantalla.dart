import 'dart:io';
import 'package:flutter/material.dart';
import '../modelos/producto.dart';
import '../modelos/usuario.dart';
import '../servicios/servicio_chat.dart';
import 'perfil_publico_pantalla.dart';
import 'chat_pantalla.dart';

class PantallaDetalleProducto extends StatelessWidget {
  final Producto producto;
  final Usuario dueno;
  final Usuario usuarioActual;
  final List<Producto> todosLosProductos;

  const PantallaDetalleProducto({
    super.key,
    required this.producto,
    required this.dueno,
    required this.usuarioActual,
    required this.todosLosProductos,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(producto.nombre)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PantallaPerfilPublico(
                      usuario: dueno,
                      productos: todosLosProductos
                          .where((p) => p.idDueno == dueno.id)
                          .toList(),
                    ),
                  ),
                );
              },
              child: CircleAvatar(
                radius: 40,
                backgroundImage: dueno.fotoPerfil.isNotEmpty
                    ? FileImage(File(dueno.fotoPerfil))
                    : null,
                child: dueno.fotoPerfil.isEmpty
                    ? Text(dueno.nombre[0])
                    : null,
              ),
            ),

            const SizedBox(height: 16),

            
            producto.imagen.isEmpty
                ? const Icon(Icons.image, size: 200)
                : Image.file(File(producto.imagen), height: 200),

            const SizedBox(height: 16),

            Text(producto.descripcion),
            const SizedBox(height: 8),

            Text(
              producto.disponible
                  ? "\$${producto.precio}"
                  : "AGOTADO",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: producto.disponible ? Colors.green : Colors.red,
              ),
            ),

            const Spacer(),

            
            if (producto.disponible)
              ElevatedButton(
                onPressed: () {
                  final conversacion = ServicioChat.crearConversacion(
                    comprador: usuarioActual,
                    vendedor: dueno,
                    producto: producto,
                  );

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PantallaChat(
                        conversacion: conversacion,
                        usuarioActual: usuarioActual,
                      ),
                    ),
                  );
                },
                child: const Text("Comprar producto"),
              ),
          ],
        ),
      ),
    );
  }
}
