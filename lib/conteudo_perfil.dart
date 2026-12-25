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

  String get capaEfetiva =>
      capa ??
      (clara
          ? 'assets/capas/palavra-clara.webp'
          : 'assets/capas/lamparina-escura.webp');
}
