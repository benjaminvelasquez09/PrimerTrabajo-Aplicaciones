// task_screen.dart
import 'package:flutter/material.dart';

class TaskScreen extends StatelessWidget {
  final String userEmail; // Declara una variable para recibir el email

  const TaskScreen({super.key, required this.userEmail}); // Asegura que el email se pase al crear el widget

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Bienvenido"),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "¡Bienvenido, $userEmail!", // Usa el email recibido
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            const Text("Validacion completada"),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add),
      ),
    );
  }
}