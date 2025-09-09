// login_fields.dart

import 'package:app_tareas/task_screen.dart';
import 'package:flutter/material.dart';

// Define un widget con estado (porque hay campos que cambian, como contraseña oculta o cargando)
class LoginFields extends StatefulWidget {
  const LoginFields({super.key}); // Constructor del widget con clave opcional

  @override
  State<LoginFields> createState() => _LoginFieldsState(); // Crea el estado del widget
}

class _LoginFieldsState extends State<LoginFields> {
  final _formKey =
      GlobalKey<FormState>(); // Llave para manejar el formulario y validaciones
  final _emailCtrl =
      TextEditingController(); // Controlador para el campo de email
  final _passCtrl =
      TextEditingController(); // Controlador para el campo de contraseña

  bool _obscure = true; // Para ocultar o mostrar la contraseña
  bool _loading =
      false; // Para indicar si está cargando (ej. al enviar el formulario)
  String? _error; // Para guardar y mostrar un posible mensaje de error

  @override
  void dispose() {
    // Libera los recursos de los controladores cuando el widget se destruye
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // Lógica para enviar el formulario
    FocusScope.of(context).unfocus(); // Oculta el teclado
    final ok = _formKey.currentState?.validate() ?? false; // Valida los campos
    if (!ok) return; //Si no es válido no continua

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await Future.delayed(const Duration(milliseconds: 2000)); // Simula una llamada de red (auth).

      if (!mounted) return;                                    // Seguridad: evita usar context si el widget se removió.
      final userEmail = _emailCtrl.text;
      Navigator.of(context).pushReplacement(                   // Reemplaza la pantalla actual por la de Tareas.
        MaterialPageRoute(builder: (_) => TaskScreen(userEmail: userEmail)), // Define la ruta a TasksScreen.
      );
    } catch (e) {                                              // Si algo falla (ej. credenciales/red) entra aquí.
      if (!mounted) return;                                    // Evita setState si el widget ya no existe.
      setState(() => _error = 'Credenciales inválidas o error de red'); // Guarda un mensaje de error global.
      ScaffoldMessenger.of(context).showSnackBar(              // Muestra un SnackBar con feedback al usuario.
        const SnackBar(content: Text('No pudimos iniciar sesión')),
      );
    } finally {                                                // Se ejecuta siempre (haya éxito o error).
      if (mounted) setState(() => _loading = false);           // Apaga el modo cargando y re-habilita la UI.
    }
  }

  @override
  Widget build(BuildContext context) {
    // Construye la parte visual del widget
    return AutofillGroup(
      // Agrupa campos que permiten autocompletar
      child: Form(
        key: _formKey, // Usa la llave definida antes para validar
        autovalidateMode: AutovalidateMode
            .onUserInteraction, // Valida automáticamente mientras el usuario escribe
        child: Column(
          // Organiza los widgets en una columna
          crossAxisAlignment:
              CrossAxisAlignment.stretch, // Estira el contenido horizontalmente
          mainAxisSize: MainAxisSize.min, // Ocupa el mínimo espacio necesario
          children: [
            Center(
              // Centra la imagen
              child: Image.network(
                "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRQnULcBfSqH9C3ooVVkPDA9rxRyqHoR3M1ng&s", // Logo de Inacap
                height: 100,
                fit: BoxFit.contain, // Ajusta la imagen sin recortarla
              ),
            ),
            const SizedBox(height: 16), // Espacio vertical

            const Text(
              "Bienvenido a mi Facebook falso", // Mensaje de bienvenida
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ), // Estilo del texto
              textAlign: TextAlign.center, // Centra el texto
            ),

            TextFormField(
              // Campo de texto para el email
              enabled:
                  !_loading, // Está deshabilitado si _loading es falso (esto parece un error lógico, debería ser !loading)
              controller: _emailCtrl, // Controlador del campo
              keyboardType: TextInputType
                  .emailAddress, // Tipo de teclado: correo electrónico
              textCapitalization:
                  TextCapitalization.none, // No capitaliza automáticamente
              autocorrect: false, // No corrige automáticamente
              enableSuggestions: true, // Permite sugerencias del teclado
              autofillHints: const [
                AutofillHints.email,
              ], // Sugerencia para autocompletar email
              decoration: const InputDecoration(
                labelText: "Ingresar correo", // Etiqueta del campo
                hintText: "Correo@ejemplo.com", // Texto de ayuda
                prefixIcon: Icon(Icons.email_outlined), // Ícono al inicio
                border: OutlineInputBorder(), // Borde alrededor del campo
              ),
              validator: (v) {
                final value = v?.trim() ?? '';
                if (value.isEmpty) return "Ingresa tu email";
                final emailOk = RegExp(r'^\S+@\S+\.\S+$').hasMatch(value);
                return emailOk ? null : "Email inválido";
              },
              textInputAction: TextInputAction.next,
              onFieldSubmitted: (_) => FocusScope.of(context).nextFocus(),
            ),
            const SizedBox(height: 12),

            TextFormField(
              enabled: !_loading,
              controller: _passCtrl,
              obscureText: _obscure,
              enableSuggestions: false,
              autocorrect: false,
              autofillHints: const [AutofillHints.password],
              decoration: InputDecoration(
                labelText: "Contraseña",
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure ? Icons.visibility : Icons.visibility_off,
                  ),
                  tooltip: _obscure ? "Mostrar" : "Ocultar",
                ),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return "Ingrese la contraseña";
                if (v.length < 6) return "Datos Incorrectos";
                return null; //valida
              },
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 8),

            if (_error != null)
              Text(
                _error!,
                style: const TextStyle(color: Color.fromARGB(255, 37, 23, 243)),
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 16),
            //--------------------Boton------------------------------------
            SizedBox(
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 37, 23, 243),
                  foregroundColor: const Color.fromARGB(255, 248, 247, 247)
                ),
                onPressed: _loading?null:_submit,
                child: _loading
                ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Color.fromARGB(255, 37, 23, 243)),
                  ),
                ) :const Text("Ingresar"),
              ),
            ),
             const SizedBox(height: 8),

             TextButton(
              onPressed: _loading?null:(){},
              child: const Text("¿Olvidaste tu contraseña?"),
             )
          ],
        ),
      ),
    );
  }
}