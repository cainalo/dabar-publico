/// Aprofundamento do Dabar público (1.1.0): Lectio Divina do dia,
/// exame de consciência guiado, combate espiritual, rotina de
/// acordar e dormir, catequese em stories e caminho do santo.
///
/// Tudo reaproveita o que já existe no app: Liturgia do dia (com a
/// reflexão e o propósito já escritos), texto da Bíblia do app,
/// orações já no catálogo (com voz gravada nas duas vozes),
/// artigos do acervo do perfil e cenas do santo já verificadas.
/// Nada de oração, frase de santo ou doutrina inventada aqui:
/// as perguntas do exame e as armas vêm dos artigos do acervo
/// ('tres-perguntas-exame-de-consciencia',
/// '2026-12-21-exame-de-consciencia-da-noite' e
/// 'as-armas-sao-simples').
library;

import 'biblia.dart';
import 'conteudo_perfil.dart';
import 'liturgia.dart';
import 'oracoes.dart';
import 'santos_base.dart';
import 'santos_completos.dart';

/// Uma tela de story/slide das jornadas guiadas.
class TelaCaminho {
  const TelaCaminho({
    required this.kicker,
    required this.titulo,
    required this.texto,
    this.imagem,
    this.clara = false,
    this.oracao,
  });

  /// Linha espaçada do topo (passo, seção, quando).
  final String kicker;
  final String titulo;

  /// Texto corrido da tela, justificado, sem card atrás.
  final String texto;

  /// Capa/fundo da tela; sem ela, a caverna fixa do app.
  final String? imagem;

  /// Fundo claro (texto escuro), alternando como no feed.
  final bool clara;

  /// Oração já no catálogo, com botão Ouvir na tela.
  final Oracao? oracao;
}

/// Leitura do Evangelho do dia (a última, como na Liturgia).
LeituraLiturgica? evangelhoDoDia(LiturgiaDia liturgia) {
  for (final leitura in liturgia.leituras.reversed) {
    final rotulo = leitura.rotulo.toLowerCase();
    if (rotulo.contains('evangelho') || rotulo.contains('paixão')) {
      return leitura;
    }
  }
  return liturgia.leituras.isEmpty ? null : liturgia.leituras.last;
}

/// Lectio Divina guiada a partir da Liturgia do dia: ler o
/// Evangelho no texto da Bíblia do app, meditar com a reflexão
/// já escrita da Liturgia, orar com o refrão do salmo e o Pai
/// Nosso, contemplar em silêncio com o propósito do dia.
List<TelaCaminho> lectioDoDia(
  LiturgiaDia liturgia,
  List<Versiculo> versiculosEvangelho,
) {
  final evangelho = evangelhoDoDia(liturgia);
  final textoEvangelho = versiculosEvangelho
      .map((v) => '${v.numero} ${v.texto.trim()}')
      .join(' ');
  return [
    TelaCaminho(
      kicker: 'L E C T I O   D I V I N A',
      titulo: liturgia.titulo,
      texto: evangelho == null
          ? liturgia.tempo
          : 'Evangelho · ${evangelho.referencia}',
      imagem: 'assets/capas/lamparina-escura.webp',
    ),
    TelaCaminho(
      kicker: '1 · L E R',
      titulo: evangelho?.referencia ?? 'Evangelho do dia',
      texto: textoEvangelho.isEmpty
          ? 'Texto desta passagem ainda não entrou na Bíblia do app.'
          : textoEvangelho,
    ),
    TelaCaminho(
      kicker: '2 · M E D I T A R',
      titulo: 'Guardava tudo no coração',
      texto: liturgia.reflexao,
    ),
    TelaCaminho(
      kicker: '3 · O R A R',
      titulo: 'Refrão do salmo',
      texto: liturgia.refraoSalmo.isEmpty
          ? liturgia.salmo
          : '${liturgia.refraoSalmo}\n\n${liturgia.salmo}',
      oracao: oracaoPaiNosso,
    ),
    TelaCaminho(
      kicker: '4 · C O N T E M P L A R',
      titulo: 'Em silêncio',
      texto: liturgia.proposito,
      oracao: oracaoVindeEspiritoSanto,
    ),
  ];
}

/// Perguntas do exame guiado, tiradas dos artigos do acervo:
/// as quatro da noite ('Antes de dormir, volta para Deus') e as
/// três de 'Três perguntas para examinar a consciência', mais a
/// revisão de pensamentos, palavras, obras e omissões do Exame
/// da noite já no catálogo de orações.
const perguntasExame = <(String, String)>[
  ('Agradecer', 'Onde Ele esteve hoje? Pelo que agradeço?'),
  (
    'Rever',
    'Revejo, em silêncio, o dia que passou: os pensamentos, '
        'as palavras, as obras e as omissões.',
  ),
  (
    'Olhar para dentro',
    'Onde é que eu fechei a porta a Cristo — como a hospedaria '
        'de Belém, que não tinha lugar para ele?',
  ),
  (
    'Perdoar',
    'Quem é que eu preciso de perdoar, ou a quem preciso de '
        'pedir perdão, antes de me sentar à mesa?',
  ),
  ('Pedir perdão', 'Onde eu fugi? Onde peço perdão?'),
  (
    'Acender a luz',
    'Que luz concreta posso acender hoje: uma visita, uma '
        'esmola escondida, uma reconciliação, uma oração por '
        'quem sofre?',
  ),
];

List<TelaCaminho> exameGuiado() => [
  const TelaCaminho(
    kicker: 'E X A M E   D E   C O N S C I Ê N C I A',
    titulo: 'Sonda-me, ó Deus',
    texto: '“Sonda-me, ó Deus, e conhece o meu coração.”\nSalmo 138,23',
    imagem: 'assets/capas/lamparina-escura.webp',
    oracao: oracaoVindeEspiritoSanto,
  ),
  for (var i = 0; i < perguntasExame.length; i++)
    TelaCaminho(
      kicker: '${i + 1} · ${perguntasExame[i].$1.toUpperCase()}',
      titulo: perguntasExame[i].$1,
      texto: perguntasExame[i].$2,
    ),
  const TelaCaminho(
    kicker: 'V O L T A R   P A R A   D E U S',
    titulo: 'Ato de contrição',
    texto: '',
    oracao: oracaoAtoDeContricao,
  ),
];

/// As armas do artigo 'As armas são simples', do acervo.
const armasCombate = <(String, String)>[
  (
    'Confissão',
    'Deixar que a luz entre onde a treva se escondeu. O pecado '
        'escondido, aquilo que ninguém vê, mas que apaga a luz '
        'por dentro, pede confissão, não maquiagem.',
  ),
  (
    'Eucaristia',
    'O Verbo que se fez carne continua a dar-se como alimento; '
        'quem comunga não luta sozinho.',
  ),
  (
    'Caridade escondida',
    'Visitar, dar, perdoar sem plateia — como Santa Anastácia, '
        'a mártir recordada no dia de Natal, socorria os cristãos '
        'presos sem ser vista.',
  ),
  (
    'Oração da noite',
    'Um Pai Nosso diante do presépio, com nomes concretos de '
        'quem precisa de paz.',
  ),
];

/// Orações curtas já no catálogo para o combate espiritual.
const oracoesCombate = <Oracao>[
  oracaoSinalDaCruz,
  oracaoVindeEspiritoSanto,
  oracaoAlmaDeCristo,
  oracaoLembraiVos,
  oracaoImaculada,
  oracaoProvidencia,
  oracaoOhMeuJesus,
  oracaoAnjoDeDeus,
];

/// Rotina ao acordar: só orações já no catálogo, todas com voz
/// gravada nas duas vozes. No Tempo Pascal, Regina Caeli no
/// lugar do Angelus, como na rotina de notificações.
List<Oracao> rotinaManha({required bool tempoPascal}) => [
  oracaoSinalDaCruz,
  oracaoOferecimentoDia,
  oracaoPaiNosso,
  oracaoAveMaria,
  oracaoGloria,
  tempoPascal ? oracaoReginaCaeli : oracaoAngelus,
];

/// Rotina antes de dormir: exame da noite já no catálogo,
/// contrição, Salve Rainha e Anjo de Deus.
const rotinaNoite = <Oracao>[
  oracaoSinalDaCruz,
  oracaoExameNoite,
  oracaoAtoDeContricao,
  oracaoSalveRainha,
  oracaoAnjoDeDeus,
];

List<TelaCaminho> rotinaTelas(List<Oracao> oracoes, String kicker) => [
  for (final oracao in oracoes)
    TelaCaminho(
      kicker: kicker,
      titulo: oracao.titulo,
      texto: '',
      oracao: oracao,
    ),
];

/// Catequese em stories a partir de um artigo do acervo: capa,
/// um parágrafo por tela (o texto inteiro, sem cortar) e a
/// citação no fim. Só artigos do acervo publicado — os três
/// segurados de 23/12 nunca entram aqui.
List<TelaCaminho> catequeseDoArtigo(ArtigoPerfil artigo) => [
  TelaCaminho(
    kicker: artigo.kicker.toUpperCase(),
    titulo: artigo.titulo,
    texto: '“${artigo.citacao}”\n${artigo.referencia}',
    imagem: artigo.capaEfetiva,
    clara: artigo.clara,
  ),
  for (var i = 0; i < artigo.paragrafos.length; i++)
    TelaCaminho(
      kicker: artigo.secao.toUpperCase(),
      titulo: artigo.titulo,
      texto: artigo.paragrafos[i],
      imagem: artigo.capaEfetiva,
      clara: artigo.clara,
    ),
];

/// Artigo de catequese do dia: roda pelo acervo inteiro, um por
/// dia, sem repetir até acabar a volta.
ArtigoPerfil catequeseDoDia(List<ArtigoPerfil> acervo, DateTime dia) {
  final inicioAno = DateTime(dia.year);
  final diaDoAno = dia.difference(inicioAno).inDays;
  return acervo[diaDoAno % acervo.length];
}

/// Caminho do santo: jornada em passos pelas cenas do dia a dia
/// já verificadas nos destaques do perfil — sem repetir bio,
/// feed nem História. Fecha com o propósito da Liturgia do dia.
/// Santo ainda sem cenas próprias cai nos fatos da base.
List<TelaCaminho> caminhoDoSanto({
  required String nome,
  required SantoInfo? info,
  required SantoCompleto? completo,
  required String propositoDoDia,
}) {
  final telas = <TelaCaminho>[
    TelaCaminho(
      kicker: 'C A M I N H O   D O   S A N T O',
      titulo: nome,
      texto: completo?.localAnos.isNotEmpty ?? false
          ? completo!.localAnos
          : (info?.grau ?? ''),
      imagem: 'assets/capas/porta-clara.webp',
      clara: true,
    ),
  ];
  final destaques = completo?.destaques ?? const <SantoDestaque>[];
  if (destaques.isNotEmpty) {
    for (final destaque in destaques) {
      for (final tela in destaque.telas) {
        telas.add(
          TelaCaminho(
            kicker: destaque.titulo.toUpperCase(),
            titulo: tela.titulo,
            texto: tela.quando.isEmpty
                ? tela.texto
                : '${tela.texto}\n\n${tela.quando}',
            imagem: tela.imagem.isEmpty ? null : tela.imagem,
          ),
        );
      }
    }
  } else if (info != null) {
    for (final fato in info.fatos) {
      telas.add(
        TelaCaminho(kicker: nome.toUpperCase(), titulo: nome, texto: fato),
      );
    }
  }
  telas.add(
    TelaCaminho(
      kicker: 'H O J E',
      titulo: 'Propósito de hoje',
      texto: propositoDoDia,
      oracao: oracaoAveMaria,
    ),
  );
  return telas;
}
