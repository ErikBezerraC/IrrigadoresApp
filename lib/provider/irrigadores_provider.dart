
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:irrigadorapp/domain/irrigador.dart';

class IrrigadoresProvider extends ChangeNotifier {
  //FIXME: conferir se o nome da tabela é realmente esse
  final DatabaseReference _banco = FirebaseDatabase.instance.ref('irrigadores');

  List<Irrigador> _irrigadores = [];
  int _nextId = 1;

  double _umidadeGlobal = 0.0;
  double get umidadeGlobal => _umidadeGlobal;

  set umidadeGlobal(double valor) {
    _umidadeGlobal = valor.clamp(0, 100);
    notifyListeners();
  }

  List<Irrigador> get irrigadores =>
      List.unmodifiable(_irrigadores);

  // RECUPERAR IRRIGADORES DO FIREBASE
  Future<void> carregarIrrigadores() async {
    final snapshot = await _banco.get();

    if (!snapshot.exists) {
      _irrigadores = [];
      _nextId = 1;
      notifyListeners();
      return;
    }

    final lista = <Irrigador>[];

    for (final child in snapshot.children) {
      final dados = child.value;

      if (dados is Map) {
        final json = Map<String, dynamic>.from(dados);

        lista.add(Irrigador.fromJson(json));
      }
    }

    _irrigadores = lista;

    if (_irrigadores.isNotEmpty) {
      _nextId = _irrigadores
          .map((i) => i.id)
          .reduce((a, b) => a > b ? a : b) +
          1;
    } else {
      _nextId = 1;
    }

    notifyListeners();
  }

  // ADICIONAR IRRIGADOR
  Future<Irrigador> adicionarIrrigador({
    required String nome,
    required String tipoFuncionamento,
    List<TimeOfDay> horarios = const [],
    double umidadeLimite = 30,
    required String icon,
  }) async {
    final novo = Irrigador(
      id: _nextId,
      nome: nome,
      tipoFuncionamento: tipoFuncionamento,
      horarios: horarios,
      umidadeLimite: umidadeLimite,
      umidadeAtual: _umidadeGlobal,
      icon: icon,
    );

    await _banco.child(novo.id.toString()).set(novo.toJson());

    _irrigadores.add(novo);
    _nextId++;

    notifyListeners();

    return novo;
  }

  // ATUALIZAR IRRIGADOR
  Future<void> atualizarIrrigador(Irrigador irrigador) async {
    await _banco
        .child(irrigador.id.toString())
        .update(irrigador.toJson());

    final idx = _irrigadores.indexWhere((i) => i.id == irrigador.id);

    if (idx >= 0) {
      _irrigadores[idx] = irrigador;
      notifyListeners();
    }
  }

  // REMOVER IRRIGADOR
  Future<void> removerIrrigador(int id) async {
    await _banco.child(id.toString()).remove();

    _irrigadores.removeWhere((i) => i.id == id);

    notifyListeners();
  }

  // BUSCAR IRRIGADOR PELO ID
  Irrigador? buscarPorId(int id) {
    try {
      return _irrigadores.firstWhere((i) => i.id == id);
    } catch (_) {
      return null;
    }
  }
}
