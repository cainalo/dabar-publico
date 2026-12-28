/// Santos seguidos no Verbum Logos Dabar, salvos só no aparelho.
///
/// Módulo isolado de propósito: não conhece telas nem o catálogo
/// de santos. O id é opaco — um id que já não existe no catálogo
/// atual (santo removido/renomeado numa atualização) é guardado na
/// mesma, nunca filtrado na leitura, para voltar a aparecer se o
/// catálogo o trouxer de volta.
///
/// Persistência em SharedPreferences, chave
/// [SantosSeguidos.chave]. JSON corrompido nunca é apagado em
/// silêncio: o texto original é copiado verbatim para
/// [SantosSeguidos.chaveCorrompido] antes de a lista começar
/// vazia, e a chave principal só é sobrescrita numa alteração
/// posterior.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lê o texto guardado numa chave de persistência (null = ausente).
typedef SantosSeguidosLer = Future<String?> Function(String chave);

/// Grava [valor] numa chave de persistência. Deve lançar em caso
/// de falha, para quem chamou saber que não ficou salvo.
typedef SantosSeguidosGravar = Future<void> Function(
  String chave,
  String valor,
);

/// Um santo seguido, com a data em que passou a ser seguido.
class SantoSeguido {
  const SantoSeguido({
    required this.id,
    required this.seguidoEm,
    this.extras = const {},
  });

  /// Lê um santo seguido do JSON gravado. Lança [FormatException]
  /// se o mapa não for válido (id vazio/ausente, data ilegível).
  factory SantoSeguido.fromJson(Map<String, dynamic> json) {
    final leitura = _tentarLer(json);
    if (leitura == null) {
      throw FormatException('Santo seguido inválido', json);
    }
    return leitura.$1;
  }

  /// Identificador opaco do santo (nome tradicional ou id do
  /// catálogo, conforme quem chama). Nunca validado aqui.
  final String id;

  /// Quando passou a ser seguido. Seguir de novo quem já se segue
  /// não muda esta data.
  final DateTime seguidoEm;

  /// Campos desconhecidos que vinham no JSON (ex.: de uma versão
  /// mais nova do app), guardados e regravados sem alteração.
  final Map<String, dynamic> extras;

  Map<String, dynamic> toJson() => {
    ...extras,
    'id': id,
    'seguidoEm': seguidoEm.toIso8601String(),
  };

  @override
  bool operator ==(Object other) =>
      other is SantoSeguido &&
      other.id == id &&
      other.seguidoEm == seguidoEm &&
      jsonEncode(other.extras) == jsonEncode(extras);

  @override
  int get hashCode => Object.hash(id, seguidoEm, jsonEncode(extras));

  @override
  String toString() => 'SantoSeguido($id)';
}

const _camposConhecidos = {'id', 'seguidoEm'};

/// Tenta ler um santo seguido; devolve o registro e se foi preciso
/// normalizar (id com espaços, data em falta). Null = não é um
/// registro reconhecível; quem chama preserva o valor original.
(SantoSeguido, bool)? _tentarLer(Map<String, dynamic> json) {
  final idBruto = json['id'];
  if (idBruto is! String) return null;
  final id = idBruto.trim();
  if (id.isEmpty) return null;

  final seguidoEmBruto = json['seguidoEm'];
  DateTime? seguidoEm;
  if (seguidoEmBruto != null) {
    if (seguidoEmBruto is! String) return null;
    seguidoEm = DateTime.tryParse(seguidoEmBruto);
    if (seguidoEm == null) return null;
  }

  final extras = <String, dynamic>{
    for (final entrada in json.entries)
      if (!_camposConhecidos.contains(entrada.key)) entrada.key: entrada.value,
  };

  return (
    SantoSeguido(
      id: id,
      // Sem data: época zero, vai para o fim da lista (mais
      // recentes primeiro) sem inventar uma data de hoje.
      seguidoEm:
          seguidoEm ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      extras: Map.unmodifiable(extras),
    ),
    id != idBruto || seguidoEm == null,
  );
}

/// Os santos seguidos, persistidos no aparelho.
///
/// A instância partilhada é [instancia], mas é injetável: testes e
/// telas podem criar/substituir instâncias com armazenamento e
/// relógio próprios ([ler], [gravar], [agora]). Sem injeção, usa
/// SharedPreferences e o relógio do aparelho.
///
/// Saves são serializados numa fila: alterações seguidas nunca
/// gravam fora de ordem nem se atropelam, e uma gravação que falha
/// lança para quem a pediu sem envenenar as seguintes.
class SantosSeguidos extends ChangeNotifier {
  SantosSeguidos({
    SantosSeguidosLer? ler,
    SantosSeguidosGravar? gravar,
    DateTime Function()? agora,
  }) : _ler = ler ?? _lerPrefs,
       _gravar = gravar ?? _gravarPrefs,
       _agora = agora ?? DateTime.now;

  /// Instância partilhada do app. Substituível (testes, injeção).
  static SantosSeguidos instancia = SantosSeguidos();

  /// Chave principal no SharedPreferences.
  static const chave = 'vld_santos_seguidos_v1';

  /// Onde o JSON corrompido é preservado verbatim antes de a lista
  /// recomeçar vazia.
  static const chaveCorrompido = '${chave}_corrompido';

  final SantosSeguidosLer _ler;
  final SantosSeguidosGravar _gravar;
  final DateTime Function() _agora;

  final Map<String, SantoSeguido> _seguidos = {};

  /// Entradas gravadas que este módulo não reconhece (formato de
  /// uma versão mais nova, etc.). Guardadas tal e qual e
  /// regravadas em cada save, nunca apagadas em silêncio. Só
  /// [limpar] as remove.
  List<Object?> _desconhecidos = [];

  bool _carregado = false;
  bool _descartado = false;
  Future<void>? _carregando;

  /// Fila de gravações serializadas; ver ColecaoPessoal.
  Future<void> _filaSaves = Future.value();

  /// Trava das secções críticas (aplicar alteração / reler).
  Future<void> _trava = Future.value();

  bool get carregado => _carregado;

  static Future<String?> _lerPrefs(String chave) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(chave);
  }

  static Future<void> _gravarPrefs(String chave, String valor) async {
    final prefs = await SharedPreferences.getInstance();
    final ok = await prefs.setString(chave, valor);
    if (!ok) {
      throw StateError('SharedPreferences recusou gravar $chave');
    }
  }

  // --- Leitura -----------------------------------------------------------

  /// Carrega do aparelho (uma vez; chamadas seguintes devolvem a
  /// mesma Future). Se falhar, pode tentar de novo.
  Future<void> carregar() => _carregando ??= _carregar();

  Future<void> _carregar() async {
    try {
      await _comTrava(_lerEAplicar);
    } catch (_) {
      _carregando = null;
      rethrow;
    }
  }

  /// Relê do aparelho, descartando o que está em memória. Espera
  /// pelos saves pendentes antes de ler.
  Future<void> recarregar() {
    final futuro = _comTrava(() async {
      await _filaSaves;
      _carregado = false;
      await _lerEAplicar();
    });
    _carregando = futuro.catchError((Object erro) {
      _carregando = null;
      throw erro;
    });
    return futuro;
  }

  Future<void> _lerEAplicar() async {
    final bruto = await _ler(chave);
    _seguidos.clear();
    _desconhecidos = [];
    var limparGravado = false;

    if (bruto != null && bruto.trim().isNotEmpty) {
      Object? decodificado;
      var corrompido = false;
      try {
        decodificado = jsonDecode(bruto);
      } catch (_) {
        corrompido = true;
      }
      if (!corrompido && decodificado is! List) corrompido = true;

      if (corrompido) {
        // Preserva o original verbatim antes de começar vazia. Se
        // nem isso der para gravar, a leitura falha: começar vazia
        // e gravar por cima destruiria os dados sem cópia.
        await _enfileirarEscrita(chaveCorrompido, bruto);
      } else {
        for (final item in decodificado as List) {
          // Formato simples antigo: lista de ids em texto.
          final SantoSeguido? registro;
          if (item is String && item.trim().isNotEmpty) {
            registro = SantoSeguido(
              id: item.trim(),
              seguidoEm: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
            );
            limparGravado = true;
          } else if (item is Map) {
            final leitura = _tentarLer(item.cast<String, dynamic>());
            if (leitura == null) {
              _desconhecidos.add(item);
              continue;
            }
            if (leitura.$2) limparGravado = true;
            registro = leitura.$1;
          } else {
            // Entrada desconhecida: guarda tal e qual.
            _desconhecidos.add(item);
            continue;
          }

          final existente = _seguidos[registro.id];
          if (existente == null) {
            _seguidos[registro.id] = registro;
          } else {
            // Duplicado gravado: fica um só, com a data mais antiga
            // (a primeira vez que passou a ser seguido).
            limparGravado = true;
            if (registro.seguidoEm.isBefore(existente.seguidoEm)) {
              _seguidos[registro.id] = SantoSeguido(
                id: registro.id,
                seguidoEm: registro.seguidoEm,
                extras: Map.unmodifiable({
                  ...existente.extras,
                  ...registro.extras,
                }),
              );
            } else if (registro.extras.isNotEmpty) {
              _seguidos[registro.id] = SantoSeguido(
                id: existente.id,
                seguidoEm: existente.seguidoEm,
                extras: Map.unmodifiable({
                  ...registro.extras,
                  ...existente.extras,
                }),
              );
            }
          }
        }
      }
    }

    _carregado = true;
    if (limparGravado) {
      // A leitura deduplicou/normalizou: regrava limpo pela fila.
      // JSON corrompido não entra aqui: a chave principal fica
      // intacta até uma alteração real.
      await _enfileirarSave();
    }
    _notificar();
  }

  // --- Consulta ----------------------------------------------------------

  /// Santos seguidos, do seguido mais recentemente para o mais
  /// antigo. Ids desconhecidos do catálogo entram na mesma.
  List<SantoSeguido> get seguidos {
    final lista = _seguidos.values.toList()
      ..sort((a, b) {
        final porData = b.seguidoEm.compareTo(a.seguidoEm);
        return porData != 0 ? porData : a.id.compareTo(b.id);
      });
    return List.unmodifiable(lista);
  }

  /// Só os ids, na mesma ordem de [seguidos].
  List<String> get ids =>
      List.unmodifiable([for (final santo in seguidos) santo.id]);

  int get quantidade => _seguidos.length;

  bool segue(String id) => _seguidos.containsKey(id.trim());

  SantoSeguido? de(String id) => _seguidos[id.trim()];

  // --- Alterações --------------------------------------------------------
  //
  // Cada alteração aplica em memória e notifica de imediato, e a
  // Future devolvida completa quando o save correspondente (na
  // fila serializada) termina — ou lança se a gravação falhar.
  // Alteração que não muda nada não notifica nem grava.

  /// Passa a seguir [id]. True se entrou agora; false se já era
  /// seguido (duplicado não duplica, não muda a data, não grava).
  Future<bool> seguir(String id) async {
    _exigirId(id);
    await carregar();
    var entrou = false;
    final save = await _comTrava<Future<void>?>(() {
      final limpo = id.trim();
      if (_seguidos.containsKey(limpo)) return null;
      _seguidos[limpo] = SantoSeguido(id: limpo, seguidoEm: _agora());
      entrou = true;
      _notificar();
      return _enfileirarSave();
    });
    await save;
    return entrou;
  }

  /// Deixa de seguir [id]. True se estava seguido e saiu.
  Future<bool> deixarDeSeguir(String id) async {
    _exigirId(id);
    await carregar();
    var saiu = false;
    final save = await _comTrava<Future<void>?>(() {
      saiu = _seguidos.remove(id.trim()) != null;
      if (!saiu) return null;
      _notificar();
      return _enfileirarSave();
    });
    await save;
    return saiu;
  }

  /// Alterna seguir/deixar de seguir. Devolve se ficou seguido.
  Future<bool> alternar(String id) async {
    _exigirId(id);
    await carregar();
    var ficouSeguido = false;
    final save = await _comTrava<Future<void>?>(() {
      final limpo = id.trim();
      if (_seguidos.remove(limpo) != null) {
        ficouSeguido = false;
      } else {
        _seguidos[limpo] = SantoSeguido(id: limpo, seguidoEm: _agora());
        ficouSeguido = true;
      }
      _notificar();
      return _enfileirarSave();
    });
    await save;
    return ficouSeguido;
  }

  /// Deixa de seguir todos, incluindo entradas desconhecidas
  /// preservadas. A cópia de JSON corrompido, se existir, fica.
  /// True se havia alguma coisa para apagar.
  Future<bool> limpar() async {
    await carregar();
    var havia = false;
    final save = await _comTrava<Future<void>?>(() {
      havia = _seguidos.isNotEmpty || _desconhecidos.isNotEmpty;
      if (!havia) return null;
      _seguidos.clear();
      _desconhecidos = [];
      _notificar();
      return _enfileirarSave();
    });
    await save;
    return havia;
  }

  void _exigirId(String id) {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'id do santo não pode ser vazio');
    }
  }

  // --- Fila de saves e trava ---------------------------------------------

  String _codificar() => jsonEncode([
    for (final santo in seguidos) santo.toJson(),
    ..._desconhecidos,
  ]);

  /// Enfileira um save com o retrato atual da lista. O retrato é
  /// tirado já, para cada gravação corresponder à sua alteração,
  /// mesmo que outra alteração aconteça enquanto espera na fila.
  Future<void> _enfileirarSave() => _enfileirarEscrita(chave, _codificar());

  Future<void> _enfileirarEscrita(String chaveEscrita, String valor) {
    final tarefa = _filaSaves.then((_) => _gravar(chaveEscrita, valor));
    // A fila continua mesmo se esta gravação falhar; o erro vai
    // para quem pediu, na [tarefa] devolvida.
    _filaSaves = tarefa.catchError((_) {});
    return tarefa;
  }

  Future<T> _comTrava<T>(FutureOr<T> Function() acao) {
    final resultado = _trava.then((_) => acao());
    _trava = resultado.then((_) {}, onError: (_, _) {});
    return resultado;
  }

  void _notificar() {
    if (!_descartado) notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }
}
