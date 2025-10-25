import 'package:devfest_poll_app/service/firestore_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class VotingView extends StatelessWidget {
  const VotingView({super.key});

  @override
  Widget build(BuildContext context) {
    final firestoreService = context.read<FirestoreService>();

    final alias = ModalRoute.of(context)!.settings.arguments as String?;

    return Scaffold(
      appBar: AppBar(title: Text("Votando como: ${alias ?? 'Invitado'}")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "¿Cuál es tu backend favorito?",
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            VoteButton(
              label: "Java / Spring",
              optionId: "java",
              onPressed: () => firestoreService.vote("java", alias),
            ),
            VoteButton(
              label: "Node.js / Express",
              optionId: "node",
              onPressed: () => firestoreService.vote("node", alias),
            ),
            VoteButton(
              label: "Python / Django",
              optionId: "python",
              onPressed: () => firestoreService.vote("python", alias),
            ),
            VoteButton(
              label: "Otro",
              optionId: "other",
              onPressed: () => firestoreService.vote("other", alias),
            ),
          ],
        ),
      ),
    );
  }
}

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
          minimumSize: const Size(double.infinity, 50),
        ),
        onPressed: onPressed,
        child: Text(label),
      ),
    );
  }
}
