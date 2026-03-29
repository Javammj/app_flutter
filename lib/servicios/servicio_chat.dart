import '../modelos/usuario.dart';
import '../modelos/producto.dart';

class Mensaje {
  String idRemitente;
  String texto;
  DateTime fecha;

  Mensaje({
    required this.idRemitente,
    required this.texto,
    required this.fecha,
  });
}

class Conversacion {
  String idConversacion;
  Usuario comprador;
  Usuario vendedor;
  Producto producto;
  List<Mensaje> mensajes;
  bool compradorTieneNuevos;
  bool vendedorTieneNuevos;

  Conversacion({
    required this.idConversacion,
    required this.comprador,
    required this.vendedor,
    required this.producto,
    required this.mensajes,
    this.compradorTieneNuevos = false,
    this.vendedorTieneNuevos = false,
  });

  Usuario otroUsuario(String idActual) {
    return comprador.id == idActual ? vendedor : comprador;
  }

  String ultimoMensaje() {
    if (mensajes.isEmpty) return "Sin mensajes";
    return mensajes.last.texto;
  }
}

class ServicioChat {
  static final List<Conversacion> _conversaciones = [];

  static List<Conversacion> obtenerConversacionesDe(String idUsuario) {
    return _conversaciones.where((c) =>
      c.comprador.id == idUsuario || c.vendedor.id == idUsuario
    ).toList();
  }

  static Conversacion crearConversacion({
    required Usuario comprador,
    required Usuario vendedor,
    required Producto producto,
  }) {
    final conv = Conversacion(
      idConversacion: DateTime.now().millisecondsSinceEpoch.toString(),
      comprador: comprador,
      vendedor: vendedor,
      producto: producto,
      mensajes: [],
    );

    _conversaciones.add(conv);
    return conv;
  }

  static void enviarMensaje(Conversacion conv, Mensaje mensaje) {
    conv.mensajes.add(mensaje);

    if (mensaje.idRemitente == conv.comprador.id) {
      conv.vendedorTieneNuevos = true;
    } else {
      conv.compradorTieneNuevos = true;
    }
  }

  static void marcarLeido(Conversacion conv, String idUsuario) {
    if (conv.comprador.id == idUsuario) {
      conv.compradorTieneNuevos = false;
    } else {
      conv.vendedorTieneNuevos = false;
    }
  }
}
