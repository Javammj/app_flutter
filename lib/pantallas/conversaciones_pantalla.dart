import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'chat_pantalla.dart';

class PantallaConversaciones extends StatefulWidget {
  const PantallaConversaciones({super.key});

  @override
  State<PantallaConversaciones> createState() => _PantallaConversacionesState();
}

class _PantallaConversacionesState extends State<PantallaConversaciones> {
  List<dynamic> conversaciones = [];
  bool cargando = true;
  late RealtimeChannel canalConversaciones;

  @override
  void initState() {
    super.initState();
    cargarConversaciones();
    escucharConversaciones();
  }

  Future<void> cargarConversaciones() async {
    final uid = Supabase.instance.client.auth.currentUser!.id;

    try {
      final data = await Supabase.instance.client
          .from('conversaciones')
          .select('*, productos(nombre, imagen_url), perfiles_comprador:perfiles!conversaciones_id_comprador_fkey(nombre, foto_perfil), perfiles_vendedor:perfiles!conversaciones_id_vendedor_fkey(nombre, foto_perfil)')
          .or('id_comprador.eq.$uid,id_vendedor.eq.$uid')
          .order('ultima_actualizacion', ascending: false);

      if (mounted) {
        setState(() {
          conversaciones = data;
          cargando = false;
        });
      }
    } catch (e) {
      print("ERROR CARGAR CONVERSACIONES: $e");
      if (mounted) {
        setState(() => cargando = false);
      }
    }
  }

  void escucharConversaciones() {
    canalConversaciones = Supabase.instance.client
        .channel('conversaciones-changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'conversaciones',
          callback: (payload) {
            cargarConversaciones();
          },
        )
        .subscribe();
  }

  @override
  void dispose() {
    canalConversaciones.unsubscribe();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (cargando) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Conversaciones")),
      body: conversaciones.isEmpty
          ? const Center(child: Text("No tienes conversaciones"))
          : ListView.builder(
              itemCount: conversaciones.length,
              itemBuilder: (context, i) {
                final c = conversaciones[i];
                final uid = Supabase.instance.client.auth.currentUser!.id;

                final soyComprador = c['id_comprador'] == uid;

                final otroUsuario = soyComprador
                    ? c['perfiles_vendedor']
                    : c['perfiles_comprador'];

                final producto = c['productos'];

                final hayNuevos = soyComprador
                    ? c['comprador_tiene_nuevos']
                    : c['vendedor_tiene_nuevos'];

                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: otroUsuario['foto_perfil'] != null
                        ? NetworkImage(otroUsuario['foto_perfil'])
                        : null,
                    child: otroUsuario['foto_perfil'] == null
                        ? const Icon(Icons.person)
                        : null,
                  ),
                  title: Text(otroUsuario['nombre']),
                  subtitle: Text(producto['nombre']),
                  trailing: hayNuevos
                      ? const Icon(Icons.mark_chat_unread, color: Colors.red)
                      : null,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PantallaChat(
                          idConversacion: c['id'],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
