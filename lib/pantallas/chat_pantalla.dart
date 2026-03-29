import 'package:flutter/material.dart';
import '../modelos/usuario.dart';
import '../servicios/servicio_chat.dart';

class PantallaChat extends StatefulWidget {
  final Conversacion conversacion;
  final Usuario usuarioActual;

  const PantallaChat({
    super.key,
    required this.conversacion,
    required this.usuarioActual,
  });

  @override
  State<PantallaChat> createState() => _PantallaChatState();
}

class _PantallaChatState extends State<PantallaChat> {
  final controladorMensaje = TextEditingController();

  void enviarMensaje() {
    if (controladorMensaje.text.trim().isEmpty) return;

    final mensaje = Mensaje(
      idRemitente: widget.usuarioActual.id,
      texto: controladorMensaje.text.trim(),
      fecha: DateTime.now(),
    );

    ServicioChat.enviarMensaje(widget.conversacion, mensaje);

    controladorMensaje.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final otro = widget.conversacion.otroUsuario(widget.usuarioActual.id);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Chat con ${otro.nombre}"),
            Text(
              "Producto: ${widget.conversacion.producto.nombre}",
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: widget.conversacion.mensajes.map((m) {
                final esMio = m.idRemitente == widget.usuarioActual.id;

                return Align(
                  alignment:
                      esMio ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: esMio ? Colors.blue[200] : Colors.grey[300],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(m.texto),
                  ),
                );
              }).toList(),
            ),
          ),

          const Divider(height: 1),

          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controladorMensaje,
                    decoration: const InputDecoration(
                      hintText: "Escribe un mensaje...",
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: enviarMensaje,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
