import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String pollId = "devfest_poll_1"; // ID de nuestra encuesta

  // 1. Obtener el Stream de la encuesta (para el gráfico)
  Stream<DocumentSnapshot> get pollStream {
    return _db.collection('polls').doc(pollId).snapshots();
  }

  // 2. Función para votar
  Future<void> vote(String optionId) async {
    // Usamos el ID de la opción (ej: "java", "node")
    // como clave en nuestro mapa de opciones.

    // Auth anónima simple
    // (Opcional por ahora, pero bueno para la demo)
    // await FirebaseAuth.instance.signInAnónimamente();

    final docRef = _db.collection('polls').doc(pollId);

    // ¡La magia! FieldValue.increment(1) es atómico.
    // No importa si 1000 personas votan a la vez,
    // Firebase maneja la concurrencia.
    await docRef.update({'options.$optionId': FieldValue.increment(1)});
  }

  // 3. (Opcional) Función para resetear los votos
  Future<void> resetPoll() async {
    final docRef = _db.collection('polls').doc(pollId);
    await docRef.update({
      'options.java': 0,
      'options.node': 0,
      'options.python': 0,
      'options.other': 0,
    });
  }
}
