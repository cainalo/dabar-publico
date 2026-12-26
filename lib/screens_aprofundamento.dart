part of 'screens.dart';

// ---------------------------------------------------------------------------
// Aprofundamento 1.1.0: Lectio Divina, exame guiado, combate
// espiritual, rotina manhã/noite, catequese em stories, caminho
// do santo e lembretes. Jornadas em tela cheia, um passo por
// tela, texto corrido justificado sem card atrás, margem no
// topo para nada ficar sob as barrinhas. Sem texto explicativo
// de página: título e conteúdo, direto.
// ---------------------------------------------------------------------------

/// Jornada em stories: barrinhas de progresso, arrastar ou tocar
/// nas setas avança/volta, fechar no topo. Tela com oração ganha
/// Português/Latim e Ouvir nas duas vozes já configuradas.
class StoriesCaminhoScreen extends StatefulWidget {
  const StoriesCaminhoScreen({
    super.key,
    required this.store,
    required this.telas,
    this.voz,
    this.paginaInicial = 0,
  });

  final ShemaStore store;
  final List<TelaCaminho> telas;
  final VozLeitura? voz;

  /// Só para teste e print.
  final int paginaInicial;

  @override
  State<StoriesCaminhoScreen> createState() => _StoriesCaminhoScreenState();
}

class _StoriesCaminhoScreenState extends State<StoriesCaminhoScreen> {
  late int _pagina = widget.paginaInicial;
  late final _controlador = PageController(initialPage: _pagina);
  IdiomaOracao _idioma = IdiomaOracao.portugues;
  bool _falando = false;

  VozLeitura get _voz => widget.voz ?? VozLeituraAparelho();

  @override
  void initState() {
    super.initState();
    // Cenas do santo em base64: decodifica antes de a tela chegar,
    // para nenhuma jornada abrir em fundo preto.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final tela in widget.telas) {
        final imagem = tela.imagem;
        if (imagem != null && imagem.endsWith('.b64') && mounted) {
          unawaited(_ImagemSanto.precarregar(context, imagem));
        }
      }
    });
  }

  @override
  void dispose() {
    _controlador.dispose();
    if (_falando) unawaited(_voz.parar());
    super.dispose();
  }

  void _ir(int pagina) {
    if (pagina < 0 || pagina >= widget.telas.length) return;
    if (_falando) unawaited(_voz.parar());
    setState(() => _falando = false);
    _controlador.animateToPage(
      pagina,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _ouvir(Oracao oracao) async {
    if (_falando) {
      await _voz.parar();
      if (mounted) setState(() => _falando = false);
      return;
    }
    final resultado = await _falarTexto(
      context,
      store: widget.store,
      voz: _voz,
      texto: oracao.textoEm(_idioma),
      idioma: _idioma,
      oracaoId: oracao.id,
    );
    if (mounted && resultado != ResultadoVoz.cancelada) {
      setState(() => _falando = resultado == ResultadoVoz.falando);
    }
  }

  Widget _fundo(TelaCaminho tela) {
    final imagem = tela.imagem;
    if (imagem == null) {
      return const FundoShema(child: SizedBox.expand());
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        if (imagem.endsWith('.b64'))
          _ImagemSanto(
            imagem,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
          )
        else
          Image.asset(imagem, fit: BoxFit.cover),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: tela.clara
                  ? const [
                      Color(0x59FFF3DC),
                      Color(0xB3FFF3DC),
                      Color(0xE6FFF3DC),
                    ]
                  : const [
                      Color(0x66000000),
                      Color(0x40000000),
                      Color(0xCC000000),
                    ],
              stops: const [0, .45, 1],
            ),
          ),
        ),
      ],
    );
  }

  Widget _tela(TelaCaminho tela) {
    final corTexto = tela.clara ? const Color(0xFF2A1D12) : ShemaColors.marfim;
    final corAcento = tela.clara
        ? const Color(0xFF7A4A12)
        : ShemaColors.douradoClaro;
    final oracao = tela.oracao;
    final texto = oracao != null && tela.texto.isEmpty
        ? oracao.textoEm(_idioma)
        : tela.texto;
    return Stack(
      fit: StackFit.expand,
      children: [
        _fundo(tela),
        SafeArea(
          child: Padding(
            // Margem generosa no topo: barrinhas e fechar nunca
            // cobrem o texto da tela.
            padding: const EdgeInsets.fromLTRB(24, 64, 24, 84),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    tela.kicker,
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.6,
                      color: corAcento,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  oracao != null && tela.texto.isEmpty
                      ? oracao.tituloEm(_idioma)
                      : tela.titulo,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'ShemaSerif',
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w700,
                    fontSize: 30,
                    height: 1.18,
                    color: corTexto,
                    shadows: tela.clara
                        ? null
                        : const [
                            Shadow(color: Color(0xB3000000), blurRadius: 8),
                          ],
                  ),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, limites) => SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: limites.maxHeight,
                        ),
                        child: Center(
                          child: Text(
                            texto,
                            textAlign: TextAlign.justify,
                            style: TextStyle(
                              fontFamily: 'ShemaSerif',
                              fontSize: texto.length > 900 ? 17 : 20,
                              height: 1.55,
                              color: corTexto,
                              shadows: tela.clara
                                  ? null
                                  : const [
                                      Shadow(
                                        color: Color(0xB3000000),
                                        blurRadius: 8,
                                      ),
                                    ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (oracao != null) ...[
                  const SizedBox(height: 12),
                  Center(
                    child: _SegmentoIdioma(
                      idioma: _idioma,
                      aoMudar: (idioma) async {
                        await _voz.parar();
                        if (mounted) {
                          setState(() {
                            _idioma = idioma;
                            _falando = false;
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  BotaoPrincipal(
                    texto: _falando ? 'Parar' : 'Ouvir',
                    icone: _falando ? Icons.stop : Icons.volume_up,
                    cor: ShemaColors.vinho,
                    altura: 52,
                    onPressed: () => _ouvir(oracao),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.telas.length;
    return Scaffold(
      backgroundColor: ShemaColors.noite,
      body: Stack(
        children: [
          PageView.builder(
            controller: _controlador,
            itemCount: total,
            onPageChanged: (pagina) {
              if (_falando) unawaited(_voz.parar());
              setState(() {
                _pagina = pagina;
                _falando = false;
              });
              ShemaSom.instancia.tocar('trocar_pagina');
            },
            itemBuilder: (context, i) => _tela(widget.telas[i]),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        for (var i = 0; i < total; i++)
                          Expanded(
                            child: Container(
                              margin: EdgeInsets.only(
                                right: i == total - 1 ? 0 : 5,
                              ),
                              height: 4,
                              decoration: BoxDecoration(
                                color: i <= _pagina
                                    ? ShemaColors.dourado
                                    : widget.telas[_pagina].clara
                                    ? const Color(0xFF2A1D12)
                                          .withValues(alpha: .3)
                                    : ShemaColors.marfim.withValues(alpha: .35),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  _BotaoTopo(
                    icone: IconePrincipal.voltar,
                    rotulo: 'Fechar',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 18,
            right: 18,
            bottom: 18,
            child: SafeArea(
              top: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _seta(
                    Icons.chevron_left,
                    'Voltar',
                    _pagina > 0,
                    () => _ir(_pagina - 1),
                  ),
                  _seta(
                    Icons.chevron_right,
                    'Avançar',
                    _pagina < total - 1,
                    () => _ir(_pagina + 1),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _seta(
    IconData icone,
    String rotulo,
    bool ativa,
    VoidCallback aoTocar,
  ) {
    return Tooltip(
      message: rotulo,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: ativa ? aoTocar : null,
          borderRadius: BorderRadius.circular(999),
          child: Vidro(
            cor: ShemaColors.superficie,
            raio: BorderRadius.circular(999),
            alphaTopo: ativa ? .62 : .3,
            alphaBase: ativa ? .5 : .22,
            padding: const EdgeInsets.all(10),
            child: Icon(
              icone,
              size: 26,
              color: ativa
                  ? ShemaColors.douradoClaro
                  : ShemaColors.marfim.withValues(alpha: .35),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lectio Divina do dia: carrega o Evangelho da Bíblia do app e
/// abre a jornada ler → meditar → orar → contemplar.
class LectioScreen extends StatelessWidget {
  const LectioScreen({super.key, required this.store, this.data, this.voz});

  final ShemaStore store;

  /// Só para teste e print; no app, hoje.
  final DateTime? data;
  final VozLeitura? voz;

  @override
  Widget build(BuildContext context) {
    final liturgia = liturgiaDoDia(data ?? DateTime.now());
    final evangelho = evangelhoDoDia(liturgia);
    return FutureBuilder<Biblia>(
      future: Biblia.carregar(),
      builder: (context, foto) {
        if (!foto.hasData) {
          return const Scaffold(
            backgroundColor: ShemaColors.noite,
            body: FundoShema(
              child: Center(
                child: CircularProgressIndicator(color: ShemaColors.dourado),
              ),
            ),
          );
        }
        final versiculos = evangelho == null
            ? const <Versiculo>[]
            : foto.data!.resolver(evangelho.referencia);
        return StoriesCaminhoScreen(
          store: store,
          voz: voz,
          telas: lectioDoDia(liturgia, versiculos),
        );
      },
    );
  }
}

/// Exame de consciência guiado, pergunta por tela.
class ExameScreen extends StatelessWidget {
  const ExameScreen({super.key, required this.store, this.voz});

  final ShemaStore store;
  final VozLeitura? voz;

  @override
  Widget build(BuildContext context) =>
      StoriesCaminhoScreen(store: store, voz: voz, telas: exameGuiado());
}

/// Combate espiritual: as armas do artigo do acervo, orações
/// curtas já no catálogo e o exame guiado.
class CombateScreen extends StatelessWidget {
  const CombateScreen({super.key, required this.store, this.voz});

  final ShemaStore store;
  final VozLeitura? voz;

  @override
  Widget build(BuildContext context) {
    final luz = acervoPerfil.firstWhere(
      (a) => a.id == 'a-luz-brilha-nas-trevas',
      orElse: () => acervoPerfil.first,
    );
    return Scaffold(
      backgroundColor: ShemaColors.noite,
      body: Stack(
        children: [
          const Positioned.fill(child: FundoShema(child: SizedBox.expand())),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 36),
              children: [
                const Cabecalho(titulo: 'Combate espiritual'),
                _CapaEditorial(
                  imagem: luz.capaEfetiva,
                  kicker: luz.kicker.toUpperCase(),
                  titulo: luz.titulo,
                  citacao: '“${luz.citacao}”\n${luz.referencia}',
                  clara: luz.clara,
                  altura: 300,
                  aoTocar: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ArtigoScreen(artigo: luz),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                for (final (arma, texto) in armasCombate) ...[
                  Row(
                    children: [
                      const IconePrincipalDesenho(
                        icone: IconePrincipal.combate,
                        tamanho: 26,
                        cor: ShemaColors.douradoClaro,
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(arma, style: estiloTitulo(22))),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    texto,
                    textAlign: TextAlign.justify,
                    style: const TextStyle(
                      fontFamily: 'ShemaSerif',
                      fontSize: 17.5,
                      height: 1.55,
                      color: ShemaColors.marfim,
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
                BotaoPrincipal(
                  texto: 'Exame de consciência',
                  iconeDabar: IconePrincipal.exame,
                  cor: ShemaColors.vinho,
                  altura: 56,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ExameScreen(store: store, voz: voz),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                for (var i = 0; i < oracoesCombate.length; i += 2) ...[
                  Row(
                    children: [
                      Expanded(
                        child: _CardOracao(
                          oracao: oracoesCombate[i],
                          cor: _coresOracoes[i % _coresOracoes.length],
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => OracaoScreen(
                                store: store,
                                oracao: oracoesCombate[i],
                                voz: voz,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: i + 1 < oracoesCombate.length
                            ? _CardOracao(
                                oracao: oracoesCombate[i + 1],
                                cor:
                                    _coresOracoes[(i + 1) %
                                        _coresOracoes.length],
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => OracaoScreen(
                                      store: store,
                                      oracao: oracoesCombate[i + 1],
                                      voz: voz,
                                    ),
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Rotina de acordar e dormir: duas capas, cada uma abre a sua
/// sequência de orações com voz. Lembretes ficam nas
/// Configurações, opcionais.
class RotinaScreen extends StatelessWidget {
  const RotinaScreen({super.key, required this.store, this.voz, this.agora});

  final ShemaStore store;
  final VozLeitura? voz;

  /// Só para teste e print.
  final DateTime? agora;

  void _abrir(BuildContext context, bool manha) {
    final pascal = ehTempoPascal(agora ?? DateTime.now());
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StoriesCaminhoScreen(
          store: store,
          voz: voz,
          telas: rotinaTelas(
            manha ? rotinaManha(tempoPascal: pascal) : rotinaNoite,
            manha ? 'A O   A C O R D A R' : 'A N T E S   D E   D O R M I R',
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ShemaColors.noite,
      body: Stack(
        children: [
          const Positioned.fill(child: FundoShema(child: SizedBox.expand())),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 36),
              children: [
                const Cabecalho(titulo: 'Manhã e noite'),
                _CapaEditorial(
                  imagem: 'assets/capas/porta-clara.webp',
                  kicker: 'A O   A C O R D A R',
                  titulo: 'Começa o dia escutando',
                  citacao: 'Oferecimento do dia · Angelus',
                  clara: true,
                  altura: 320,
                  aoTocar: () => _abrir(context, true),
                ),
                const SizedBox(height: 16),
                _CapaEditorial(
                  imagem: 'assets/capas/lamparina-escura.webp',
                  kicker: 'A N T E S   D E   D O R M I R',
                  titulo: 'Antes de dormir, volta para Deus',
                  citacao: 'Exame da noite · Salve Rainha',
                  clara: false,
                  altura: 320,
                  aoTocar: () => _abrir(context, false),
                ),
                const SizedBox(height: 16),
                BotaoPrincipal(
                  texto: 'Lembretes',
                  iconeDabar: IconePrincipal.sino,
                  cor: ShemaColors.azul,
                  altura: 54,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const LembretesScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Catequese em stories: o artigo do dia em capa e o acervo
/// inteiro, um parágrafo por tela, sem cortar o texto.
class CatequeseScreen extends StatelessWidget {
  const CatequeseScreen({super.key, required this.store, this.agora});

  final ShemaStore store;

  /// Só para teste e print.
  final DateTime? agora;

  void _abrir(BuildContext context, ArtigoPerfil artigo) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StoriesCaminhoScreen(
          store: store,
          telas: catequeseDoArtigo(artigo),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final doDia = catequeseDoDia(acervoPerfil, agora ?? DateTime.now());
    return Scaffold(
      backgroundColor: ShemaColors.noite,
      body: Stack(
        children: [
          const Positioned.fill(child: FundoShema(child: SizedBox.expand())),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 36),
              children: [
                const Cabecalho(titulo: 'Catequese'),
                _CapaEditorial(
                  imagem: doDia.capaEfetiva,
                  kicker: 'D E   H O J E · ${doDia.kicker.toUpperCase()}',
                  titulo: doDia.titulo,
                  citacao: '“${doDia.citacao}”\n${doDia.referencia}',
                  clara: doDia.clara,
                  altura: 360,
                  aoTocar: () => _abrir(context, doDia),
                ),
                const SizedBox(height: 16),
                for (final artigo in acervoPerfil) ...[
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => _abrir(context, artigo),
                      borderRadius: BorderRadius.circular(20),
                      child: Vidro(
                        cor: ShemaColors.superficie,
                        raio: BorderRadius.circular(20),
                        alphaTopo: .5,
                        alphaBase: .36,
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.asset(
                                artigo.capaEfetiva,
                                width: 64,
                                height: 80,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    artigo.secao,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: ShemaColors.douradoClaro,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    artigo.titulo,
                                    style: const TextStyle(
                                      fontFamily: 'ShemaSerif',
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      height: 1.25,
                                      color: ShemaColors.marfim,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const IconePrincipalDesenho(
                              icone: IconePrincipal.catequese,
                              tamanho: 26,
                              cor: ShemaColors.douradoClaro,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Caminho do santo do dia em passos, pelas cenas já verificadas.
class CaminhoSantoScreen extends StatelessWidget {
  const CaminhoSantoScreen({
    super.key,
    required this.store,
    required this.decoracao,
    this.santoNome,
  });

  final ShemaStore store;
  final DecoracaoTempo decoracao;

  /// Abre direto neste santo (print/teste); no app vale o do dia.
  final String? santoNome;

  @override
  Widget build(BuildContext context) {
    final d = decoracao;
    final info = santoNome == null
        ? (santoInfoPorNome(d.liturgia.santo) ??
              santoInfoPorData(d.liturgia.data))
        : santoInfoPorNome(santoNome!);
    final nome = info?.nome ?? d.liturgia.santo;
    return StoriesCaminhoScreen(
      store: store,
      telas: caminhoDoSanto(
        nome: nome,
        info: info,
        completo: info == null ? null : santoCompletoPorNome(info.nome),
        propositoDoDia: d.liturgia.proposito,
      ),
    );
  }
}

/// Lembretes opcionais: ligar/desligar e hora de cada um.
/// Nasce tudo desligado; ligar pede a permissão do Android.
class LembretesScreen extends StatefulWidget {
  const LembretesScreen({super.key});

  @override
  State<LembretesScreen> createState() => _LembretesScreenState();
}

class _LembretesScreenState extends State<LembretesScreen> {
  PreferenciasLembretes? _prefs;

  @override
  void initState() {
    super.initState();
    PreferenciasLembretes.carregar().then((prefs) {
      if (mounted) setState(() => _prefs = prefs);
    });
  }

  Future<void> _mudar(PreferenciasLembretes prefs) async {
    setState(() => _prefs = prefs);
    await prefs.salvar();
    await LembretesDabar.instancia.reagendar(prefs);
  }

  Future<void> _alternar(TipoLembrete tipo, bool ligado) async {
    final prefs = _prefs;
    if (prefs == null) return;
    if (ligado) {
      final permitido = await LembretesDabar.instancia.pedirPermissao();
      if (!permitido && mounted) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            const SnackBar(
              content: Text('Permite as notificações para o lembrete tocar.'),
            ),
          );
        return;
      }
    }
    await _mudar(prefs.copiar(tipo: tipo, ligado: ligado));
  }

  Future<void> _escolherHora(TipoLembrete tipo) async {
    final prefs = _prefs;
    if (prefs == null) return;
    final minutos = prefs.hora(tipo);
    final escolhida = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutos ~/ 60, minute: minutos % 60),
    );
    if (escolhida == null) return;
    await _mudar(
      prefs.copiar(tipo: tipo, hora: escolhida.hour * 60 + escolhida.minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prefs = _prefs;
    return Scaffold(
      backgroundColor: ShemaColors.noite,
      body: Stack(
        children: [
          const Positioned.fill(child: FundoShema(child: SizedBox.expand())),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 36),
              children: [
                const Cabecalho(titulo: 'Lembretes'),
                if (prefs == null)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: ShemaColors.dourado,
                      ),
                    ),
                  )
                else
                  for (final tipo in TipoLembrete.values) ...[
                    Vidro(
                      cor: ShemaColors.superficie,
                      raio: BorderRadius.circular(20),
                      alphaTopo: .5,
                      alphaBase: .36,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          const IconePrincipalDesenho(
                            icone: IconePrincipal.sino,
                            tamanho: 26,
                            cor: ShemaColors.douradoClaro,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              tipo.nome,
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w700,
                                color: ShemaColors.marfim,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _escolherHora(tipo),
                            child: Text(
                              formatarHoraLembrete(prefs.hora(tipo)),
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                color: ShemaColors.douradoClaro,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Switch(
                            value: prefs.ligado(tipo),
                            activeThumbColor: ShemaColors.dourado,
                            onChanged: (ligado) => _alternar(tipo, ligado),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
