import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PantallaRegistro extends StatefulWidget {
  const PantallaRegistro({super.key});

  @override
  State<PantallaRegistro> createState() => _PantallaRegistroState();
}

class _PantallaRegistroState extends State<PantallaRegistro> {
  final correoCtrl = TextEditingController();
  final claveCtrl = TextEditingController();
  final repetirCtrl = TextEditingController();
  final nombreCtrl = TextEditingController();

  bool cargando = false;
  String? error;

  Future<void> registrar() async {
    if (correoCtrl.text.isEmpty ||
        claveCtrl.text.isEmpty ||
        repetirCtrl.text.isEmpty ||
        nombreCtrl.text.isEmpty) {
      if (mounted) {
        setState(() => error = "Completa todos los campos");
      }
      return;
    }

    if (claveCtrl.text != repetirCtrl.text) {
      if (mounted) {
        setState(() => error = "Las contraseñas no coinciden");
      }
      return;
    }

    if (mounted) setState(() {
      cargando = true;
      error = null;
    });

    try {
      final response = await Supabase.instance.client.auth.signUp(
        email: correoCtrl.text.trim(),
        password: claveCtrl.text.trim(),
      );

      final user = response.user;
      final session = response.session;
      if (user == null) {
        throw Exception('No se pudo crear el usuario');
      }

      if (session != null) {
        await Supabase.instance.client.from('perfiles').insert({
          'id': user.id,
          'nombre': nombreCtrl.text.trim(),
          'correo': correoCtrl.text.trim(),
          'descripcion': '',
          'foto_perfil': '',
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Cuenta creada. Revisa tu correo y luego inicia sesión."),
          ),
        );

        Navigator.pop(context);
      }
    } catch (e) {
      print("ERROR REGISTRO: $e");
      if (mounted) setState(() => error = "Error al registrarse: ${e.toString()}");
    }

    if (mounted) setState(() => cargando = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Crear cuenta")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nombreCtrl,
              decoration: const InputDecoration(labelText: "Nombre de usuario"),
            ),
            TextField(
              controller: correoCtrl,
              decoration: const InputDecoration(labelText: "Correo"),
            ),
            TextField(
              controller: claveCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Contraseña"),
            ),
            TextField(
              controller: repetirCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Repetir contraseña"),
            ),

            const SizedBox(height: 16),

            if (error != null)
              Text(error!, style: const TextStyle(color: Colors.red)),

            const SizedBox(height: 16),

            cargando
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: registrar,
                    child: const Text("Registrarse"),
                  ),
          ],
        ),
      ),
    );
  }
}
