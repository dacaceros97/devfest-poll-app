import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String pollId = "devfest_poll_1";

  Stream<DocumentSnapshot> get pollStream {
    return _db.collection('polls').doc(pollId).snapshots();
  }

  Future<void> vote(String optionId, String? alias) async {
    final pollDocRef = _db.collection('polls').doc(pollId);
    await pollDocRef.update({'options.$optionId': FieldValue.increment(1)});
    await pollDocRef.collection('votes').add({
      'alias': alias ?? 'anonimo',
      'option': optionId,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<void> resetPoll() async {
    final docRef = _db.collection('polls').doc(pollId);
    await docRef.update({
      'options.java': 0,
      'options.node': 0,
      'options.python': 0,
      'options.other': 0,
    });
  }

  Future<QuerySnapshot> getVotersForOption(String optionId) {
    return _db
        .collection('polls')
        .doc(pollId)
        .collection('votes')
        .where('option', isEqualTo: optionId)
        //.orderBy('timestamp', descending: true)
        .get();
  }
}
