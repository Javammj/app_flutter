import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'editar_perfil_pantalla.dart';
import 'detalle_producto_pantalla.dart';
import 'login_pantalla.dart';

class PantallaPerfil extends StatefulWidget {
  final dynamic usuarioActual;

  const PantallaPerfil({super.key, required this.usuarioActual});

  @override
  State<PantallaPerfil> createState() => _PantallaPerfilState();
}

class _PantallaPerfilState extends State<PantallaPerfil> {
  Map<String, dynamic>? perfil;
  List<dynamic> productos = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarDatos();
  }

  Future<void> cargarDatos() async {
    try {
      final uid = widget.usuarioActual.id;

      final p = await Supabase.instance.client
          .from('perfiles')
          .select()
          .eq('id', uid)
          .single();

      final prods = await Supabase.instance.client
          .from('productos')
          .select()
          .eq('id_dueno', uid)
          .order('fecha_creacion', ascending: false);

      setState(() {
        perfil = p;
        productos = prods;
        cargando = false;
      });
    } catch (e) {
      print("ERROR PERFIL: $e");
      setState(() => cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (cargando) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (perfil == null) {
      return const Scaffold(
        body: Center(child: Text("No se pudo cargar el perfil")),
      );
    }

    final foto = perfil!['foto_perfil'];
    final tieneFoto = foto != null && foto.toString().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mi perfil"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
              if (mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const PantallaLogin()),
                  (route) => false,
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final actualizado = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditarPerfilPantalla(perfil: perfil!),
                ),
              );

              if (actualizado == true) {
                cargarDatos();
              }
            },
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: cargarDatos,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundImage: tieneFoto ? NetworkImage(foto) : null,
                child: !tieneFoto
                    ? const Icon(Icons.person, size: 50)
                    : null,
              ),

              const SizedBox(height: 16),

              Text(
                perfil!['nombre'],
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                perfil!['descripcion'] ?? "Sin descripción",
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 20),

              const Divider(),
              const SizedBox(height: 10),

              const Text(
                "Mis productos",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              productos.isEmpty
                  ? const Text("No tienes productos publicados")
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: productos.length,
                      itemBuilder: (context, i) {
                        final p = productos[i];

                        return ListTile(
                          leading: p['imagen_url'] != null &&
                                  p['imagen_url'].toString().isNotEmpty
                              ? Image.network(
                                  p['imagen_url'],
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.error),
                                )
                              : const Icon(Icons.image_not_supported),
                          title: Text(p['nombre']),
                          subtitle: Text("\$${p['precio']}"),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    PantallaDetalleProducto(producto: p),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
