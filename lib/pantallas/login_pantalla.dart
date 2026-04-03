import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'navegacion_pantalla.dart';
import 'registro_pantalla.dart';

class PantallaLogin extends StatefulWidget {
  const PantallaLogin({super.key});

  @override
  State<PantallaLogin> createState() => _PantallaLoginState();
}

class _PantallaLoginState extends State<PantallaLogin> {
  final correoCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  bool cargando = false;
  String? error;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await Supabase.instance.client.auth.signOut();
    });
  }

  Future<void> iniciarSesion() async {
    final correo = correoCtrl.text.trim();
    final pass = passCtrl.text.trim();

    if (correo.isEmpty || pass.isEmpty) {
      if (mounted) {
        setState(() => error = "Completa todos los campos");
      }
      return;
    }

    if (mounted) setState(() {
      cargando = true;
      error = null;
    });

    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: correo,
        password: pass,
      );

      final user = response.user;

      if (user == null) {
        if (mounted) setState(() => error = "Credenciales incorrectas");
        if (mounted) setState(() => cargando = false);
        return;
      }

      await _ensurePerfilExists(user.id, user.email ?? correo);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const PantallaNavegacion()),
        );
      }

    } catch (e) {
      print("ERROR LOGIN: $e");
      if (mounted) setState(() => error = "Error al iniciar sesión");
    }

    if (mounted) setState(() => cargando = false);
  }

  Future<void> _ensurePerfilExists(String uid, String correo) async {
    try {
      final perfilExistente = await Supabase.instance.client
          .from('perfiles')
          .select()
          .eq('id', uid)
          .maybeSingle();

      if (perfilExistente == null) {
        await Supabase.instance.client.from('perfiles').insert({
          'id': uid,
          'nombre': correo.split('@').first,
          'correo': correo,
          'descripcion': '',
          'foto_perfil': '',
        });
      }
    } catch (e) {
      print("ERROR CREAR PERFIL: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Iniciar sesión")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: correoCtrl,
              decoration: const InputDecoration(labelText: "Correo"),
            ),
            TextField(
              controller: passCtrl,
              decoration: const InputDecoration(labelText: "Contraseña"),
              obscureText: true,
            ),

            const SizedBox(height: 20),

            if (error != null)
              Text(
                error!,
                style: const TextStyle(color: Colors.red),
              ),

            const SizedBox(height: 20),

            cargando
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: iniciarSesion,
                    child: const Text("Ingresar"),
                  ),

            const SizedBox(height: 20),

            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PantallaRegistro()),
                );
              },
              child: const Text("Crear cuenta"),
            ),
          ],
        ),
      ),
    );
  }
}
