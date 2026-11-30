import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/filme.dart';

class FirestoreService {
  final FirebaseFirestore _firestore;

  FirestoreService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<List<Filme>> listarFilmes(String uid) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(uid)
        .collection('filmes')
        .orderBy('titulo')
        .get(const GetOptions(source: Source.server));

    return snapshot.docs
        .map((doc) => Filme.fromMap(doc.data(), docId: doc.id))
        .toList();
  }

  Future<void> salvarFilme(String uid, Filme filme) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('filmes')
        .doc(filme.id)
        .set(filme.toMap());
  }

  Future<void> atualizarFilme(String uid, Filme filme) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('filmes')
        .doc(filme.id)
        .set(filme.toMap(), SetOptions(merge: true));
  }

  Future<void> excluirFilme(String uid, String filmeId) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('filmes')
        .doc(filmeId)
        .delete();
  }
}
