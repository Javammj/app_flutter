import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PantallaChat extends StatefulWidget {
  final String idConversacion;

  const PantallaChat({super.key, required this.idConversacion});

  @override
  State<PantallaChat> createState() => _PantallaChatState();
}

class _PantallaChatState extends State<PantallaChat> {
  final textoCtrl = TextEditingController();
  final scrollCtrl = ScrollController();

  List<dynamic> mensajes = [];
  bool cargando = true;
  late RealtimeChannel canal;

  @override
  void initState() {
    super.initState();
    cargarMensajes();
    escucharMensajes();
    marcarComoLeido();
  }

  @override
  void dispose() {
    canal.unsubscribe();
    scrollCtrl.dispose();
    textoCtrl.dispose();
    super.dispose();
  }

  Future<void> cargarMensajes() async {
    try {
      final data = await Supabase.instance.client
          .from('mensajes')
          .select()
          .eq('id_conversacion', widget.idConversacion)
          .order('fecha_envio', ascending: true);

      setState(() {
        mensajes = data;
        cargando = false;
      });

      Future.delayed(const Duration(milliseconds: 100), () {
        if (scrollCtrl.hasClients) {
          scrollCtrl.jumpTo(scrollCtrl.position.maxScrollExtent);
        }
      });
    } catch (e) {
      print("ERROR CARGAR MENSAJES: $e");
    }
  }

  void escucharMensajes() {
    canal = Supabase.instance.client
        .channel('chat-${widget.idConversacion}')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'mensajes',
          callback: (payload) {
            final nuevo = payload.newRecord;

            if (nuevo['id_conversacion'] == widget.idConversacion) {
              setState(() => mensajes.add(nuevo));

              Future.delayed(const Duration(milliseconds: 100), () {
                if (scrollCtrl.hasClients) {
                  scrollCtrl.jumpTo(scrollCtrl.position.maxScrollExtent);
                }
              });

              marcarComoLeido();
            }
          },
        )
        .subscribe();
  }

  Future<void> marcarComoLeido() async {
    final uid = Supabase.instance.client.auth.currentUser!.id;

    final conv = await Supabase.instance.client
        .from('conversaciones')
        .select()
        .eq('id', widget.idConversacion)
        .single();

    final esComprador = conv['id_comprador'] == uid;

    await Supabase.instance.client
        .from('conversaciones')
        .update({
          esComprador
              ? 'comprador_tiene_nuevos'
              : 'vendedor_tiene_nuevos': false,
        })
        .eq('id', widget.idConversacion);
  }

  Future<void> enviarMensaje() async {
    final texto = textoCtrl.text.trim();
    if (texto.isEmpty) return;

    final uid = Supabase.instance.client.auth.currentUser!.id;

    textoCtrl.clear();

    try {
      await Supabase.instance.client.from('mensajes').insert({
        'id_conversacion': widget.idConversacion,
        'id_remitente': uid,
        'texto': texto,
      });

      final conv = await Supabase.instance.client
          .from('conversaciones')
          .select()
          .eq('id', widget.idConversacion)
          .single();

      final esComprador = conv['id_comprador'] == uid;

      await Supabase.instance.client
          .from('conversaciones')
          .update({
            'ultima_actualizacion': DateTime.now().toIso8601String(),
            'comprador_tiene_nuevos': !esComprador,
            'vendedor_tiene_nuevos': esComprador,
          })
          .eq('id', widget.idConversacion);

    } catch (e) {
      print("ERROR ENVIAR MENSAJE: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error al enviar mensaje")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Chat")),
      body: Column(
        children: [
          Expanded(
            child: cargando
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    controller: scrollCtrl,
                    itemCount: mensajes.length,
                    itemBuilder: (context, i) {
                      final m = mensajes[i];
                      final soyYo = m['id_remitente'] ==
                          Supabase.instance.client.auth.currentUser!.id;

                      return Align(
                        alignment:
                            soyYo ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          margin: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: soyYo ? Colors.blue : Colors.grey[300],
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            m['texto'],
                            style: TextStyle(
                              color: soyYo ? Colors.white : Colors.black,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),

          SafeArea(
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: textoCtrl,
                    decoration: const InputDecoration(
                      hintText: "Escribe un mensaje...",
                      contentPadding: EdgeInsets.symmetric(horizontal: 12),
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

