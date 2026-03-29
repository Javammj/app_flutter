import 'package:flutter/material.dart';
import '../modelos/usuario.dart';
import 'home_pantalla.dart';

class PantallaLogin extends StatefulWidget {
  const PantallaLogin({super.key});

  @override
  State<PantallaLogin> createState() => _PantallaLoginState();
}

class _PantallaLoginState extends State<PantallaLogin> {
  final controladorCorreo = TextEditingController();
  final controladorClave = TextEditingController();
  String? error;

  void iniciarSesion() {
    const correoValido = "java@gmail.com";
    const claveValida = "12345";

    if (controladorCorreo.text == correoValido &&
        controladorClave.text == claveValida) {
      final usuario = Usuario(
        id: "1",
        correo: correoValido,
        nombre: "Java",
        descripcion: "Usuario nuevo",
        fotoPerfil: "",
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => PantallaHome(usuarioActual: usuario)),
      );
    } else {
      setState(() => error = "Correo o contraseña incorrectos");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Inicio de sesión")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: controladorCorreo,
              decoration: const InputDecoration(labelText: "Correo"),
            ),
            TextField(
              controller: controladorClave,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Contraseña"),
            ),
            if (error != null)
              Text(error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: iniciarSesion,
              child: const Text("Entrar"),
            ),
          ],
        ),
      ),
    );
  }
}
