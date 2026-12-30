/// Leitura de texto corrido (Liturgia e página interna) só com
/// gravação na voz do perfil — Serena ou Forte.
///
/// Cainã, 2026-12-28: a voz padrão do aparelho é ruim e não pode
/// ler as leituras nem a página interna. Então aqui não existe
/// TTS: ou há gravação embutida na voz escolhida no perfil, ou a
/// leitura não começa e a tela declara o limite
/// ([SemGravacaoLeituraException]). Nunca voz do aparelho
/// silenciosa, nunca outra voz no meio.
///
/// Pipeline (Cainã aprovou gravar nas duas vozes, 2026-12-28):
/// `tool/dump_textos_voz_test.dart` extrai os textos falados
/// exatos e `tool/gerar_voz_leituras.py` gera nas vozes do
/// perfil (Serena feminina profunda e calorosa; Forte masculina
/// profunda e calorosa — as mesmas das orações, conferidas por
/// altura/duração contra as gravações existentes), salva Opus
/// em `assets/audio/leituras/` + base64 em
/// `assets/audio/leituras_b64/` e regenera o catálogo
/// [leiturasComVozGravada].
///
/// Estratégia da Liturgia (dinâmica): gravação por referência
/// reutilizável — a chave é rótulo+título+referência, sem data,
/// então a mesma leitura volta a tocar quando a referência
/// repetir no ciclo. O pacote embutido cobre as páginas
/// internas inteiras (PT e ES) e uma janela rolante de dias da
/// Liturgia; fora da janela, sem gravação, a tela declara o
/// limite. "Ouvir as leituras" toca a sequência intro do dia +
/// cada leitura, na ordem.
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';

import 'audio_leitura.dart';
import 'leituras_gravadas_catalogo.dart';

export 'leituras_gravadas_catalogo.dart';
import 'voz_leitura.dart';

/// Texto sem gravação na voz do perfil: a leitura não começa.
/// A tela mostra o limite com o nome da voz escolhida.
class SemGravacaoLeituraException implements Exception {
  const SemGravacaoLeituraException({
    required this.perfilNome,
    required this.idioma,
  });

  final String perfilNome;
  final IdiomaLeitura idioma;

  @override
  String toString() => 'Ainda sem gravação na voz $perfilNome para este texto.';
}

String _codigoIdioma(IdiomaLeitura idioma) =>
    idioma == IdiomaLeitura.espanol ? 'es' : 'pt';

/// Chave do catálogo para um pedido de leitura.
String chaveCatalogoLeitura({
  required PerfilVoz perfil,
  required IdiomaLeitura idioma,
  required String chave,
}) => '${perfil.id}:${_codigoIdioma(idioma)}:$chave';

/// Chave reutilizável de uma leitura da Liturgia: sem data,
/// para a gravação servir de novo quando a referência repetir.
String chaveGravacaoLiturgia({
  required String rotulo,
  required String titulo,
  required String referencia,
}) => titulo.isEmpty
    ? 'liturgia:$rotulo:$referencia'
    : 'liturgia:$rotulo:$titulo:$referencia';

/// Chave da intro falada do dia ("Ouvir as leituras" começa
/// pelo título da celebração).
String chaveGravacaoDiaLiturgia(DateTime data) =>
    'liturgia-dia:${data.year}-${data.month.toString().padLeft(2, '0')}'
    '-${data.day.toString().padLeft(2, '0')}';

/// Nome de arquivo seguro a partir da chave do pedido
/// (`liturgia:leitura:2026-12-29:0:Sl 95` vira
/// `liturgia-leitura-2026-12-29-0-sl-95`).
String chaveArquivoLeitura(String chave) {
  const acentos = {
    'á': 'a',
    'à': 'a',
    'â': 'a',
    'ã': 'a',
    'ä': 'a',
    'é': 'e',
    'è': 'e',
    'ê': 'e',
    'ë': 'e',
    'í': 'i',
    'ì': 'i',
    'î': 'i',
    'ï': 'i',
    'ó': 'o',
    'ò': 'o',
    'ô': 'o',
    'õ': 'o',
    'ö': 'o',
    'ú': 'u',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ç': 'c',
    'ñ': 'n',
  };
  final semAcento = chave
      .toLowerCase()
      .split('')
      .map((c) => acentos[c] ?? c)
      .join();
  return semAcento
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
}

/// Caminho do asset da gravação, ou `null` sem gravação
/// registrada para este perfil/idioma/chave.
String? caminhoLeituraGravada({
  required PerfilVoz perfil,
  required IdiomaLeitura idioma,
  required String? chave,
  Set<String> catalogo = leiturasComVozGravada,
}) {
  if (chave == null || chave.isEmpty) return null;
  if (!perfisComVozGravada.contains(perfil.id)) return null;
  final registro = chaveCatalogoLeitura(
    perfil: perfil,
    idioma: idioma,
    chave: chave,
  );
  if (!catalogo.contains(registro)) return null;
  return 'audio/leituras_b64/'
      '${perfil.id}-${_codigoIdioma(idioma)}-'
      '${chaveArquivoLeitura(chave)}.b64';
}

/// Tocador de uma gravação, injetável em teste. [tocar] só
/// completa no fim natural; [parar] completa o pendente.
abstract interface class TocadorGravacao {
  Future<void> tocar(Uint8List bytes);
  Future<void> pausar();
  Future<void> retomar();
  Future<void> parar();
}

/// Tocador real sobre o audioplayers, com pausa de verdade
/// (nada de estimar palavra onde a pausa caiu).
class TocadorGravacaoAudioPlayers implements TocadorGravacao {
  TocadorGravacaoAudioPlayers([AudioPlayer? player])
    : _player = player ?? AudioPlayer();

  final AudioPlayer _player;
  Completer<void>? _fim;
  StreamSubscription<void>? _assinaturaFim;

  void _completar() {
    final fim = _fim;
    _fim = null;
    fim?.complete();
  }

  @override
  Future<void> tocar(Uint8List bytes) async {
    _completar();
    final fim = Completer<void>();
    _fim = fim;
    _assinaturaFim ??= _player.onPlayerComplete.listen((_) => _completar());
    await _player.play(BytesSource(bytes));
    await fim.future;
  }

  @override
  Future<void> pausar() => _player.pause();

  @override
  Future<void> retomar() => _player.resume();

  @override
  Future<void> parar() async {
    _completar();
    try {
      await _player.stop();
    } catch (_) {
      // Parar nunca quebra quem chamou.
    }
  }
}

/// Voz de leitura corrida sobre gravação do perfil, no contrato
/// do [ControladorAudioLeitura].
///
/// A gravação é do texto inteiro; a fila de trechos chama
/// [falar] trecho a trecho, então só o primeiro trecho da
/// sessão toca (e espera o fim real da gravação) e os demais
/// voltam na hora. Quem chama prepara a chave do pedido com
/// [preparar] antes de `ler(...)`; sem chave ou sem gravação
/// registrada, [falar] lança [SemGravacaoLeituraException] e a
/// tela declara o limite — sem TTS, sem voz padrão.
class VozGravadaLeitura implements VozAudioLeitura {
  VozGravadaLeitura({
    required this._perfil,
    this._catalogo = leiturasComVozGravada,
    TocadorGravacao? tocador,
    Future<Uint8List> Function(String caminho)? carregar,
  }) : _tocador = tocador ?? TocadorGravacaoAudioPlayers(),
       _carregar = carregar ?? carregarVozB64;

  final PerfilVoz Function() _perfil;
  final Set<String> _catalogo;
  final TocadorGravacao _tocador;
  final Future<Uint8List> Function(String caminho) _carregar;

  List<String> _chaves = const [];
  int _sessao = 0;
  int _sessaoTocada = -1;
  bool _pausado = false;

  /// Prepara o próximo pedido: a chave identifica o texto para
  /// achar a gravação no catálogo.
  void preparar(String chave) => prepararSequencia([chave]);

  /// Prepara uma sequência ("Ouvir as leituras": intro + cada
  /// leitura), tocada na ordem, um arquivo por chave.
  void prepararSequencia(List<String> chaves) {
    _chaves = List.of(chaves);
    _sessao++;
    _pausado = false;
  }

  /// Há gravação para todo o pedido no perfil/idioma atuais?
  bool temGravacao(IdiomaLeitura idioma) =>
      _chaves.isNotEmpty &&
      _chaves.every(
        (chave) =>
            caminhoLeituraGravada(
              perfil: _perfil(),
              idioma: idioma,
              chave: chave,
              catalogo: _catalogo,
            ) !=
            null,
      );

  @override
  Future<void> falar(String texto, {required IdiomaLeitura idioma}) async {
    final sessao = _sessao;
    if (_sessaoTocada == sessao) return; // trechos seguintes
    final perfil = _perfil();
    // Confere a sequência inteira antes de tocar: nunca começa
    // e cala no meio por falta da gravação seguinte.
    final caminhos = <String>[];
    for (final chave in _chaves) {
      final caminho = caminhoLeituraGravada(
        perfil: perfil,
        idioma: idioma,
        chave: chave,
        catalogo: _catalogo,
      );
      if (caminho == null) {
        throw SemGravacaoLeituraException(
          perfilNome: perfil.nome,
          idioma: idioma,
        );
      }
      caminhos.add(caminho);
    }
    if (caminhos.isEmpty) {
      throw SemGravacaoLeituraException(
        perfilNome: perfil.nome,
        idioma: idioma,
      );
    }
    _sessaoTocada = sessao;
    _pausado = false;
    for (final caminho in caminhos) {
      final bytes = await _carregar(caminho);
      if (sessao != _sessao) return;
      await _tocador.tocar(bytes);
      if (sessao != _sessao) return;
    }
  }

  @override
  Future<void> pausar() async {
    if (_pausado) return;
    _pausado = true;
    await _tocador.pausar();
  }

  @override
  Future<void> retomar() async {
    if (!_pausado) return;
    _pausado = false;
    await _tocador.retomar();
  }

  @override
  Future<void> parar() async {
    _sessao++;
    _pausado = false;
    await _tocador.parar();
  }
}
