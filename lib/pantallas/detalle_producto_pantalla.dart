import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'chat_pantalla.dart';
import 'editar_producto_pantalla.dart';
import 'perfil_publico_pantalla.dart';

class PantallaDetalleProducto extends StatefulWidget {
  final Map<String, dynamic> producto;

  const PantallaDetalleProducto({super.key, required this.producto});

  @override
  State<PantallaDetalleProducto> createState() => _PantallaDetalleProductoState();
}

class _PantallaDetalleProductoState extends State<PantallaDetalleProducto> {
  Map<String, dynamic>? vendedor;

  @override
  void initState() {
    super.initState();
    cargarVendedor();
  }

  Future<void> cargarVendedor() async {
    try {
      final data = await Supabase.instance.client
          .from('perfiles')
          .select()
          .eq('id', widget.producto['id_dueno'])
          .single();

      setState(() => vendedor = data);
    } catch (e) {
      print("ERROR VENDEDOR: $e");
    }
  }

  Future<String> crearConversacion() async {
    final uid = Supabase.instance.client.auth.currentUser!.id;
    final idProducto = widget.producto['id'];
    final idVendedor = widget.producto['id_dueno'];

    if (uid == idVendedor) {
      throw "No puedes chatear contigo mismo";
    }

    final existente = await Supabase.instance.client
        .from('conversaciones')
        .select()
        .eq('id_comprador', uid)
        .eq('id_producto', idProducto)
        .maybeSingle();

    if (existente != null) return existente['id'];

    final nueva = await Supabase.instance.client
        .from('conversaciones')
        .insert({
          'id_comprador': uid,
          'id_vendedor': idVendedor,
          'id_producto': idProducto,
        })
        .select()
        .single();

    return nueva['id'];
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.producto;
    final uid = Supabase.instance.client.auth.currentUser!.id;
    final esPropietario = uid == p['id_dueno'];

    return Scaffold(
      appBar: AppBar(
        title: Text(p['nombre']),
        actions: esPropietario
            ? [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () async {
                    final actualizado = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PantallaEditarProducto(producto: p),
                      ),
                    );

                    if (actualizado == true) {
                      cargarVendedor();
                    }
                  },
                )
              ]
            : null,
      ),

      body: vendedor == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  p['imagen_url'] != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            p['imagen_url'],
                            height: 250,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const Icon(Icons.error, size: 80),
                          ),
                        )
                      : Container(
                          height: 250,
                          width: double.infinity,
                          color: Colors.grey[300],
                          child: const Icon(Icons.image_not_supported, size: 80),
                        ),

                  const SizedBox(height: 20),

                  Text(
                    p['nombre'],
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "\$${p['precio']}",
                    style: const TextStyle(fontSize: 22, color: Colors.green),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    "Descripción",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    p['descripcion'],
                    style: const TextStyle(fontSize: 16),
                  ),

                  const SizedBox(height: 30),

                  const Text(
                    "Vendedor",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  ListTile(
                    leading: vendedor!['foto_perfil'] != null
                        ? CircleAvatar(
                            backgroundImage: NetworkImage(vendedor!['foto_perfil']),
                          )
                        : const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(vendedor!['nombre']),
                    subtitle: Text(vendedor!['correo']),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PerfilPublicoPantalla(idUsuario: vendedor!['id']),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton.icon(
                    icon: const Icon(Icons.chat),
                    label: const Text("Contactar al vendedor"),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    onPressed: () async {
                      try {
                        final idConversacion = await crearConversacion();

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PantallaChat(idConversacion: idConversacion),
                          ),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(e.toString())),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
    );
  }
}
