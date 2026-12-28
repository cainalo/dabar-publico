part of 'screens.dart';

// ---------------------------------------------------------------------------
// Sugestões e erros (2026-12-28): tipo (sugestão, erro ou
// pedido de conteúdo), onde opcional e mensagem multilinha,
// sobre o módulo puro de sugestoes.dart. O rascunho fica
// guardado no aparelho enquanto a pessoa escreve.
//
// Transporte interino, dito com todas as letras na tela:
// nada é enviado pelo app. O botão formata o texto, copia e
// abre o @dabar.catolico para a pessoa colar e enviar ela
// mesma; o recado continua guardado aqui até ela confirmar
// que colou e enviou. Nunca afirmar envio a partir da cópia.
// Payload mínimo: sem nome, avatar nem identificador — por
// isso o store nem entra no recado.
// ---------------------------------------------------------------------------

class SugestoesScreen extends StatefulWidget {
  const SugestoesScreen({
    super.key,
    this.store,
    this.repositorio,
    this.transporte,
    this.versaoApp,
    this.ondeInicial,
  });

  /// Aceito para a fiação das Configurações; o recado não
  /// carrega dado nenhum do perfil, de propósito.
  final ShemaStore? store;

  /// Repositório/transporte injetáveis (teste/integração);
  /// sem eles valem SharedPreferences e o transporte
  /// interino de copiar + abrir o Instagram.
  final RepositorioSugestoes? repositorio;
  final TransporteSugestoes? transporte;

  /// Versão do app para o payload (ex.: '1.10.0+27'). Sem ela
  /// vale a guardada no rascunho; sem nenhuma, o texto diz
  /// "desconhecida" em vez de inventar uma versão.
  final String? versaoApp;

  /// Pré-preenche o "onde" quando a tela abre a partir de um
  /// lugar concreto (só se não houver rascunho com onde).
  final String? ondeInicial;

  @override
  State<SugestoesScreen> createState() => _SugestoesScreenState();
}

class _SugestoesScreenState extends State<SugestoesScreen> {
  late final _repositorio = widget.repositorio ?? RepositorioSugestoes();
  late final _servico = ServicoSugestoes(
    repositorio: _repositorio,
    transporte: widget.transporte ?? TransporteInterinoInstagram(),
  );

  final _onde = TextEditingController();
  final _mensagem = TextEditingController();
  RascunhoSugestao _rascunho = const RascunhoSugestao();
  List<Sugestao> _fila = const [];
  bool _carregando = true;
  bool _ocupado = false;
  bool _rascunhoGuardado = false;
  String? _aviso;
  bool _avisoErro = false;

  /// Texto que não deu para copiar automaticamente: fica
  /// selecionável na tela para copiar na mão.
  String? _textoParaCopiarNaMao;

  /// Recado recém-copiado esperando a pessoa confirmar que
  /// colou e enviou no Instagram.
  Sugestao? _aguardandoConfirmacao;

  Timer? _debounceRascunho;

  IdiomaSugestao get _idiomaSugestao =>
      emEspanhol ? IdiomaSugestao.espanol : IdiomaSugestao.portugues;

  @override
  void initState() {
    super.initState();
    unawaited(_carregar());
  }

  @override
  void dispose() {
    _debounceRascunho?.cancel();
    _onde.dispose();
    _mensagem.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    try {
      final rascunho = await _repositorio.carregarRascunho();
      final fila = await _repositorio.listarFila();
      if (!mounted) return;
      setState(() {
        if (rascunho != null) {
          _rascunho = rascunho;
          _onde.text = rascunho.onde;
          _mensagem.text = rascunho.mensagem;
          _rascunhoGuardado =
              rascunho.mensagem.trim().isNotEmpty ||
              rascunho.onde.trim().isNotEmpty;
        }
        if (_onde.text.trim().isEmpty &&
            (widget.ondeInicial?.trim().isNotEmpty ?? false)) {
          _onde.text = widget.ondeInicial!.trim();
          _rascunho = _rascunho.copyWith(onde: _onde.text);
        }
        _fila = fila;
        _carregando = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _avisoErro = true;
        _aviso = emEspanhol
            ? 'No se pudo leer lo guardado en este aparato. '
                  'Puedes escribir igual.'
            : 'Não deu para ler o que estava guardado neste '
                  'aparelho. Você pode escrever mesmo assim.';
      });
    }
  }

  // --- Rascunho ----------------------------------------------------------

  void _aoMudar() {
    setState(() {
      _rascunho = _rascunho.copyWith(
        onde: _onde.text,
        mensagem: _mensagem.text,
        idioma: _idiomaSugestao,
        versaoApp: widget.versaoApp ?? _rascunho.versaoApp,
      );
      _rascunhoGuardado = false;
    });
    _debounceRascunho?.cancel();
    _debounceRascunho = Timer(
      const Duration(milliseconds: 600),
      () => unawaited(_salvarRascunho()),
    );
  }

  void _trocarTipo(TipoSugestao tipo) {
    if (_rascunho.tipo == tipo) return;
    setState(() => _rascunho = _rascunho.copyWith(tipo: tipo));
    _debounceRascunho?.cancel();
    _debounceRascunho = Timer(
      const Duration(milliseconds: 600),
      () => unawaited(_salvarRascunho()),
    );
  }

  Future<void> _salvarRascunho() async {
    final retrato = _rascunho;
    try {
      final guardado = await _repositorio.salvarRascunho(retrato);
      if (!mounted) return;
      setState(() {
        // Só adota o UUID reservado se o conteúdo não mudou
        // enquanto salvava: idempotência é de um payload só.
        final mesmoConteudo =
            _rascunho.tipo == retrato.tipo &&
            _rascunho.onde == retrato.onde &&
            _rascunho.mensagem == retrato.mensagem &&
            _rascunho.idioma == retrato.idioma;
        if (mesmoConteudo) {
          _rascunho = _rascunho.copyWith(
            idempotenciaId: guardado.idempotenciaId,
          );
          _rascunhoGuardado = true;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _avisoErro = true;
        _aviso = emEspanhol
            ? 'No se pudo guardar el borrador ahora.'
            : 'Não deu para guardar o rascunho agora.';
      });
    }
  }

  Future<void> _limparFormulario() async {
    _debounceRascunho?.cancel();
    _onde.clear();
    _mensagem.clear();
    setState(() {
      _rascunho = const RascunhoSugestao();
      _rascunhoGuardado = false;
      _textoParaCopiarNaMao = null;
    });
    try {
      await _repositorio.limparRascunho();
    } catch (_) {
      // Formulário já limpo na tela; o rascunho antigo, se
      // ficou, volta na próxima abertura e pode ser limpo lá.
    }
  }

  // --- Validação local PT/ES ---------------------------------------------
  // As regras são as de sugestoes.dart; os textos aqui
  // acompanham o idioma da tela.

  int get _tamanhoMensagem => _mensagem.text.trim().runes.length;

  String? _problema(bool es) {
    if (_onde.text.trim().runes.length > tamanhoMaximoOndeSugestao) {
      return es
          ? 'El campo "dónde" puede tener como máximo '
                '$tamanhoMaximoOndeSugestao caracteres.'
          : 'O campo "onde" pode ter no máximo '
                '$tamanhoMaximoOndeSugestao caracteres.';
    }
    final tamanho = _tamanhoMensagem;
    if (tamanho > 0 && tamanho < tamanhoMinimoMensagemSugestao) {
      return es
          ? 'Escribe un poco más (al menos '
                '$tamanhoMinimoMensagemSugestao caracteres).'
          : 'Escreva um pouco mais (pelo menos '
                '$tamanhoMinimoMensagemSugestao caracteres).';
    }
    if (tamanho > tamanhoMaximoMensagemSugestao) {
      return es
          ? 'El mensaje puede tener como máximo '
                '$tamanhoMaximoMensagemSugestao caracteres.'
          : 'A mensagem pode ter no máximo '
                '$tamanhoMaximoMensagemSugestao caracteres.';
    }
    return null;
  }

  bool get _pronto =>
      !_carregando &&
      !_ocupado &&
      _tamanhoMensagem >= tamanhoMinimoMensagemSugestao &&
      _problema(emEspanhol) == null;

  // --- Copiar + abrir (nunca "enviar") ------------------------------------

  Future<void> _copiarEAbrir() async {
    if (!_pronto) return;
    final es = emEspanhol;
    _debounceRascunho?.cancel();
    setState(() {
      _ocupado = true;
      _aviso = null;
      _textoParaCopiarNaMao = null;
    });
    try {
      final versaoInformada = (widget.versaoApp ?? _rascunho.versaoApp).trim();
      final versao = versaoInformada.isEmpty
          ? (es ? 'desconocida' : 'desconhecida')
          : versaoInformada;
      final rascunho = _rascunho.copyWith(
        onde: _onde.text,
        mensagem: _mensagem.text,
        idioma: _idiomaSugestao,
        versaoApp: versao,
      );
      final sugestao = await _servico.enfileirarRascunho(
        rascunho,
        versaoAppAtual: versao,
      );
      final resultado = await _servico.tentarEntregar(sugestao.idempotenciaId);
      if (!mounted) return;
      await _atualizarFila();
      if (!mounted) return;
      switch (resultado) {
        case SugestaoPreparadaParaCopia(
          :final texto,
          :final copiado,
          :final destinoAberto,
        ):
          setState(() {
            _aguardandoConfirmacao = sugestao;
            _avisoErro = !copiado;
            _aviso = copiado
                ? (destinoAberto
                      ? '${textos.copiadoInstagram} '
                            '${es ? 'Todavía no fue enviado.' : 'Ainda não foi enviado.'}'
                      : (es
                            ? 'Copiado, pero Instagram no se abrió. '
                                  'Abre @dabar.catolico y pega el texto. '
                                  'Todavía no fue enviado.'
                            : 'Copiado, mas o Instagram não abriu. '
                                  'Abra @dabar.catolico e cole o texto. '
                                  'Ainda não foi enviado.'))
                : (es
                      ? 'No se pudo copiar automáticamente. Copia '
                            'el texto de abajo y pégalo en '
                            '@dabar.catolico. Todavía no fue enviado.'
                      : 'Não deu para copiar automaticamente. Copie '
                            'o texto abaixo e cole no '
                            '@dabar.catolico. Ainda não foi enviado.');
            if (!copiado) _textoParaCopiarNaMao = texto;
          });
          // O recado já está na fila; o formulário recomeça
          // limpo e o rascunho guardado foi limpo pelo módulo.
          _onde.clear();
          _mensagem.clear();
          setState(() {
            _rascunho = const RascunhoSugestao();
            _rascunhoGuardado = false;
          });
        case SugestaoEnviada():
          setState(() {
            _aguardandoConfirmacao = null;
            _avisoErro = false;
            _aviso = es ? 'Enviado. ¡Gracias!' : 'Enviado. Obrigado!';
          });
          await _limparFormulario();
        case EntregaSugestaoIndisponivel(:final motivo):
          setState(() {
            _aguardandoConfirmacao = null;
            _avisoErro = true;
            _aviso =
                '$motivo '
                '${es ? 'Tu mensaje quedó guardado aquí abajo.' : 'Seu recado ficou guardado aqui embaixo.'}';
          });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _avisoErro = true;
        _aviso = es
            ? 'No se pudo preparar ahora. Tu borrador quedó guardado.'
            : 'Não deu para preparar agora. Seu rascunho ficou guardado.';
      });
      unawaited(_salvarRascunho());
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _atualizarFila() async {
    try {
      final fila = await _repositorio.listarFila();
      if (mounted) setState(() => _fila = fila);
    } catch (_) {
      // Fila ilegível agora não apaga o que a tela já mostra.
    }
  }

  Future<void> _confirmarEnvioManual(Sugestao sugestao) async {
    final es = emEspanhol;
    try {
      await _servico.confirmarEnvioManual(sugestao.idempotenciaId);
      if (!mounted) return;
      setState(() {
        if (_aguardandoConfirmacao?.idempotenciaId == sugestao.idempotenciaId) {
          _aguardandoConfirmacao = null;
        }
        _avisoErro = false;
        _aviso = es ? 'Listo. ¡Gracias!' : 'Pronto. Obrigado!';
        _textoParaCopiarNaMao = null;
      });
      await _atualizarFila();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _avisoErro = true;
        _aviso = es
            ? 'No se pudo quitar de la lista ahora.'
            : 'Não deu para tirar da lista agora.';
      });
    }
  }

  Future<void> _tentarDeNovo(Sugestao sugestao) async {
    if (_ocupado) return;
    final es = emEspanhol;
    setState(() {
      _ocupado = true;
      _aviso = null;
      _textoParaCopiarNaMao = null;
    });
    try {
      final resultado = await _servico.tentarEntregar(sugestao.idempotenciaId);
      if (!mounted) return;
      await _atualizarFila();
      if (!mounted) return;
      switch (resultado) {
        case SugestaoPreparadaParaCopia(
          :final texto,
          :final copiado,
          :final destinoAberto,
        ):
          setState(() {
            _aguardandoConfirmacao = sugestao;
            _avisoErro = !copiado;
            _aviso = copiado
                ? (destinoAberto
                      ? '${textos.copiadoInstagram} '
                            '${es ? 'Todavía no fue enviado.' : 'Ainda não foi enviado.'}'
                      : (es
                            ? 'Copiado, pero Instagram no se abrió. '
                                  'Abre @dabar.catolico y pega el texto. '
                                  'Todavía no fue enviado.'
                            : 'Copiado, mas o Instagram não abriu. '
                                  'Abra @dabar.catolico e cole o texto. '
                                  'Ainda não foi enviado.'))
                : (es
                      ? 'No se pudo copiar automáticamente. Copia '
                            'el texto de abajo y pégalo en '
                            '@dabar.catolico. Todavía no fue enviado.'
                      : 'Não deu para copiar automaticamente. Copie '
                            'o texto abaixo e cole no '
                            '@dabar.catolico. Ainda não foi enviado.');
            if (!copiado) _textoParaCopiarNaMao = texto;
          });
        case SugestaoEnviada():
          setState(() {
            _aguardandoConfirmacao = null;
            _avisoErro = false;
            _aviso = es ? 'Enviado. ¡Gracias!' : 'Enviado. Obrigado!';
          });
        case EntregaSugestaoIndisponivel(:final motivo):
          setState(() {
            _avisoErro = true;
            _aviso = motivo;
          });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _avisoErro = true;
        _aviso = es
            ? 'No se pudo preparar ahora.'
            : 'Não deu para preparar agora.';
      });
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _excluirDaFila(Sugestao sugestao) async {
    try {
      await _repositorio.removerDaFila(sugestao.idempotenciaId);
      if (!mounted) return;
      if (_aguardandoConfirmacao?.idempotenciaId == sugestao.idempotenciaId) {
        setState(() => _aguardandoConfirmacao = null);
      }
      await _atualizarFila();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _avisoErro = true;
        _aviso = emEspanhol
            ? 'No se pudo quitar de la lista ahora.'
            : 'Não deu para tirar da lista agora.';
      });
    }
  }

  Future<void> _copiarNaMao() async {
    final texto = _textoParaCopiarNaMao;
    if (texto == null) return;
    final es = emEspanhol;
    try {
      await Clipboard.setData(ClipboardData(text: texto));
      if (!mounted) return;
      setState(() {
        _avisoErro = false;
        _aviso =
            '${textos.copiadoInstagram} '
            '${es ? 'Todavía no fue enviado.' : 'Ainda não foi enviado.'}';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _avisoErro = true;
        _aviso = es
            ? 'Tampoco se pudo copiar. Selecciona el texto y cópialo.'
            : 'Também não deu para copiar. Selecione o texto e copie.';
      });
    }
  }

  // --- Interface ---------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<IdiomaApp>(
      valueListenable: idiomaAtual,
      builder: (context, _, _) {
        final es = emEspanhol;
        return Scaffold(
          body: FundoShema(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                18,
                8,
                18,
                folgaBarraInferior + MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Cabecalho(titulo: textos.sugestoesErros),
                  const SizedBox(height: 14),
                  if (_carregando) ...[
                    const Center(
                      child: CircularProgressIndicator(
                        color: ShemaColors.douradoClaro,
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                  _tipos(es),
                  const SizedBox(height: 18),
                  CampoDabar(
                    rotulo: es ? '¿Dónde? (opcional)' : 'Onde? (opcional)',
                    controller: _onde,
                    dica: es
                        ? 'Pantalla, libro, página…'
                        : 'Tela, livro, página…',
                    icone: Icons.place_outlined,
                    aoMudar: (_) => _aoMudar(),
                  ),
                  const SizedBox(height: 18),
                  _campoMensagem(es),
                  const SizedBox(height: 8),
                  _linhaEstado(es),
                  const SizedBox(height: 16),
                  Text(
                    es
                        ? 'Nada se envía desde la app: el texto se copia '
                              'y tú lo pegas y envías en Instagram.'
                        : 'Nada é enviado pelo app: o texto é copiado '
                              'e você cola e envia no Instagram.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                      color: ShemaColors.areia,
                    ),
                  ),
                  const SizedBox(height: 12),
                  BotaoPrincipal(
                    key: const ValueKey('copiar-abrir-sugestao'),
                    texto: es
                        ? 'Copiar y abrir @dabar.catolico'
                        : 'Copiar e abrir @dabar.catolico',
                    icone: Icons.content_copy,
                    altura: 60,
                    cor: ShemaColors.vinho,
                    onPressed: _pronto
                        ? () => unawaited(_copiarEAbrir())
                        : null,
                  ),
                  if (_aviso != null) ...[
                    const SizedBox(height: 16),
                    _cardAviso(es),
                  ],
                  if (_textoParaCopiarNaMao != null) ...[
                    const SizedBox(height: 12),
                    _cardTextoNaMao(es),
                  ],
                  if (_aguardandoConfirmacao != null) ...[
                    const SizedBox(height: 16),
                    _cardConfirmacao(es, _aguardandoConfirmacao!),
                  ],
                  if (_fila.isNotEmpty) ...[
                    const SizedBox(height: 26),
                    Text(
                      es
                          ? 'Guardado en este aparato'
                          : 'Guardado neste aparelho',
                      style: estiloTitulo(20),
                    ),
                    const SizedBox(height: 12),
                    for (final sugestao in _fila) ...[
                      _cardFila(es, sugestao),
                      const SizedBox(height: 10),
                    ],
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _tipos(bool es) {
    Widget botao(TipoSugestao tipo, IconData icone, Color cor) {
      return Expanded(
        child: BotaoPrincipal(
          key: ValueKey('tipo-sugestao-${tipo.codigo}'),
          texto: tipo.rotulo(_idiomaSugestao),
          icone: _rascunho.tipo == tipo ? Icons.check : icone,
          altura: 54,
          cor: cor,
          compacto: true,
          selecionado: _rascunho.tipo == tipo,
          onPressed: () => _trocarTipo(tipo),
        ),
      );
    }

    return Row(
      children: [
        botao(
          TipoSugestao.sugestao,
          Icons.lightbulb_outline,
          ShemaColors.oliva,
        ),
        const SizedBox(width: 10),
        botao(
          TipoSugestao.erro,
          Icons.report_problem_outlined,
          ShemaColors.tijolo,
        ),
        const SizedBox(width: 10),
        botao(TipoSugestao.conteudo, Icons.auto_stories, ShemaColors.azul),
      ],
    );
  }

  Widget _campoMensagem(bool es) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            es ? 'Mensaje' : 'Mensagem',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: .4,
              color: ShemaColors.douradoClaro,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Vidro(
          cor: ShemaColors.superficieAlta,
          raio: BorderRadius.circular(24),
          elevacao: 1,
          bordaCor: ShemaColors.dourado.withValues(alpha: .45),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
          child: TextField(
            key: const ValueKey('mensagem-sugestao'),
            controller: _mensagem,
            minLines: 6,
            maxLines: 12,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            onChanged: (_) => _aoMudar(),
            style: const TextStyle(
              fontSize: 16.5,
              height: 1.45,
              fontWeight: FontWeight.w600,
              color: ShemaColors.marfim,
            ),
            decoration: InputDecoration(
              hintText: es
                  ? 'Cuéntalo con tus palabras…'
                  : 'Conte com suas palavras…',
              hintStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: ShemaColors.areia,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _linhaEstado(bool es) {
    final problema = _problema(es);
    final temConteudo =
        _mensagem.text.trim().isNotEmpty || _onde.text.trim().isNotEmpty;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            problema ??
                (_rascunhoGuardado && temConteudo
                    ? (es ? 'Borrador guardado' : 'Rascunho guardado')
                    : ''),
            style: TextStyle(
              fontSize: 14,
              height: 1.35,
              fontWeight: FontWeight.w700,
              color: problema != null
                  ? ShemaColors.tijolo
                  : ShemaColors.douradoClaro,
            ),
          ),
        ),
        if (temConteudo)
          TextButton(
            onPressed: _ocupado ? null : () => unawaited(_limparFormulario()),
            child: Text(es ? 'Limpiar' : 'Limpar'),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            '$_tamanhoMensagem/$tamanhoMaximoMensagemSugestao',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: ShemaColors.areia,
            ),
          ),
        ),
      ],
    );
  }

  Widget _cardAviso(bool es) {
    return ShemaCard(
      cor: _avisoErro ? ShemaColors.pastelTijolo : ShemaColors.pastelOliva,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            _avisoErro ? Icons.report_problem_outlined : Icons.check_circle,
            size: 25,
            color: _avisoErro ? ShemaColors.tijolo : ShemaColors.oliva,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _aviso!,
              style: const TextStyle(
                fontSize: 15.5,
                height: 1.4,
                fontWeight: FontWeight.w700,
                color: ShemaColors.marfim,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardTextoNaMao(bool es) {
    return ShemaCard(
      cor: ShemaColors.superficieAlta,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SelectableText(
            _textoParaCopiarNaMao!,
            style: const TextStyle(
              fontSize: 15,
              height: 1.45,
              fontWeight: FontWeight.w600,
              color: ShemaColors.marfim,
            ),
          ),
          const SizedBox(height: 14),
          BotaoPrincipal(
            texto: es ? 'Copiar el texto' : 'Copiar o texto',
            icone: Icons.content_copy,
            altura: 52,
            cor: ShemaColors.azul,
            onPressed: () => unawaited(_copiarNaMao()),
          ),
        ],
      ),
    );
  }

  Widget _cardConfirmacao(bool es, Sugestao sugestao) {
    return ShemaCard(
      cor: ShemaColors.pastelDourado,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            es
                ? '¿Ya pegaste y enviaste en Instagram?'
                : 'Você já colou e enviou no Instagram?',
            textAlign: TextAlign.center,
            style: estiloTitulo(19),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: BotaoPrincipal(
                  texto: es ? 'Todavía no' : 'Ainda não',
                  icone: Icons.schedule,
                  altura: 52,
                  cor: ShemaColors.terracota,
                  compacto: true,
                  onPressed: () =>
                      setState(() => _aguardandoConfirmacao = null),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BotaoPrincipal(
                  texto: es ? 'Ya envié' : 'Já enviei',
                  icone: Icons.check,
                  altura: 52,
                  cor: ShemaColors.oliva,
                  compacto: true,
                  onPressed: () => unawaited(_confirmarEnvioManual(sugestao)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cardFila(bool es, Sugestao sugestao) {
    final aguardando =
        _aguardandoConfirmacao?.idempotenciaId == sugestao.idempotenciaId;
    return ShemaCard(
      key: ValueKey('fila-sugestao-${sugestao.idempotenciaId}'),
      cor: ShemaColors.superficieAlta,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Selo(
                texto: sugestao.tipo.rotulo(sugestao.idioma),
                cor: switch (sugestao.tipo) {
                  TipoSugestao.sugestao => ShemaColors.oliva,
                  TipoSugestao.erro => ShemaColors.tijolo,
                  TipoSugestao.conteudo => ShemaColors.azul,
                },
              ),
              const Spacer(),
              IconButton(
                tooltip: es ? 'Quitar de la lista' : 'Tirar da lista',
                onPressed: _ocupado
                    ? null
                    : () => unawaited(_excluirDaFila(sugestao)),
                icon: const Icon(
                  Icons.delete_outline,
                  size: 24,
                  color: ShemaColors.areia,
                ),
              ),
            ],
          ),
          if (sugestao.onde != null) ...[
            const SizedBox(height: 6),
            Text(
              '${es ? 'Dónde' : 'Onde'}: ${sugestao.onde}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: ShemaColors.areia,
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            sugestao.mensagem,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15.5,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: ShemaColors.marfim,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            es
                ? 'Todavía no fue enviado por la app.'
                : 'Ainda não foi enviado pelo app.',
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: ShemaColors.douradoClaro,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: BotaoPrincipal(
                  texto: es ? 'Copiar y abrir' : 'Copiar e abrir',
                  icone: Icons.content_copy,
                  altura: 50,
                  cor: ShemaColors.vinho,
                  compacto: true,
                  onPressed: _ocupado
                      ? null
                      : () => unawaited(_tentarDeNovo(sugestao)),
                ),
              ),
              if (!aguardando) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: BotaoPrincipal(
                    texto: es ? 'Ya envié' : 'Já enviei',
                    icone: Icons.check,
                    altura: 50,
                    cor: ShemaColors.oliva,
                    compacto: true,
                    onPressed: _ocupado
                        ? null
                        : () => unawaited(_confirmarEnvioManual(sugestao)),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
