part of 'screens.dart';

/// Perfil social do santo (Cainã, 2026-12-22): entrar na página
/// do santo como quem entra no perfil dele numa rede social —
/// foto, @, bio, destaques em stories de situações reais e feed
/// de momentos. Divertido de ver, conteúdo sério: só fato
/// verificado e frase com fonte; sem dado, o destaque/post não
/// aparece. Textos sem card de fundo, direto sobre a caverna,
/// rolagem vertical (regra dele mantida).

/// Pintura do santo embutida em base64 (assets/santos_b64/),
/// como as fichas: o envio ao repositório é só de texto, então
/// a imagem viaja codificada e é decodificada aqui, com cache.
class _ImagemSanto extends StatelessWidget {
  const _ImagemSanto(
    this.caminho, {
    this.width,
    this.height,
    this.fit,
    this.alignment = Alignment.center,
  });

  final String caminho;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final Alignment alignment;

  static final _cache = <String, Future<Uint8List>>{};

  static Future<Uint8List> _bytes(String caminho) =>
      _cache.putIfAbsent(caminho, () async {
        final b64 = await rootBundle.loadString(caminho);
        return base64Decode(b64.replaceAll(RegExp(r'\s'), ''));
      });

  /// Pré-carrega E decodifica a imagem. Só ler os bytes não
  /// basta: na primeira exibição o Image.memory ainda precisa
  /// decodificar o webp, e foi isso que fez o Cainã ver os
  /// dois primeiros mistérios do terço sem pintura no aparelho
  /// (2026-12-23) — a pintura só aparecia depois, já decodificada.
  static Future<void> precarregar(BuildContext context, String caminho) async {
    try {
      final bytes = await _bytes(caminho);
      if (!context.mounted) return;
      await precacheImage(MemoryImage(bytes), context);
    } catch (_) {
      // Sem pintura o fundo fica na caverna; nunca quebra a tela.
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List>(
      future: _bytes(caminho),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return SizedBox(width: width, height: height);
        }
        return Image.memory(
          snapshot.data!,
          width: width,
          height: height,
          fit: fit,
          alignment: alignment,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => SizedBox(width: width, height: height),
        );
      },
    );
  }
}

class HistoriaSantoScreen extends StatefulWidget {
  const HistoriaSantoScreen({
    super.key,
    required this.decoracao,
    this.santoNome,
  });
  final DecoracaoTempo decoracao;

  /// Abre direto neste santo (print/teste); no app vale o do dia.
  final String? santoNome;
  @override
  State<HistoriaSantoScreen> createState() => _HistoriaSantoScreenState();
}

class _HistoriaSantoScreenState extends State<HistoriaSantoScreen> {
  String? _selecionado;
  bool _verHistoria = false;
  bool _salvandoSeguir = false;
  final _rolagem = ScrollController();
  final _curtidos = <String>{};
  final _guardados = <String>{};

  @override
  void initState() {
    super.initState();
    // Já nasce carregado na abertura do app; isto é só a
    // segunda tentativa se aquela leitura falhou — o botão
    // Seguir/Seguindo ouve a lista e acerta sozinho.
    unawaited(SantosSeguidos.instancia.carregar().catchError((_) {}));
  }

  @override
  void dispose() {
    _rolagem.dispose();
    super.dispose();
  }

  /// Seguir é direto; deixar de seguir pede confirmação no
  /// modal. O id guardado é o nome tradicional português do
  /// santo — o mesmo em PT e em ES, para a lista não se
  /// partir ao trocar de idioma. Persistência é do módulo
  /// [SantosSeguidos] (só no aparelho).
  Future<void> _alternarSeguir(String nome) async {
    if (_salvandoSeguir) return;
    final seguidos = SantosSeguidos.instancia;
    try {
      if (seguidos.segue(nome)) {
        final deixar = await showDialog<bool>(
          context: context,
          builder: (context) => ModalDabar(
            titulo: textos.deixarSeguir,
            icone: Icons.person_remove,
            corIcone: ShemaColors.tijolo,
            // Nome tradicional português também em espanhol.
            conteudo: Text(
              nome,
              textAlign: TextAlign.center,
              style: estiloTitulo(22),
            ),
            acoes: [
              BotaoPrincipal(
                texto: textos.deixarSeguir,
                icone: Icons.person_remove,
                altura: 54,
                cor: ShemaColors.tijolo,
                onPressed: () => Navigator.of(context).pop(true),
              ),
              const SizedBox(height: 6),
              Center(
                child: BotaoModalTexto(
                  texto: emEspanhol ? 'Volver' : 'Voltar',
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ),
            ],
          ),
        );
        if (deixar != true || !mounted) return;
        setState(() => _salvandoSeguir = true);
        await seguidos.deixarDeSeguir(nome);
      } else {
        setState(() => _salvandoSeguir = true);
        await seguidos.seguir(nome);
      }
      ShemaSom.instancia.tocar('confirmar');
      ShemaSom.instancia.vibrarLeve();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              emEspanhol
                  ? 'No se pudo guardar. Inténtalo de nuevo.'
                  : 'Não deu para guardar. Tente de novo.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _salvandoSeguir = false);
    }
  }

  static String _slug(String nome) {
    const tirar = {
      'sao',
      'santo',
      'santa',
      'santos',
      'santas',
      'beato',
      'beata',
      'nossa',
      'senhora',
      'de',
      'da',
      'do',
      'das',
      'dos',
      'e',
      'o',
      'a',
    };
    final limpo = nome
        .toLowerCase()
        .replaceAll(RegExp(r'[áàâã]'), 'a')
        .replaceAll(RegExp(r'[éê]'), 'e')
        .replaceAll(RegExp(r'[í]'), 'i')
        .replaceAll(RegExp(r'[óôõ]'), 'o')
        .replaceAll(RegExp(r'[ú]'), 'u')
        .replaceAll('ç', 'c')
        .replaceAll(RegExp(r'[^a-z ]'), ' ');
    final partes = limpo
        .split(' ')
        .where((p) => p.isNotEmpty && !tirar.contains(p))
        .take(2)
        .toList();
    return '@${partes.join('.')}';
  }

  static String _iniciais(String nome) {
    final partes = nome
        .replaceAll(RegExp(r'^(São|Santo|Santa|Santos|Beato|Beata)\s+'), '')
        .split(' ')
        .where((p) => p.length > 2 && p != 'Menino' && p != 'Jesus')
        .toList();
    if (partes.isEmpty) return '✦';
    if (partes.length == 1) return partes.first[0];
    return '${partes.first[0]}${partes[1][0]}';
  }

  IconData _iconeDestaque(String titulo) => switch (titulo) {
    'História' || 'Historia' => Icons.menu_book,
    'Oração' || 'Oración' => Icons.volunteer_activism,
    'Frase' => Icons.format_quote,
    'Padroeiro' || 'Patrono' => Icons.shield,
    'Conversão' => Icons.wb_sunny,
    'Pobres' => Icons.handshake,
    'Paz' => Icons.spa,
    'Criaturas' => Icons.eco,
    'Chagas' => Icons.healing,
    'Pregação' => Icons.campaign,
    'Missões' => Icons.public,
    'Sonho' => Icons.nightlight_round,
    'Eucaristia' => Icons.church,
    'Bom dia' => Icons.wb_sunny,
    'Aula' => Icons.school,
    'Rua' => Icons.handshake,
    'Noite' => Icons.nightlight_round,
    _ => Icons.auto_stories,
  };

  Widget _avatar(String nome, String imagem, double tamanho, Color acento) {
    return Container(
      width: tamanho,
      height: tamanho,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [acento, ShemaColors.dourado, ShemaColors.vinho],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Container(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          // Enquanto a foto carrega, creme — nunca círculo preto.
          color: ShemaColors.superficieAlta,
        ),
        padding: const EdgeInsets.all(2),
        child: ClipOval(
          child: imagem.isNotEmpty
              ? _ImagemSanto(
                  imagem,
                  width: tamanho,
                  height: tamanho,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                )
              : Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        acento.withValues(alpha: .35),
                        ShemaColors.superficieAlta,
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _iniciais(nome),
                    style: estiloTitulo(
                      tamanho * .34,
                      cor: ShemaColors.douradoClaro,
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _numero(String valor, String rotulo) {
    return Column(
      children: [
        Text(
          valor,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: ShemaColors.marfim,
          ),
        ),
        Text(
          rotulo,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF5A4314),
          ),
        ),
      ],
    );
  }

  Widget _texto(String texto, {double tamanho = 16.5}) {
    return Text(
      texto,
      textAlign: TextAlign.justify,
      style: TextStyle(
        fontSize: tamanho,
        height: 1.45,
        fontWeight: FontWeight.w600,
        color: ShemaColors.marfim,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.decoracao;
    final doDia = santosDoDia(d.liturgia.data);
    final inicial = widget.santoNome == null
        ? (santoInfoPorNome(d.liturgia.santo) ??
              santoInfoPorData(d.liturgia.data))
        : santoInfoPorNome(widget.santoNome!);
    final info = _selecionado == null
        ? inicial
        : santoInfoPorNome(_selecionado!) ?? inicial;
    final completo = info == null ? null : santoCompletoPorNome(info.nome);
    // Nome sempre na forma tradicional portuguesa, também com
    // a interface em espanhol — e é ele o id de Seguir.
    final nome = info?.nome ?? d.liturgia.santo;
    final historia = (completo?.historia.isNotEmpty ?? false)
        ? completo!.historia
        : (info?.historia.isNotEmpty ?? false)
        ? info!.historia
        : info?.fatos ?? const <String>[];
    final oracao = (completo?.oracao.isNotEmpty ?? false)
        ? completo!.oracao
        : info?.oracao ?? '';
    final atributos = (completo?.atributos.isNotEmpty ?? false)
        ? completo!.atributos
        : info?.atributos ?? '';
    final imagem = (completo?.imagem.isNotEmpty ?? false)
        ? completo!.imagem
        : info?.imagem ?? '';
    final arroba = (completo?.arroba.isNotEmpty ?? false)
        ? completo!.arroba
        : _slug(nome);
    final bio = (completo?.bio.isNotEmpty ?? false)
        ? completo!.bio
        : (info != null && info.frase.isNotEmpty)
        ? info.frase
        : (info?.fatos.firstOrNull ?? textos.hojeIgrejaCelebra(nome));
    final localAnos = (completo?.localAnos.isNotEmpty ?? false)
        ? completo!.localAnos
        : (info?.grau ?? '');

    // Destaques são o dia a dia do santo (Cainã, 2026-12-23):
    // cada parte do perfil é uma parte diferente, sem repetir.
    // História fica na aba, oração e frase no feed, padroeiro no
    // selo — nada disso vira destaque de novo. Só santo ainda sem
    // cenas próprias cai no resumo da base.
    final temCenas = completo?.destaques.isNotEmpty ?? false;
    final destaques = <SantoDestaque>[
      if (temCenas)
        ...completo!.destaques
      else ...[
        if (historia.isNotEmpty)
          SantoDestaque(textos.historia, [
            for (final p in historia) SantoTelaStory(nome, p),
          ]),
        if (oracao.isNotEmpty)
          SantoDestaque(textos.oracao, [SantoTelaStory(textos.oracao, oracao)]),
        if (info != null && info.frase.isNotEmpty)
          SantoDestaque(textos.frase, [SantoTelaStory(textos.paraGuardar, info.frase)]),
        if (info != null && info.padroeiro.isNotEmpty)
          SantoDestaque(textos.padroeiro, [
            SantoTelaStory(textos.padroeiro, info.padroeiro),
          ]),
      ],
    ];

    // Feed: oração fixada, momentos datados e a pintura com legenda.
    final posts = <(SantoPost, bool)>[
      if (oracao.isNotEmpty) (SantoPost(titulo: textos.oracao, texto: oracao), true),
      if (imagem.isNotEmpty)
        (
          SantoPost(
            titulo: nome,
            texto: atributos.isNotEmpty ? textos.reconheceSePor(atributos) : bio,
            imagem: imagem,
            legenda: nome,
          ),
          false,
        ),
      for (final p in completo?.posts ?? const <SantoPost>[]) (p, false),
      if ((completo?.posts.isEmpty ?? true) && info != null)
        for (final f in info.fatos.skip(1))
          (SantoPost(titulo: textos.momento, texto: f), false),
      // Frase da base só entra se o feed próprio não a trouxer:
      // nada repetido entre as partes do perfil.
      if ((completo?.posts.isEmpty ?? true) &&
          info != null &&
          info.frase.isNotEmpty)
        (SantoPost(titulo: textos.paraGuardar, texto: info.frase), false),
    ];

    final festa = (info != null && info.data.contains('-'))
        ? '${info.data.split('-')[1].padLeft(2, '0')}/${info.data.split('-')[0].padLeft(2, '0')}'
        : '—';

    return TemaLiturgicoScope(
      paleta: d.paleta,
      child: Scaffold(
        body: IlustracaoTelaInteira(
          caminho: d.imagem,
          simbolo: false,
          child: RolagemFlutuante(
            margem: 20,
            folgaTopoInicial: 90,
            folgaBaseInicial: 160,
            topo: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    _voltarVidro(context, d.paleta.acentoClaro),
                    Expanded(
                      child: Text(
                        arroba,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: ShemaColors.marfim,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
                if (doDia.length > 1) ...[
                  const SizedBox(height: 8),
                  // Wrap, não rolagem lateral: com dois nomes longos
                  // (Basílio e Gregório, 2/1) o chip cortava na borda.
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final s in doDia)
                        GestureDetector(
                          onTap: () => setState(() {
                            _selecionado = s.nome;
                            _verHistoria = false;
                            if (_rolagem.hasClients) _rolagem.jumpTo(0);
                          }),
                          child: Selo(
                            texto: s.nome,
                            cor: s.nome == nome
                                ? d.paleta.acento
                                : ShemaColors.azul,
                            icone: Icons.person,
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
            builder: (context, folgaTopo, folgaBase) => SingleChildScrollView(
              controller: _rolagem,
              // Atravessa a tela inteira por baixo do
              // cabeçalho, sem corte em cima nem embaixo.
              padding: EdgeInsets.fromLTRB(20, folgaTopo, 20, folgaBase),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      _avatar(nome, imagem, 96, d.paleta.acento),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _numero('${posts.length}', 'momentos'),
                            _numero('${destaques.length}', 'destaques'),
                            _numero(festa, 'festa'),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    nome,
                    style: estiloTitulo(27, cor: d.paleta.acentoClaro),
                  ),
                  if (localAnos.isNotEmpty)
                    Text(
                      localAnos,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF5A4314),
                      ),
                    ),
                  const SizedBox(height: 6),
                  _texto(bio),
                  if (info != null) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Selo(
                          texto: info.grau,
                          cor: d.paleta.acento,
                          icone: Icons.wb_sunny,
                        ),
                        if (info.tipo.isNotEmpty)
                          Selo(
                            texto: info.tipo,
                            cor: d.paleta.acento,
                            icone: Icons.local_fire_department,
                          ),
                        if (info.padroeiro.isNotEmpty)
                          Selo(
                            texto: textos.padroeiroDe(info.padroeiro),
                            cor: ShemaColors.oliva,
                            icone: Icons.shield,
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  // Seguir/Seguindo persistente (só no aparelho):
                  // ouve a lista e o idioma, então acerta sozinho
                  // ao carregar, seguir, deixar de seguir ou
                  // trocar PT/ES. O nome do santo acima fica na
                  // forma tradicional portuguesa também em ES.
                  ListenableBuilder(
                    listenable: Listenable.merge([
                      SantosSeguidos.instancia,
                      idiomaAtual,
                    ]),
                    builder: (context, _) {
                      final seguindo = SantosSeguidos.instancia.segue(nome);
                      return BotaoPrincipal(
                        texto: seguindo ? textos.seguindo : textos.seguir,
                        icone: seguindo ? Icons.check : Icons.person_add,
                        altura: 54,
                        cor: seguindo ? ShemaColors.azul : d.paleta.acento,
                        selecionado: seguindo,
                        onPressed: _salvandoSeguir
                            ? null
                            : () => _alternarSeguir(nome),
                      );
                    },
                  ),
                  if (destaques.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final destaque in destaques)
                            Padding(
                              padding: const EdgeInsets.only(right: 16),
                              child: GestureDetector(
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => _StoriesSantoScreen(
                                      decoracao: d,
                                      nome: nome,
                                      arroba: arroba,
                                      imagem: imagem,
                                      destaque: destaque,
                                    ),
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      width: 66,
                                      height: 66,
                                      padding: const EdgeInsets.all(2.5),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: ShemaColors.dourado,
                                          width: 2,
                                        ),
                                      ),
                                      // Capa do destaque é a cena do
                                      // próprio story, não ícone
                                      // genérico repetido.
                                      child: ClipOval(
                                        child:
                                            destaque.telas.isNotEmpty &&
                                                destaque
                                                    .telas
                                                    .first
                                                    .imagem
                                                    .isNotEmpty
                                            ? _ImagemSanto(
                                                destaque.telas.first.imagem,
                                                width: 61,
                                                height: 61,
                                                fit: BoxFit.cover,
                                              )
                                            : Container(
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: d.paleta.acento
                                                      .withValues(alpha: .28),
                                                ),
                                                child: Icon(
                                                  _iconeDestaque(
                                                    tituloDestaqueIdioma(
                                                      tituloDestaqueIdioma(destaque.titulo),
                                                    ),
                                                  ),
                                                  color:
                                                      ShemaColors.douradoClaro,
                                                  size: 28,
                                                ),
                                              ),
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    SizedBox(
                                      width: 72,
                                      child: Text(
                                        tituloDestaqueIdioma(destaque.titulo),
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: ShemaColors.marfim,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _aba(
                          textos.publicacoes,
                          Icons.grid_view,
                          !_verHistoria,
                          d,
                          () => setState(() => _verHistoria = false),
                        ),
                      ),
                      Expanded(
                        child: _aba(
                          textos.historia,
                          Icons.menu_book,
                          _verHistoria,
                          d,
                          () => setState(() => _verHistoria = true),
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: Color(0x33FFFFFF), height: 24),
                  if (_verHistoria) ...[
                    for (final p in historia)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _texto(p, tamanho: 17.5),
                      ),
                    if (info != null && info.incerteza.isNotEmpty)
                      _texto(info.incerteza, tamanho: 15),
                  ] else
                    for (final (post, fixado) in posts)
                      _post(post, fixado, nome, arroba, imagem, d),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _aba(
    String rotulo,
    IconData icone,
    bool ativa,
    DecoracaoTempo d,
    VoidCallback aoTocar,
  ) {
    return GestureDetector(
      onTap: aoTocar,
      child: Column(
        children: [
          Icon(
            icone,
            size: 26,
            color: ativa ? ShemaColors.douradoClaro : Color(0xFF5A4314),
          ),
          const SizedBox(height: 3),
          Text(
            rotulo,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: ativa ? ShemaColors.marfim : Color(0xFF5A4314),
            ),
          ),
          const SizedBox(height: 5),
          Container(
            height: 2.5,
            color: ativa ? ShemaColors.dourado : Colors.transparent,
          ),
        ],
      ),
    );
  }

  Widget _post(
    SantoPost post,
    bool fixado,
    String nome,
    String arroba,
    String imagemPerfil,
    DecoracaoTempo d,
  ) {
    final chave = '${post.titulo}|${post.texto}';
    final curtido = _curtidos.contains(chave);
    final guardado = _guardados.contains(chave);
    return Padding(
      padding: const EdgeInsets.only(bottom: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _avatar(nome, imagemPerfil, 40, d.paleta.acento),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      arroba,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: ShemaColors.marfim,
                      ),
                    ),
                    if (post.quando.isNotEmpty)
                      Text(
                        post.quando,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF5A4314),
                        ),
                      ),
                  ],
                ),
              ),
              if (fixado)
                const Icon(
                  Icons.push_pin,
                  size: 20,
                  color: ShemaColors.douradoClaro,
                ),
            ],
          ),
          if (post.imagem.isNotEmpty) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: _ImagemSanto(
                post.imagem,
                height: 340,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            tituloDestaqueIdioma(post.titulo),
            style: estiloTitulo(21, cor: d.paleta.acentoClaro),
          ),
          const SizedBox(height: 5),
          _texto(post.texto),
          const SizedBox(height: 8),
          Row(
            children: [
              GestureDetector(
                onTap: () => setState(
                  () =>
                      curtido ? _curtidos.remove(chave) : _curtidos.add(chave),
                ),
                child: Icon(
                  curtido ? Icons.favorite : Icons.favorite_border,
                  size: 27,
                  color: curtido ? ShemaColors.vinho : ShemaColors.marfim,
                ),
              ),
              const SizedBox(width: 18),
              GestureDetector(
                onTap: () => setState(
                  () => guardado
                      ? _guardados.remove(chave)
                      : _guardados.add(chave),
                ),
                child: Icon(
                  guardado ? Icons.bookmark : Icons.bookmark_border,
                  size: 27,
                  color: guardado
                      ? ShemaColors.douradoClaro
                      : ShemaColors.marfim,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Stories do destaque: story de verdade (Cainã, 2026-12-23) —
/// cena do dia a dia do santo em tela cheia, frase curta sobre
/// a imagem (nunca sobre o rosto), música tocando, barrinhas de
/// progresso avançando sozinhas, toque avança, esquerda volta.
class _StoriesSantoScreen extends StatefulWidget {
  const _StoriesSantoScreen({
    required this.decoracao,
    required this.nome,
    required this.arroba,
    required this.imagem,
    required this.destaque,
  });
  final DecoracaoTempo decoracao;
  final String nome;
  final String arroba;
  final String imagem;
  final SantoDestaque destaque;
  @override
  State<_StoriesSantoScreen> createState() => _StoriesSantoScreenState();
}

class _StoriesSantoScreenState extends State<_StoriesSantoScreen>
    with SingleTickerProviderStateMixin {
  int _tela = 0;
  late final AnimationController _progresso;

  @override
  void initState() {
    super.initState();
    _progresso =
        AnimationController(vsync: this, duration: const Duration(seconds: 7))
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) _avancar();
          });
    _progresso.forward();
    // Música do story: a trilha que o app já tem.
    ShemaSom.instancia.trilhaHome();
    final telas = widget.destaque.telas;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final tela in telas) {
        if (tela.imagem.isNotEmpty && mounted) {
          _ImagemSanto.precarregar(context, tela.imagem);
        }
      }
    });
  }

  @override
  void dispose() {
    _progresso.dispose();
    ShemaSom.instancia.pararTrilha();
    super.dispose();
  }

  void _avancar() {
    if (_tela < widget.destaque.telas.length - 1) {
      setState(() => _tela++);
      _progresso.forward(from: 0);
    } else {
      Navigator.of(context).pop();
    }
  }

  void _voltar() {
    if (_tela > 0) {
      setState(() => _tela--);
      _progresso.forward(from: 0);
    } else {
      _progresso.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.decoracao;
    final telas = widget.destaque.telas;
    final tela = telas[_tela];
    final comCena = tela.imagem.isNotEmpty;
    return TemaLiturgicoScope(
      paleta: d.paleta,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (comCena)
              _ImagemSanto(
                tela.imagem,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              )
            else
              IlustracaoTelaInteira(
                caminho: d.imagem,
                simbolo: false,
                child: const SizedBox.expand(),
              ),
            // Véu só nas pontas: topo para as barrinhas e rodapé
            // para a frase; o rosto fica livre no meio.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x99000000),
                    Colors.transparent,
                    Colors.transparent,
                    Color(0xCC000000),
                  ],
                  stops: [0, .22, .55, 1],
                ),
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (detalhes) {
                final largura = MediaQuery.sizeOf(context).width;
                if (detalhes.globalPosition.dx < largura * .3) {
                  _voltar();
                } else {
                  _avancar();
                }
              },
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 34),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnimatedBuilder(
                      animation: _progresso,
                      builder: (context, _) => Row(
                        children: [
                          for (var i = 0; i < telas.length; i++)
                            Expanded(
                              child: Container(
                                height: 3.5,
                                margin: EdgeInsets.only(
                                  right: i == telas.length - 1 ? 0 : 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0x55FFFFFF),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: i < _tela
                                      ? 1
                                      : i == _tela
                                      ? _progresso.value
                                      : 0,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: ShemaColors.douradoClaro,
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        ClipOval(
                          child: widget.imagem.isNotEmpty
                              ? _ImagemSanto(
                                  widget.imagem,
                                  width: 42,
                                  height: 42,
                                  fit: BoxFit.cover,
                                  alignment: Alignment.topCenter,
                                )
                              : Container(
                                  width: 42,
                                  height: 42,
                                  color: d.paleta.acento.withValues(alpha: .4),
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.person,
                                    color: ShemaColors.douradoClaro,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${widget.arroba} · ${tituloDestaqueIdioma(widget.destaque.titulo)}',
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: ShemaColors.marfim,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.music_note,
                          size: 22,
                          color: ShemaColors.douradoClaro,
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 28),
                          color: ShemaColors.marfim,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                    const Spacer(),
                    if (tela.quando.isNotEmpty)
                      Text(
                        tela.quando.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                          color: ShemaColors.douradoClaro,
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      tituloDestaqueIdioma(tela.titulo),
                      textAlign: TextAlign.center,
                      style: estiloTitulo(32, cor: ShemaColors.marfim),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tela.texto,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        height: 1.45,
                        fontWeight: FontWeight.w700,
                        color: ShemaColors.marfim,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
