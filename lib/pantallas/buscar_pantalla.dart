import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'detalle_producto_pantalla.dart';

class PantallaBuscar extends StatefulWidget {
  const PantallaBuscar({super.key});

  @override
  State<PantallaBuscar> createState() => _PantallaBuscarState();
}

class _PantallaBuscarState extends State<PantallaBuscar> {
  final busquedaCtrl = TextEditingController();
  List<dynamic> resultados = [];
  bool cargando = false;

  Future<void> buscar() async {
    final texto = busquedaCtrl.text.trim();

    if (texto.isEmpty) {
      setState(() => resultados = []);
      return;
    }

    setState(() => cargando = true);

    try {
      final data = await Supabase.instance.client
          .from('productos')
          .select()
          .ilike('nombre', '%$texto%')
          .eq('disponible', true)
          .order('fecha_creacion', ascending: false);

      setState(() => resultados = data);
    } catch (e) {
      print("ERROR BUSCAR: $e");
    }

    setState(() => cargando = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Buscar")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: busquedaCtrl,
              decoration: InputDecoration(
                labelText: "Buscar productos",
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: buscar,
                ),
              ),
              onSubmitted: (_) => buscar(),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: cargando
                  ? const Center(child: CircularProgressIndicator())
                  : resultados.isEmpty
                      ? const Center(child: Text("Sin resultados"))
                      : ListView.builder(
                          itemCount: resultados.length,
                          itemBuilder: (context, i) {
                            final p = resultados[i];
                            return ListTile(
                              leading: p['imagen_url'] != null
                                  ? Image.network(p['imagen_url'], width: 60, height: 60, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => const Icon(Icons.error))
                                  : const Icon(Icons.image_not_supported),
                              title: Text(p['nombre']),
                              subtitle: Text("\$${p['precio']}"),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PantallaDetalleProducto(producto: p),
                                  ),
                                );
                              },
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
