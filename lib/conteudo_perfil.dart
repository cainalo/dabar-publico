/// Acervo do perfil @dabar.catolico dentro do app público.
///
/// TODAS as publicações do perfil entram aqui, em versão mais
/// completa que o carrossel: texto inteiro aprofundado, fontes e
/// citações conferidas, capa no estilo novo alternando clara e
/// escura, leitura corrida sem card.
///
/// Como o acervo cresce: a cada pacote aprovado e publicado em
/// ~/workspace/dabar-instagram/fila/AAAA-MM-DD/, a publicação
/// nova entra nesta lista (no topo da sua seção) com a versão
/// completa feita a partir dos cards e da legenda aprovados,
/// sem inventar fato nem citação. Liturgia diária e santo do
/// dia têm páginas próprias no app e não viram artigo.
library;

class ArtigoPerfil {
  const ArtigoPerfil({
    required this.id,
    required this.secao,
    required this.kicker,
    required this.titulo,
    required this.citacao,
    required this.referencia,
    required this.clara,
    required this.paragrafos,
    this.capa,
    this.data = '',
  });

  final String id;
  final String secao;
  final String kicker;
  final String titulo;
  final String citacao;
  final String referencia;

  /// Capa clara (marfim, texto escuro) ou escura (texto claro).
  /// Alterna na ordem do acervo, como no feed.
  final bool clara;
  final List<String> paragrafos;

  /// Imagem de capa gerada; sem ela, usa a capa padrão da seção.
  final String? capa;
  final String data;

  /// Tags de tema para filtro/pesquisa no feed.
  List<String> get tags => _tagsPorId[id] ?? [secao];

  /// Pequena introdução do card (Cainã, 2026-12-26): o card é
  /// o post — arte impasto inteira, título e esta introdução
  /// por cima; o conteúdo aprofundado só ao tocar.
  String get introducao => _introducaoPorId[id] ?? citacao;

  String get capaEfetiva =>
      capa ??
      (clara
          ? 'assets/capas/palavra-clara.webp'
          : 'assets/capas/lamparina-escura.webp');
}

const _tagsPorId = <String, List<String>>{
  'presepio-nasceu-numa-gruta': ['Natal', 'Presépio', 'História'],
  'a-luz-brilha-nas-trevas': ['Natal', 'Combate espiritual', 'Luz'],
  'de-greccio-para-o-mundo': ['Natal', 'Presépio', 'São Francisco'],
  'tres-perguntas-exame-de-consciencia': [
    'Exame',
    'Combate espiritual',
    'Noite',
  ],
  'que-esta-paz-do-natal-cresca': ['Natal', 'Papa', 'Paz'],
  'o-tripe-do-caminho': ['Caminho Neocatecumenal', 'Doutrina'],
  'as-armas-sao-simples': ['Combate espiritual', 'Oração'],
  'kalenda-e-urbi-et-orbi-natal-2026': ['Natal', 'Papa', 'Liturgia'],
  '2026-12-21-maria-guardava-no-coracao': ['Maria', 'Oração', 'Natal'],
  '2026-12-21-exame-de-consciencia-da-noite': [
    'Exame',
    'Noite',
    'Combate espiritual',
  ],
  '2026-12-21-primeiros-cristaos': ['História', 'Comunidade'],
  '2026-12-21-por-que-natal-25-de-dezembro': ['Natal', 'Doutrina', 'História'],
  '2026-12-21-60-anos-do-caminho': ['Caminho Neocatecumenal', 'História'],
  '2026-12-21-palomeras-altas-onde-tudo-comecou': [
    'Caminho Neocatecumenal',
    'História',
  ],
  '2026-12-21-comeca-o-dia-escutando': ['Palavra', 'Oração', 'Manhã'],
  '2026-12-21-dabar-nao-e-so-palavra': ['Palavra', 'Doutrina'],
  '2026-12-21-no-principio-era-a-palavra': ['Palavra', 'Natal', 'João'],
};

const _introducaoPorId = <String, String>{
  'presepio-nasceu-numa-gruta':
      'São Francisco quis ver com os olhos do corpo o Menino deitado na palha. Assim nasceu o presépio.',
  'a-luz-brilha-nas-trevas':
      'O Natal não nega a noite: acende uma luz dentro dela. E as trevas não a venceram.',
  'de-greccio-para-o-mundo':
      'Em 1223, numa gruta de Greccio, o mistério de Belém ficou diante dos olhos de um povo inteiro.',
  'tres-perguntas-exame-de-consciencia':
      'Antes de dormir, três perguntas simples para voltar a Deus e não carregar o dia para a noite.',
  'que-esta-paz-do-natal-cresca':
      'A bênção de Natal pede uma paz que não fica na praça: cresce e se espalha pelo mundo.',
  'o-tripe-do-caminho':
      'Palavra, Liturgia e Comunidade: os três apoios sobre os quais a vida cristã se sustenta.',
  'as-armas-sao-simples':
      'Rosário, Palavra e oração: o combate espiritual se vence com armas simples, todos os dias.',
  'kalenda-e-urbi-et-orbi-natal-2026':
      'O anúncio solene do nascimento de Cristo e a bênção à cidade e ao mundo, explicados.',
  '2026-12-21-maria-guardava-no-coracao':
      'Maria não entendeu tudo de uma vez: guardou, meditou e deixou Deus revelar no tempo dele.',
  '2026-12-21-exame-de-consciencia-da-noite':
      'Sonda-me, ó Deus, e conhece o meu coração: o exame da noite como volta para casa.',
  '2026-12-21-primeiros-cristaos':
      'Antes dos templos de pedra, a Igreja era uma comunidade de casas, pão partilhado e um só coração.',
  '2026-12-21-por-que-natal-25-de-dezembro':
      'A data do Natal carrega uma teologia: a Luz do mundo nasce quando a noite é mais longa.',
  '2026-12-21-60-anos-do-caminho':
      'Seis décadas de comunidades pelo mundo: grandes coisas fez o Senhor por nós.',
  '2026-12-21-palomeras-altas-onde-tudo-comecou':
      'Num bairro pobre de Madri, entre barracos, começou uma história que hoje alcança o mundo.',
  '2026-12-21-comeca-o-dia-escutando':
      'A fé vem da escuta. Começar o dia pela Palavra muda o dia inteiro.',
  '2026-12-21-dabar-nao-e-so-palavra':
      'Dabar é palavra que faz o que diz: quando Deus fala, a realidade acontece.',
  '2026-12-21-no-principio-era-a-palavra':
      'Antes de tudo, a Palavra. O prólogo de João abre o Natal pela eternidade.',
};
