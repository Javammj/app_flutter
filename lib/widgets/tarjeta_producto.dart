import 'dart:io';
import 'package:flutter/material.dart';
import '../modelos/producto.dart';

class TarjetaProducto extends StatelessWidget {
  final Producto producto;
  final VoidCallback alTocar;

  const TarjetaProducto({
    super.key,
    required this.producto,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: alTocar,
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: Row(
          children: [
            producto.imagen.isEmpty
                ? const SizedBox(
                    width: 90,
                    height: 90,
                    child: Icon(Icons.image, size: 40),
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(producto.imagen),
                      width: 90,
                      height: 90,
                      fit: BoxFit.cover,
                    ),
                  ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      producto.nombre,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(producto.descripcion),
                    Text(
                      producto.disponible
                          ? "\$${producto.precio}"
                          : "AGOTADO",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: producto.disponible ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
