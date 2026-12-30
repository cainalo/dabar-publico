/// Vozes de leitura do Dabar: um narrador só por perfil, gravado e
/// embutido no app. Serena (feminina profunda) e Forte (masculina
/// profunda) leem todas as orações e o terço inteiro, em português
/// e em latim — nunca mistura com a voz do aparelho no meio
/// (Cainã, 2026-12-28: a voz padrão do aparelho é ruim; sem
/// gravação na voz do perfil, não fala). Em espanhol ainda não há
/// gravação: a oração em espanhol NÃO cai no arquivo em português.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';

import 'oracoes.dart';
import 'sound.dart';

class PerfilVoz {
  const PerfilVoz({
    required this.id,
    required this.nome,
    required this.tom,
    required this.ritmo,
    required this.personagem,
    required this.descricao,
  });

  final String id;
  final String nome;

  /// Registro histórico do perfil (tom/ritmo da geração das
  /// gravações). Não é aplicado a TTS nenhum: não há TTS.
  final double tom;
  final double ritmo;

  /// Personagem que apresenta a voz na tela.
  final String personagem;

  /// Feminina profunda ou masculina profunda.
  final String descricao;
}

const perfisVoz = <PerfilVoz>[
  // As duas vozes boas, gravadas e profundas: Serena feminina e
  // Forte masculina. Tom/ritmo ficam só como registro do perfil;
  // a leitura sai sempre da gravação do narrador escolhido.
  PerfilVoz(
    id: 'serena',
    nome: 'Serena',
    tom: 0.90,
    ritmo: 0.88,
    personagem: 'peregrina',
    descricao: 'Feminina profunda',
  ),
  PerfilVoz(
    id: 'forte',
    nome: 'Forte',
    tom: 0.80,
    ritmo: 0.86,
    personagem: 'profeta',
    descricao: 'Masculina profunda',
  ),
];

PerfilVoz perfilVozPorId(String? id) =>
    perfisVoz.firstWhere((p) => p.id == id, orElse: () => perfisVoz.first);

/// Como terminou um pedido de leitura. Cancelada (parou, avançou
/// de passo, trocou de tela ou outra leitura começou) não é
/// falha e nunca vira aviso: antes tudo isso voltava `false` e a
/// tela mostrava "Voz não disponível neste aparelho" mesmo com a
/// voz gravada funcionando — e o aviso ainda atravessava para a
/// tela seguinte (relato com print em 2026-12-23).
enum ResultadoVoz { falando, cancelada, semGravacao, falhou }

/// Contrato da voz, trocável em teste e print.
abstract interface class VozLeitura {
  Future<ResultadoVoz> falar({
    required String texto,
    required IdiomaOracao idioma,
    required PerfilVoz perfil,
    String? oracaoId,
  });
  Future<void> parar();
}

/// Perfil de voz vigente (Serena/Forte), espelhado pela store ao
/// carregar/salvar. Telas sem store à mão (página interna aberta
/// pelo feed) leem daqui — a escolha continua sendo só a do
/// perfil, nunca uma voz do aparelho.
final vozPerfilAtual = ValueNotifier<String>('serena');

PerfilVoz get perfilVozAtual => perfilVozPorId(vozPerfilAtual.value);

/// Perfis com voz gravada embutida: Serena e Forte, em português
/// e em latim (mesma voz de cada perfil). Espanhol: sem gravação
/// por enquanto — limite declarado, nunca arquivo em português
/// lendo texto em espanhol.
const perfisComVozGravada = {'serena', 'forte'};

/// Tudo que o narrador lê: as 28 orações do catálogo, as partes
/// próprias do terço (oferecimento, Angelus, Ó meu Jesus com o
/// Abençoai, Infinitas graças, anúncio das intenções), os 20
/// mistérios e a leitura completa de cada mistério (modal).
final oracoesComVozGravada = <String>{
  'pai-nosso',
  'ave-maria',
  'gloria',
  'credo',
  'salve-rainha',
  'anjo-de-deus',
  'vinde-espirito-santo',
  'alma-de-cristo',
  'lembrai-vos',
  'ato-de-contricao',
  'sinal-da-cruz',
  'oh-meu-jesus',
  'imaculada',
  'providencia-santissima',
  'angelus',
  'regina-caeli',
  'oferecimento-do-dia',
  'hora-da-misericordia',
  'exame-da-noite',
  'sao-miguel-arcanjo',
  'a-vossa-protecao',
  'magnificat',
  'benedictus',
  'nunc-dimittis',
  'adoro-te-devote',
  'tantum-ergo',
  'veni-creator-spiritus',
  'te-deum',
  'oferecimento',
  'angelus-1',
  'angelus-2',
  'angelus-3',
  'oh-meu-jesus-terco',
  'infinitas-gracas',
  'intencoes',
  for (final conjunto in ConjuntoMisterios.values)
    for (var dezena = 1; dezena <= 5; dezena++) ...[
      'misterio-${conjunto.id}-$dezena',
      'leitura-misterio-${conjunto.id}-$dezena',
    ],
};

String? caminhoVozGravada({
  required PerfilVoz perfil,
  required IdiomaOracao idioma,
  String? oracaoId,
}) {
  if (oracaoId == null) return null;
  if (!perfisComVozGravada.contains(perfil.id)) return null;
  if (!oracoesComVozGravada.contains(oracaoId)) return null;
  if (idioma == IdiomaOracao.espanol) return null;
  // Base64 em texto, como os avatares: o envio ao GitHub não
  // aceita binário, e o app decodifica na hora de tocar.
  return idioma == IdiomaOracao.latim
      ? 'audio/oracoes_b64/${perfil.id}-latim-$oracaoId.b64'
      : 'audio/oracoes_b64/${perfil.id}-$oracaoId.b64';
}

/// Toca a gravação do perfil. O nome antigo (VozLeituraAparelho)
/// saiu: de aparelho aqui não há nada.
class VozLeituraGravada implements VozLeitura {
  /// Um único tocador para o app inteiro: cada tela criava a sua
  /// instância e o "Parar" parava um tocador diferente do que estava
  /// falando (bug relatado no aparelho em 2026-12-21).
  static final AudioPlayer _gravada = AudioPlayer();

  /// Geração da leitura: parar (ou começar outra) invalida qualquer
  /// "falar" ainda em andamento, para nada começar depois do Parar.
  static int _geracao = 0;
  static StreamSubscription<void>? _fim;
  static final _cache = <String, Uint8List>{};

  static Future<Uint8List> _bytes(String caminho) =>
      carregarVozB64(caminho, cache: _cache);

  static void _ouvirFim() {
    _fim ??= _gravada.onPlayerComplete.listen((_) {
      // Narração acabou: a música volta (se o som estiver ligado).
      unawaited(ShemaSom.instancia.retomarMusicaAposNarracao());
    });
  }

  @override
  Future<ResultadoVoz> falar({
    required String texto,
    required IdiomaOracao idioma,
    required PerfilVoz perfil,
    String? oracaoId,
  }) async {
    final geracao = ++_geracao;
    await _pararGravada();
    if (geracao != _geracao) return ResultadoVoz.cancelada;
    final gravada = caminhoVozGravada(
      perfil: perfil,
      idioma: idioma,
      oracaoId: oracaoId,
    );
    // Sem gravação, sem voz do aparelho: um narrador só, sempre o
    // do perfil. Texto dinâmico (intenções dele) não troca de voz.
    if (gravada == null) {
      await ShemaSom.instancia.retomarMusicaAposNarracao();
      return ResultadoVoz.semGravacao;
    }
    // Música para sempre que o narrador está lendo a oração.
    await ShemaSom.instancia.pararMusicaParaNarracao();
    if (geracao != _geracao) return ResultadoVoz.cancelada;
    _ouvirFim();
    try {
      await _gravada.play(BytesSource(await _bytes(gravada)));
      if (geracao != _geracao) {
        await _gravada.stop();
        return ResultadoVoz.cancelada;
      }
      return ResultadoVoz.falando;
    } catch (e) {
      debugPrint('Dabar voz gravada: $e');
      await ShemaSom.instancia.retomarMusicaAposNarracao();
      return ResultadoVoz.falhou;
    }
  }

  Future<void> _pararGravada() async {
    try {
      await _gravada.stop();
    } catch (_) {
      // Parar nunca quebra a oração.
    }
  }

  @override
  Future<void> parar() async {
    _geracao++;
    await _pararGravada();
    await ShemaSom.instancia.retomarMusicaAposNarracao();
  }
}

/// Limpa marcas de leitura (versículo/resposta, quebras) para a voz
/// não soletrar símbolos.
String textoParaVoz(String texto) => texto
    .replaceAll('℣.', '')
    .replaceAll('℟.', '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// Carrega um áudio gravado em base64 de `assets/<caminho>`,
/// com cache curto em memória (Ave Maria repete dezenas de
/// vezes no terço). Compartilhado com a leitura de textos
/// corridos gravados (`voz_gravada_leitura.dart`).
final _cacheVozB64 = <String, Uint8List>{};

Future<Uint8List> carregarVozB64(
  String caminho, {
  Map<String, Uint8List>? cache,
}) async {
  final mapa = cache ?? _cacheVozB64;
  final pronto = mapa[caminho];
  if (pronto != null) return pronto;
  final texto = await rootBundle.loadString('assets/$caminho');
  final bytes = base64Decode(texto.trim());
  if (mapa.length < 24) mapa[caminho] = bytes;
  return bytes;
}
