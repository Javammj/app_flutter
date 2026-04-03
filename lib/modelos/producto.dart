class Producto {
  final String id;
  final String idDueno;
  final String nombre;
  final String descripcion;
  final double precio;
  final String imagenUrl;
  final bool disponible;
  final DateTime fechaCreacion;

  Producto({
    required this.id,
    required this.idDueno,
    required this.nombre,
    required this.descripcion,
    required this.precio,
    required this.imagenUrl,
    required this.disponible,
    required this.fechaCreacion,
  });

  factory Producto.fromMap(Map<String, dynamic> map) {
    return Producto(
      id: map['id'],
      idDueno: map['id_dueno'],
      nombre: map['nombre'],
      descripcion: map['descripcion'],
      precio: (map['precio'] as num).toDouble(),
      imagenUrl: map['imagen_url'] ?? "",
      disponible: map['disponible'] ?? true,
      fechaCreacion: DateTime.parse(map['fecha_creacion']),
    );
  }
}
