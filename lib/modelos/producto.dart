class Producto {
  String id;
  String idDueno;
  String nombre;
  String descripcion;
  double precio;
  String imagen;
  bool disponible;

  Producto({
    required this.id,
    required this.idDueno,
    required this.nombre,
    required this.descripcion,
    required this.precio,
    required this.imagen,
    this.disponible = true,
  });
}
