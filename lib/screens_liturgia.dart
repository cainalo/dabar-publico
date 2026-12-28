part of 'screens.dart';

// ---------------------------------------------------------------------------
// Liturgia Diária — página inicial do app (decisão do Cainã, 2026-12-20,
// reforçada em 2026-12-21): clicar na Liturgia Diária abre direto a
// liturgia completa, sem página intermediária e sem botão de entrar.
// Leituras e Evangelho inteiros nesta página, texto justificado, vindo
// da Bíblia embutida do app (a referência do Lecionário resolvida no
// texto do Dabar, nunca copiado da internet). Tocar numa leitura leva
// ao capítulo na Bíblia, para continuar lendo e ver os comentários.
// Sem link externo, sem botão de intenção e sem botão de abrir a
// Bíblia: só a liturgia do dia e o botão do santo do dia.
//
// Áudio: "Ouvir as leituras" lê a celebração inteira e cada
// leitura tem o seu botão de ouvir, pela fila de
// `audio_leitura.dart` sobre o canal TTS nativo do aparelho
// (br.com.dabarcatolico.dabar/voz). A pílula flutuante pausa,
// continua e para; mudar de dia, sair da página (outra página
// principal, tela por cima, app em segundo plano) para a
// leitura. O texto das leituras é português — é assim que ele
// existe no app — então a voz é sempre portuguesa: sem voz em
// português no aparelho, não fala com voz de outro idioma,
// avisa na pílula. Rótulos dos botões seguem o idioma do app.
// ---------------------------------------------------------------------------

/// Aparelho sem voz no idioma do texto: a leitura não começa
/// com voz de outro idioma lendo português torto.
class SemVozNoIdiomaException implements Exception {
  const SemVozNoIdiomaException(this.idioma);
  final IdiomaLeitura idioma;

  @override
  String toString() =>
      'Sem voz em '
      '${idioma == IdiomaLeitura.espanol ? 'espanhol' : 'português'} '
      'neste aparelho.';
}

/// Voz escolhida no aparelho: nome e idioma dela (ex.: pt-BR).
typedef VozEscolhidaLiturgia = ({String nome, String idioma});

/// Escolhe, entre as vozes do aparelho, uma do idioma do texto
/// — região preferida primeiro (pt-BR, es-ES), depois a de
/// maior qualidade. `null` = nenhuma voz nesse idioma; quem
/// chama não fala, em vez de falar com a voz errada.
VozEscolhidaLiturgia? escolherVozParaIdioma(
  List<({String nome, String idioma, int qualidade})> vozes,
  IdiomaLeitura idioma,
) {
  final prefixo = idioma == IdiomaLeitura.espanol ? 'es' : 'pt';
  final regiaoPreferida = idioma == IdiomaLeitura.espanol ? 'es-es' : 'pt-br';
  String normalizar(String tag) => tag.toLowerCase().replaceAll('_', '-');
  final candidatas = [
    for (final voz in vozes)
      if (normalizar(voz.idioma).split('-').first == prefixo) voz,
  ];
  if (candidatas.isEmpty) return null;
  candidatas.sort((a, b) {
    final regiaoA = normalizar(a.idioma) == regiaoPreferida ? 0 : 1;
    final regiaoB = normalizar(b.idioma) == regiaoPreferida ? 0 : 1;
    if (regiaoA != regiaoB) return regiaoA.compareTo(regiaoB);
    return b.qualidade.compareTo(a.qualidade);
  });
  final escolhida = candidatas.first;
  return (nome: escolhida.nome, idioma: normalizar(escolhida.idioma));
}

/// Quanto tempo um trecho leva para ser falado, estimado: o
/// canal nativo enfileira e responde na hora, sem avisar o fim
/// da fala, então o fim de cada trecho é esta estimativa
/// (~13 caracteres por segundo no ritmo 1, com respiro na
/// pontuação). Generosa de propósito: silêncio curto entre
/// trechos é melhor que cortar a última palavra.
Duration estimarDuracaoFala(String texto, {double ritmo = 0.92}) {
  final pausas =
      RegExp(r'[.!?…]').allMatches(texto).length * 0.35 +
      RegExp(r'[,;:]').allMatches(texto).length * 0.15;
  final segundos = 0.45 + texto.length / (13 * ritmo) + pausas;
  return Duration(milliseconds: (segundos * 1000).round());
}

/// Voz TTS do aparelho pelo canal nativo existente, adaptada
/// ao contrato do [ControladorAudioLeitura].
///
/// Antes de falar, confere as vozes instaladas (`vozes` do
/// canal) e só fala com voz do idioma do texto, passando o
/// nome dela: o lado nativo, sem voz no idioma, tentaria a voz
/// padrão do aparelho — é exatamente a voz errada que não pode
/// ler as leituras. Sem voz no idioma, lança
/// [SemVozNoIdiomaException] e o controlador põe a leitura em
/// erro, mostrado na pílula.
///
/// Limitação honesta do canal: só tem `falar` (enfileira e
/// responde na hora) e `parar` — não avisa o fim da fala nem
/// pausa de verdade. O fim de cada trecho é estimado
/// ([estimarDuracaoFala]); pausar para a voz e continuar relê
/// o trecho um pouco antes da palavra estimada da pausa, para
/// repetir um fio em vez de pular palavra da Escritura.
class VozTtsLiturgia implements VozAudioLeitura {
  VozTtsLiturgia({MethodChannel? canal, this.tom = 0.92, this.ritmo = 0.92})
    : _canal = canal ?? canalPadrao;

  static const canalPadrao = MethodChannel('br.com.dabarcatolico.dabar/voz');

  final MethodChannel _canal;
  final double tom;
  final double ritmo;

  final _vozesEscolhidas = <IdiomaLeitura, VozEscolhidaLiturgia>{};
  int _geracao = 0;
  Completer<void>? _fimTrecho;
  Timer? _temporizador;
  DateTime? _inicioFala;
  Duration _duracaoEstimada = Duration.zero;
  String _restante = '';
  IdiomaLeitura _idioma = IdiomaLeitura.portugues;
  bool _pausado = false;

  Future<VozEscolhidaLiturgia> _vozPara(IdiomaLeitura idioma) async {
    final pronta = _vozesEscolhidas[idioma];
    if (pronta != null) return pronta;
    final List<dynamic>? lista;
    try {
      lista = await _canal.invokeListMethod<dynamic>('vozes');
    } on MissingPluginException {
      throw SemVozNoIdiomaException(idioma);
    } on PlatformException {
      throw SemVozNoIdiomaException(idioma);
    }
    final vozes = <({String nome, String idioma, int qualidade})>[
      for (final item in lista ?? const <dynamic>[])
        if (item is Map)
          (
            nome: '${item['nome'] ?? ''}',
            idioma: '${item['idioma'] ?? ''}',
            qualidade: item['qualidade'] is num
                ? (item['qualidade'] as num).toInt()
                : 0,
          ),
    ];
    final escolhida = escolherVozParaIdioma(vozes, idioma);
    if (escolhida == null) throw SemVozNoIdiomaException(idioma);
    return _vozesEscolhidas[idioma] = escolhida;
  }

  Future<void> _falarNativo(String texto, IdiomaLeitura idioma) async {
    final voz = await _vozPara(idioma);
    final bool? ok;
    try {
      ok = await _canal.invokeMethod<bool>('falar', {
        'texto': texto,
        'idioma': voz.idioma,
        'voz': voz.nome,
        'tom': tom,
        'ritmo': ritmo,
      });
    } on MissingPluginException {
      throw SemVozNoIdiomaException(idioma);
    }
    if (ok != true) {
      throw StateError('Voz do aparelho indisponível.');
    }
  }

  void _agendarFim(int geracao) {
    _temporizador?.cancel();
    _inicioFala = DateTime.now();
    _duracaoEstimada = estimarDuracaoFala(_restante, ritmo: ritmo);
    _temporizador = Timer(_duracaoEstimada, () {
      if (geracao != _geracao) return;
      final fim = _fimTrecho;
      _fimTrecho = null;
      _restante = '';
      fim?.complete();
    });
  }

  @override
  Future<void> falar(String texto, {required IdiomaLeitura idioma}) async {
    final geracao = ++_geracao;
    _pausado = false;
    _idioma = idioma;
    _restante = texto;
    _temporizador?.cancel();
    _fimTrecho?.complete();
    final fim = Completer<void>();
    _fimTrecho = fim;
    try {
      await _falarNativo(texto, idioma);
    } catch (_) {
      if (geracao == _geracao) _fimTrecho = null;
      rethrow;
    }
    if (geracao != _geracao) return;
    _agendarFim(geracao);
    await fim.future;
  }

  @override
  Future<void> pausar() async {
    if (_pausado || _fimTrecho == null) return;
    _pausado = true;
    _temporizador?.cancel();
    // Onde a pausa caiu, pela fração estimada já falada, com
    // recuo: continuar repete um fio do trecho em vez de
    // pular palavra que ainda não foi ouvida.
    final inicio = _inicioFala;
    if (inicio != null && _duracaoEstimada.inMilliseconds > 0) {
      final fracao =
          (DateTime.now().difference(inicio).inMilliseconds /
                  _duracaoEstimada.inMilliseconds)
              .clamp(0.0, 1.0);
      var corte = (_restante.length * fracao * 0.85).floor();
      while (corte > 0 && _restante[corte - 1] != ' ') {
        corte--;
      }
      _restante = _restante.substring(corte).trimLeft();
    }
    try {
      await _canal.invokeMethod<bool>('parar');
    } catch (_) {
      // Pausar nunca quebra a leitura.
    }
  }

  @override
  Future<void> retomar() async {
    if (!_pausado) return;
    _pausado = false;
    if (_restante.isEmpty) {
      final fim = _fimTrecho;
      _fimTrecho = null;
      fim?.complete();
      return;
    }
    final geracao = _geracao;
    await _falarNativo(_restante, _idioma);
    if (geracao != _geracao || _pausado) return;
    _agendarFim(geracao);
  }

  @override
  Future<void> parar() async {
    _geracao++;
    _pausado = false;
    _temporizador?.cancel();
    _restante = '';
    final fim = _fimTrecho;
    _fimTrecho = null;
    fim?.complete();
    try {
      await _canal.invokeMethod<bool>('parar');
    } catch (_) {
      // Parar nunca quebra quem chamou.
    }
  }
}

class LiturgiaScreen extends StatefulWidget {
  const LiturgiaScreen({
    super.key,
    required this.store,
    this.sessao,
    this.data,
  });
  final ShemaStore store;
  final SalaSessao? sessao;

  /// Só para teste e print; no app começa em hoje.
  final DateTime? data;

  @override
  State<LiturgiaScreen> createState() => _LiturgiaScreenState();
}

class _LiturgiaScreenState extends State<LiturgiaScreen>
    with WidgetsBindingObserver {
  late DateTime _data = DateTime(
    (widget.data ?? DateTime.now()).year,
    (widget.data ?? DateTime.now()).month,
    (widget.data ?? DateTime.now()).day,
  );

  LiturgiaDia get _liturgia => liturgiaDoDia(_data);
  bool get _ehHoje {
    final hoje = DateTime.now();
    return _data.year == hoje.year &&
        _data.month == hoje.month &&
        _data.day == hoje.day;
  }

  /// Áudio das leituras: fila de trechos sobre a voz do
  /// aparelho. Um dono por pedido (todas / cada leitura), para
  /// o botão certo mostrar pausar/continuar.
  final _audio = ControladorAudioLeitura(voz: VozTtsLiturgia());
  StreamSubscription<SituacaoAudioLeitura>? _assinaturaAudio;
  SituacaoAudioLeitura _situacaoAudio = const SituacaoAudioLeitura();
  String? _donoAudio;

  /// A Liturgia mora numa página do PageView principal, que
  /// fica viva ao trocar de página: sem vigia, a leitura
  /// continuaria falando na página vizinha, sem pílula para
  /// parar. Enquanto fala, confere se a página saiu da tela.
  Timer? _vigiaPagina;
  final _chaveRaiz = GlobalKey();
  Route<dynamic>? _rota;

  String get _donoTodas =>
      'liturgia:todas:${_data.year}-'
      '${_data.month}-${_data.day}';

  String _donoLeitura(int indice, LeituraLiturgica leitura) =>
      'liturgia:leitura:${_data.year}-${_data.month}-${_data.day}'
      ':$indice:${leitura.referencia}';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ObservadorRotaAtual.atual.addListener(_ouvirRota);
    idiomaAtual.addListener(_ouvirIdioma);
    _assinaturaAudio = _audio.mudancas.listen((situacao) {
      if (!mounted) return;
      setState(() => _situacaoAudio = situacao);
      if (situacao.ativo) {
        _ligarVigiaPagina();
      } else {
        _vigiaPagina?.cancel();
        _vigiaPagina = null;
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _rota = ModalRoute.of(context);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    // Saiu do app (ou a tela apagou): a leitura para, nunca
    // continua falando sozinha em segundo plano.
    if (estado == AppLifecycleState.paused ||
        estado == AppLifecycleState.inactive ||
        estado == AppLifecycleState.detached) {
      _pararAudio();
    }
  }

  /// Tela por cima (santo, capítulo, configurações): saiu da
  /// Liturgia, a leitura para.
  void _ouvirRota() {
    final atual = ObservadorRotaAtual.atual.value;
    if (atual != null && _rota != null && atual != _rota) {
      _pararAudio();
    }
  }

  /// Trocou o idioma do app: para e reconstrói os rótulos.
  void _ouvirIdioma() {
    _pararAudio();
    if (mounted) setState(() {});
  }

  void _ligarVigiaPagina() {
    _vigiaPagina ??= Timer.periodic(const Duration(milliseconds: 400), (_) {
      if (!mounted || !_situacaoAudio.ativo) return;
      final contexto = _chaveRaiz.currentContext;
      final caixa = contexto?.findRenderObject();
      if (caixa is! RenderBox || !caixa.hasSize) return;
      final posicao = caixa.localToGlobal(Offset.zero);
      final vista = View.of(context);
      final larguraTela = vista.physicalSize.width / vista.devicePixelRatio;
      // Página inteira fora da tela (trocou de página no
      // gesto lateral ou pela barra): saiu, para a leitura.
      if (posicao.dx + caixa.size.width <= 1 || posicao.dx >= larguraTela - 1) {
        _pararAudio();
      }
    });
  }

  @override
  void deactivate() {
    _pararAudio();
    super.deactivate();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ObservadorRotaAtual.atual.removeListener(_ouvirRota);
    idiomaAtual.removeListener(_ouvirIdioma);
    _vigiaPagina?.cancel();
    unawaited(_assinaturaAudio?.cancel());
    unawaited(_audio.dispose());
    super.dispose();
  }

  void _pararAudio() {
    if (!_situacaoAudio.ativo &&
        _situacaoAudio.estado != EstadoAudioLeitura.erro) {
      return;
    }
    final dono = _donoAudio;
    _donoAudio = null;
    unawaited(
      _audio
          .parar(dono: dono)
          .then((_) => ShemaSom.instancia.retomarMusicaAposNarracao()),
    );
  }

  /// Texto falado de uma leitura: rótulo, título, referência
  /// (a normalização de `audio_leitura.dart` a expande para
  /// fala) e os versículos da Bíblia do app, sem os números.
  String _textoLeitura(LeituraLiturgica leitura, List<Versiculo> versiculos) {
    return [
      '${leitura.rotulo}.',
      if (leitura.titulo.isNotEmpty) '${leitura.titulo}.',
      '${leitura.referencia}.',
      versiculos.map((v) => v.texto.trim()).join(' '),
    ].join('\n');
  }

  Future<void> _ouvir(String dono, String texto) async {
    ShemaSom.instancia.vibrarLeve();
    _donoAudio = dono;
    // Música para enquanto a leitura é ouvida, como nas
    // orações narradas; volta ao parar, concluir ou falhar.
    await ShemaSom.instancia.pararMusicaParaNarracao();
    // Mudou de dia ou saiu enquanto preparava: não começa.
    if (!mounted || _donoAudio != dono) {
      await ShemaSom.instancia.retomarMusicaAposNarracao();
      return;
    }
    try {
      // O texto é português (Bíblia e rótulos do app): a voz
      // é portuguesa mesmo com a interface em espanhol.
      await _audio.ler(texto, dono: dono, idioma: IdiomaLeitura.portugues);
    } finally {
      if (!_audio.situacao.ativo) {
        await ShemaSom.instancia.retomarMusicaAposNarracao();
      }
    }
  }

  /// Botão de ouvir (todas ou uma leitura): falando, pausa;
  /// pausado, continua; parado, começa.
  Future<void> _ouvirOuPausar(String dono, String texto) async {
    final situacao = _situacaoAudio;
    if (situacao.dono == dono && situacao.falando) {
      await _audio.pausar(dono: dono);
      return;
    }
    if (situacao.dono == dono && situacao.pausado) {
      await _audio.retomar(dono: dono);
      return;
    }
    await _ouvir(dono, texto);
  }

  void _mudarDia(int dias) {
    // Mudou o dia, a leitura do dia anterior para.
    _pararAudio();
    setState(() => _data = _data.add(Duration(days: dias)));
  }

  void _voltarHoje() {
    _pararAudio();
    setState(() {
      final hoje = DateTime.now();
      _data = DateTime(hoje.year, hoje.month, hoje.day);
    });
  }

  Color _corLiturgica(String cor) => paletaLiturgica(
    cor: cor,
    tempo: _liturgia.tempo,
    titulo: _liturgia.titulo,
  ).acento;

  /// Liturgia em cards claros no estilo dos posts do
  /// carrossel (Cainã, 2026-12-28): impasto claro inteiro,
  /// borda ornamentada fina arredondada e fio interno,
  /// como o card claro do feed. Substitui a regra antiga
  /// de Liturgia sem card.
  Widget _caixa({
    required Widget child,
    required EdgeInsets padding,
    VoidCallback? onTap,
    bool dourado = false,
  }) {
    final conteudo = Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        image: const DecorationImage(
          image: AssetImage('assets/capas/impasto-clara-1.webp'),
          fit: BoxFit.cover,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: dourado ? ShemaColors.douradoClaro : const Color(0xFF8A6A2F),
          width: dourado ? 2 : 1.3,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            offset: Offset(0, 10),
            blurRadius: 22,
          ),
        ],
      ),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: const Color(0x668A6A2F), width: 1),
        ),
        child: child,
      ),
    );
    return EntradaViva(
      child: onTap == null
          ? conteudo
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: conteudo,
            ),
    );
  }

  Widget _cabecalho(LiturgiaDia l, bool deitado) {
    final cor = _corLiturgica(l.cor);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Sem logo grande acima do título (Cainã, 2026-12-22):
        // a logo da casca já está no topo.
        Text(
          tituloLiturgiaIdioma(l.titulo),
          textAlign: TextAlign.center,
          style: estiloTitulo(deitado ? 24 : 30, cor: ShemaColors.douradoClaro),
        ),
        const SizedBox(height: 4),
        Text(
          dataIdioma(l.data),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: ShemaColors.areia,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            Selo(texto: nomeTempoIdioma(l.tempo), icone: Icons.wb_sunny),
            Selo(texto: textos.corLiturgica(l.cor), cor: cor, icone: Icons.circle),
            Selo(
              texto: textos.anoSemana(l.cicloDominical, l.cicloSemanal),
              icone: Icons.calendar_month,
            ),
          ],
        ),
        if (l.antifonaEspecial.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            textoLiturgiaIdioma(l.antifonaEspecial),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: ShemaColors.douradoClaro,
            ),
          ),
        ],
        if (l.santo.isNotEmpty) ...[
          const SizedBox(height: 12),
          _caixa(
            padding: const EdgeInsets.all(12),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SantoScreen(
                  store: widget.store,
                  decoracao: decoracaoDoDia(l.data),
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.wb_sunny, size: 22),
                SizedBox(width: 8),
                Flexible(
                  child: Text(
                    textos.santoDoDiaNome(l.santo),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ],
      ],
    );
  }

  /// Botão de ouvir de uma leitura (ou de todas): falando,
  /// vira pausar; pausado, continuar.
  Widget _chipOuvir(String dono, String texto) {
    final situacao = _situacaoAudio;
    final minha = situacao.dono == dono && situacao.ativo;
    return Vidro(
      cor: Color.lerp(
        ShemaColors.superficie,
        TemaLiturgicoScope.de(context).acento,
        .16,
      )!,
      raio: BorderRadius.circular(999),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      elevacao: .8,
      onTap: () => unawaited(_ouvirOuPausar(dono, texto)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            minha && situacao.falando
                ? Icons.pause
                : minha
                ? Icons.play_arrow
                : Icons.volume_up,
            size: 20,
            color: ShemaColors.douradoClaro,
          ),
          SizedBox(width: 6),
          Text(
            minha && situacao.falando
                ? textos.pausar
                : minha
                ? textos.continuar
                : textos.ouvir,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: ShemaColors.douradoClaro,
            ),
          ),
        ],
      ),
    );
  }

  /// Uma leitura inteira: rótulo, referência e o texto da Bíblia do
  /// app, justificado, com o número de cada versículo em dourado.
  /// Tocar leva ao capítulo na Bíblia, no primeiro versículo dela;
  /// o botão de ouvir lê só esta leitura, sem sair da página.
  Widget _leitura(Biblia biblia, LeituraLiturgica leitura, int indice) {
    final versiculos = biblia.resolver(leitura.referencia);
    final evangelho =
        leitura.rotulo.contains('Evangelho') ||
        leitura.rotulo.contains('Paixão');
    return _caixa(
      dourado: evangelho,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      onTap: versiculos.isEmpty
          ? null
          : () {
              ShemaSom.instancia.tocar('abrir_area');
              ShemaSom.instancia.vibrarLeve();
              _abrirVersiculo(context, versiculos.first, store: widget.store);
            },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            rotuloLeituraIdioma(leitura.rotulo),
            textAlign: TextAlign.center,
            style: estiloTitulo(21, cor: ShemaColors.douradoClaro),
          ),
          const SizedBox(height: 2),
          Text(
            leitura.titulo.isEmpty
                ? referenciaIdioma(leitura.referencia)
                : '${tituloLeituraIdioma(leitura.titulo)} · '
                      '${referenciaIdioma(leitura.referencia)}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: ShemaColors.areia,
            ),
          ),
          if (versiculos.isNotEmpty) ...[
            const SizedBox(height: 8),
            Center(
              child: _chipOuvir(
                _donoLeitura(indice, leitura),
                _textoLeitura(leitura, versiculos),
              ),
            ),
          ],
          SizedBox(height: 10),
          if (versiculos.isEmpty)
            Text(
              textos.textoPassagemAusente,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15.5, height: 1.4),
            )
          else
            Text.rich(
              TextSpan(
                children: [
                  for (final v in versiculos) ...[
                    TextSpan(
                      text: '${v.numero} ',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: ShemaColors.douradoClaro,
                      ),
                    ),
                    TextSpan(text: '${v.texto.trim()} '),
                  ],
                ],
              ),
              textAlign: TextAlign.justify,
              style: const TextStyle(
                fontFamily: 'ShemaSerif',
                fontSize: 17,
                height: 1.5,
                color: ShemaColors.marfim,
              ),
            ),
        ],
      ),
    );
  }

  Widget _linha(String rotulo, String valor, IconData icone) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 20, color: ShemaColors.douradoClaro),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              textAlign: TextAlign.justify,
              text: TextSpan(
                style: const TextStyle(
                  fontFamily: 'Roboto',
                  color: ShemaColors.marfim,
                  fontSize: 15,
                  height: 1.3,
                ),
                children: [
                  TextSpan(
                    text: '$rotulo: ',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: ShemaColors.douradoClaro,
                    ),
                  ),
                  TextSpan(text: valor),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _antifonas(LiturgiaDia l) {
    return _caixa(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Column(
        children: [
          if (l.aclamacao.isNotEmpty)
            _linha(textos.aclamacao, textoLiturgiaIdioma(l.aclamacao), Icons.campaign),
          _linha(
            textos.entrada,
            antifonaCorpoIdioma(l.antifonaEntrada),
            Icons.meeting_room,
          ),
          _linha(
            textos.comunhao,
            antifonaCorpoIdioma(l.antifonaComunhao),
            Icons.favorite,
          ),
          if (l.antifonaEspecial.isNotEmpty)
            _linha(textos.antifonaO, textoLiturgiaIdioma(l.antifonaEspecial), Icons.nightlight),
        ],
      ),
    );
  }

  Widget _reflexao(LiturgiaDia l) {
    return _caixa(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            textos.reflexao,
            textAlign: TextAlign.center,
            style: estiloTitulo(20, cor: ShemaColors.douradoClaro),
          ),
          const SizedBox(height: 8),
          Text(
            reflexaoPropositoIdioma(l.reflexao),
            textAlign: TextAlign.justify,
            style: TextStyle(fontSize: 15.5, height: 1.4),
          ),
          SizedBox(height: 8),
          _linha(textos.propositoHoje, reflexaoPropositoIdioma(l.proposito), Icons.flag),
        ],
      ),
    );
  }

  /// "Ouvir as leituras": a celebração inteira, na ordem da
  /// página. Falando, o botão pausa; pausado, continua — a
  /// pílula flutuante faz o mesmo de qualquer ponto da rolagem.
  Widget _botaoOuvirTodas(LiturgiaDia l, Biblia? biblia) {
    final situacao = _situacaoAudio;
    final minha = situacao.dono == _donoTodas && situacao.ativo;
    String textoTodas() => [
      '${l.titulo}.',
      for (final leitura in l.leituras)
        if (biblia!.resolver(leitura.referencia).isNotEmpty)
          _textoLeitura(leitura, biblia.resolver(leitura.referencia)),
    ].join('\n\n');
    return BotaoPrincipal(
      texto: minha && situacao.falando
          ? textos.pausar
          : minha
          ? textos.continuar
          : textos.ouvirLeituras,
      icone: minha && situacao.falando
          ? Icons.pause
          : minha
          ? Icons.play_arrow
          : Icons.volume_up,
      cor: ShemaColors.oliva,
      altura: 56,
      onPressed: biblia == null
          ? null
          : () => unawaited(_ouvirOuPausar(_donoTodas, textoTodas())),
    );
  }

  /// Pílula flutuante do áudio, acima das setas/data: pausar
  /// ou continuar, onde a leitura está e parar. Em erro (sem
  /// voz em português, por exemplo), mostra o motivo e fecha.
  Widget? _pilulaAudio() {
    final situacao = _situacaoAudio;
    if (!situacao.ativo && situacao.estado != EstadoAudioLeitura.erro) {
      return null;
    }
    final erro = situacao.estado == EstadoAudioLeitura.erro;
    final mensagemErro = situacao.erro is SemVozNoIdiomaException
        ? (emEspanhol
              ? 'Sin voz en portugués en este dispositivo'
              : 'Sem voz em português neste aparelho')
        : (emEspanhol
              ? 'Voz no disponible en este dispositivo'
              : 'Voz não disponível neste aparelho');
    Widget acao(IconData icone, String rotulo, VoidCallback aoTocar) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icone, size: 22, color: ShemaColors.douradoClaro),
              const SizedBox(width: 6),
              Text(
                rotulo,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: ShemaColors.douradoClaro,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Positioned(
      left: 14,
      right: 14,
      // Acima das setas/data (base 88 + altura delas), sem
      // cobrir a barra inferior.
      bottom: 136,
      child: Center(
        child: Vidro(
          cor: Color.lerp(
            ShemaColors.superficie,
            TemaLiturgicoScope.de(context).acento,
            .22,
          )!,
          raio: BorderRadius.circular(999),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          elevacao: 1.2,
          child: erro
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.volume_off,
                      size: 22,
                      color: ShemaColors.douradoClaro,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        mensagemErro,
                        maxLines: 2,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: ShemaColors.marfim,
                        ),
                      ),
                    ),
                    acao(Icons.close, textos.parar, _pararAudio),
                  ],
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    acao(
                      situacao.falando ? Icons.pause : Icons.play_arrow,
                      situacao.falando ? textos.pausar : textos.continuar,
                      () => unawaited(_audio.alternarPausa(dono: _donoAudio)),
                    ),
                    if (situacao.totalTrechos > 0)
                      Text(
                        '${situacao.indiceAtual + 1}/'
                        '${situacao.totalTrechos}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: ShemaColors.areia,
                        ),
                      ),
                    acao(Icons.stop, textos.parar, _pararAudio),
                  ],
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = _liturgia;
    final deitado = MediaQuery.sizeOf(context).height < 520;
    return TemaLiturgicoScope(
      paleta: decoracaoDoDia(_data).paleta,
      child: Scaffold(
        key: _chaveRaiz,
        body: FundoShema(
          seguroTopo: false,
          child: Stack(
            children: [
              RolagemFlutuante(
                // Setas e Hoje/data saíram do topo: ficam logo
                // acima da barra inferior, esquerda na extremidade
                // esquerda, direita na extremidade direita e a
                // data centralizada com pequeno espaço (Cainã).
                margem: 14,
                deslocBase: 88,
                // Sem topo próprio, o respiro compensa a casca
                // (logo/perfil/configurações) para o título não
                // nascer atrás da logo.
                respiroTopo: 96,
                folgaTopoInicial: 124,
                folgaBaseInicial: 170,
                // Degradê da altura das setas/Hoje para baixo,
                // atrás delas e da data (nunca tampando).
                // Sem faixa preta atrás das setas/data/barra:
                // o vitral fixo aparece inteiro (Cainã).
                alturaDegradeBase: 0,
                builder: (context, folgaTopo, folgaBase) =>
                    FutureBuilder<Biblia>(
                      future: Biblia.carregar(),
                      builder: (context, foto) {
                        final biblia = foto.data;
                        return ListView(
                          // As leituras passam atrás das setas/data e
                          // da barra inferior ao rolar.
                          padding: EdgeInsets.fromLTRB(
                            18,
                            folgaTopo,
                            18,
                            folgaBase,
                          ),
                          children: [
                            _caixa(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                18,
                                16,
                                18,
                              ),
                              dourado: true,
                              child: _cabecalho(l, deitado),
                            ),
                            const SizedBox(height: 16),
                            _botaoOuvirTodas(l, biblia),
                            const SizedBox(height: 16),
                            if (biblia == null)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 32),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: ShemaColors.dourado,
                                  ),
                                ),
                              )
                            else
                              for (var i = 0; i < l.leituras.length; i++) ...[
                                _leitura(biblia, l.leituras[i], i),
                                const SizedBox(height: 12),
                              ],
                            _antifonas(l),
                            const SizedBox(height: 12),
                            _reflexao(l),
                          ],
                        );
                      },
                    ),
              ),
              BarraAuxiliarAbinhas(
                rotulo: emEspanhol ? 'Día' : 'Dia',
                child: Row(
                  children: [
                    Semantics(
                      button: true,
                      label: emEspanhol ? 'Día anterior' : 'Dia anterior',
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _mudarDia(-1),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Icon(
                            Icons.chevron_left,
                            size: 28,
                            color: Color(0xFFFFF3DC),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _ehHoje ? null : _voltarHoje,
                        child: Text(
                          _ehHoje
                              ? (emEspanhol ? 'Hoy' : 'Hoje')
                              : l.dataFormatada,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFFFF3DC),
                          ),
                        ),
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: emEspanhol ? 'Día siguiente' : 'Dia seguinte',
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _mudarDia(1),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Icon(
                            Icons.chevron_right,
                            size: 28,
                            color: Color(0xFFFFF3DC),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ?_pilulaAudio(),
            ],
          ),
        ),
      ),
    );
  }
}
