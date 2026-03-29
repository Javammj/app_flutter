import 'dart:io';
import 'package:flutter/material.dart';
import '../modelos/usuario.dart';
import '../servicios/servicio_chat.dart';
import 'chat_pantalla.dart';

class PantallaListaConversaciones extends StatefulWidget {
  final Usuario usuarioActual;

  const PantallaListaConversaciones({
    super.key,
    required this.usuarioActual,
  });

  @override
  State<PantallaListaConversaciones> createState() =>
      _PantallaListaConversacionesState();
}

class _PantallaListaConversacionesState
    extends State<PantallaListaConversaciones> {
  @override
  Widget build(BuildContext context) {
    final conversaciones =
        ServicioChat.obtenerConversacionesDe(widget.usuarioActual.id);

    return Scaffold(
      appBar: AppBar(title: const Text("Mensajes")),
      body: conversaciones.isEmpty
          ? const Center(
              child: Text(
                "No tienes conversaciones",
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView(
              children: conversaciones.map((conv) {
                final otro = conv.otroUsuario(widget.usuarioActual.id);

                final tieneNuevos = (conv.comprador.id == widget.usuarioActual.id &&
                        conv.compradorTieneNuevos) ||
                    (conv.vendedor.id == widget.usuarioActual.id &&
                        conv.vendedorTieneNuevos);

                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: otro.fotoPerfil.isNotEmpty
                        ? FileImage(File(otro.fotoPerfil))
                        : null,
                    child: otro.fotoPerfil.isEmpty ? Text(otro.nombre[0]) : null,
                  ),
                  title: Text(otro.nombre),
                  subtitle: Text(conv.ultimoMensaje()),
                  trailing: tieneNuevos
                      ? const Icon(Icons.circle, color: Colors.red, size: 12)
                      : null,
                  onTap: () {
                    ServicioChat.marcarLeido(conv, widget.usuarioActual.id);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PantallaChat(
                          conversacion: conv,
                          usuarioActual: widget.usuarioActual,
                        ),
                      ),
                    ).then((_) => setState(() {}));
                  },
                );
              }).toList(),
            ),
    );
  }
}
