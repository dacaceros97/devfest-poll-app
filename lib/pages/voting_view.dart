import 'package:devfest_poll_app/service/firestore_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Importar Provider

class VotingView extends StatelessWidget {
  // Ya no necesitamos la instancia local
  // final FirestoreService _firestoreService = FirestoreService();

  const VotingView({super.key}); // Añadido const

  @override
  Widget build(BuildContext context) {
    // Obtenemos el servicio desde el Provider
    // 'listen: false' es porque solo queremos llamar a la función,
    // no necesitamos "escuchar" cambios aquí.
    final firestoreService = context.read<FirestoreService>();

    return Scaffold(
      appBar: AppBar(title: const Text("¡Vota ahora!")), // Añadido const
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "¿Cuál es tu backend favorito?",
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40), // Añadido const
            // Botones de votación
            VoteButton(
              label: "Java / Spring",
              optionId: "java",
              // Usamos la instancia del provider
              onPressed: () => firestoreService.vote("java"),
            ),
            VoteButton(
              label: "Node.js / Express",
              optionId: "node",
              onPressed: () => firestoreService.vote("node"),
            ),
            VoteButton(
              label: "Python / Django",
              optionId: "python",
              onPressed: () => firestoreService.vote("python"),
            ),
            VoteButton(
              label: "Otro",
              optionId: "other",
              onPressed: () => firestoreService.vote("other"),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget de botón reutilizable (sin cambios, solo 'const')
class VoteButton extends StatelessWidget {
  final String label;
  final String optionId;
  final VoidCallback onPressed;

  const VoteButton({
    Key? key,
    required this.label,
    required this.optionId,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 24.0),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 50), // Botón ancho
        ),
        onPressed: onPressed,
        child: Text(label),
      ),
    );
  }
}
