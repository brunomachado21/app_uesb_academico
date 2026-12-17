// lib/services/database_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/aluno.dart';

class DatabaseService {
  // Instância única do serviço (padrão Singleton).
  static final DatabaseService _instancia = DatabaseService._interno();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  DatabaseService._interno();

  factory DatabaseService() => _instancia;

  CollectionReference<Aluno> get _alunosRef =>
      _firestore.collection('alunos').withConverter<Aluno>(
        fromFirestore: (snapshot, _) => Aluno.fromMap(snapshot.data() ?? {}),
        toFirestore: (aluno, _) => aluno.toMap(),
      );

  Future<void> salvarAluno(Aluno aluno) async {
    final documento = _alunosRef.doc(aluno.id.toString());

    try {
      await _firestore.runTransaction((transacao) async {
        final existente = await transacao.get(documento);

        if (existente.exists) {
          throw StateError('Já existe um aluno com essa matrícula.');
        }

        // O converter chama aluno.toMap() automaticamente.
        transacao.set(documento, aluno);
      });
    } catch (e) {
      if (e is StateError) rethrow;
      throw Exception('Falha ao gravar no Firestore: $e');
    }
  }

  Future<List<Aluno>> listarAlunos() async {
    try {
      final consulta = await _alunosRef.get();

      // O converter já entrega cada doc.data() como um objeto Aluno.
      return consulta.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      throw Exception('Falha ao consultar o Firestore: $e');
    }
  }
}