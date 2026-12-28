part of 'screens.dart';

// ---------------------------------------------------------------------------
// Minha coleção (2026-12-28): lista mista do que a pessoa
// guardou (favorito) e marcou como lido — conteúdo, versículo,
// oração e santo — sobre a coleção pessoal do aparelho
// (colecao_pessoal.dart). Filtro flutuante à esquerda, perto
// da barra inferior, como manda a regra dos flutuantes;
// voltar à direita pelo Cabecalho. Toque abre o destino de
// verdade; bookmark e check no card alternam favorito/lido
// sem sair da lista.
//
// Ids como o resto do app já grava: conteúdo =
// PublicacaoInstagram.id, oração = Oracao.id, versículo =
// Versiculo.chave ("COD|capítulo|versículo"), santo = nome
// tradicional português. A resolução também aceita santo por
// slug normalizado. Item cujo id saiu do catálogo não some
// nem finge: card honesto, com o id e os botões para tirar
// da coleção. Tags nunca aparecem aqui.
// ---------------------------------------------------------------------------

/// Quem integra pode interceptar o toque num registro:
/// devolver `true` assume a abertura; `false` (ou callback
/// ausente) usa o destino padrão desta tela.
typedef AoAbrirRegistroColecao = bool Function(
  BuildContext context,
  RegistroColecao registro,
);

enum _FiltroColecao {
  tudo,
  favoritos,
  lidos,
  conteudo,
  versiculos,
  oracoes,
  santos,
}

extension on _FiltroColecao {
  String rotulo(bool es) => switch (this) {
    _FiltroColecao.tudo => textos.tudo,
    _FiltroColecao.favoritos => textos.favoritos,
    _FiltroColecao.lidos => es ? 'Leídos' : 'Lidos',
    _FiltroColecao.conteudo => textos.navConteudo,
    _FiltroColecao.versiculos => textos.versiculos,
    _FiltroColecao.oracoes => textos.oracoesBusca,
    _FiltroColecao.santos => textos.santos,
  };

  IconData get icone => switch (this) {
    _FiltroColecao.tudo => Icons.all_inclusive,
    _FiltroColecao.favoritos => Icons.bookmark,
    _FiltroColecao.lidos => Icons.check_circle,
    _FiltroColecao.conteudo => Icons.auto_stories,
    _FiltroColecao.versiculos => Icons.menu_book,
    _FiltroColecao.oracoes => Icons.volunteer_activism,
    _FiltroColecao.santos => Icons.emoji_events,
  };

  Color get cor => switch (this) {
    _FiltroColecao.tudo => ShemaColors.oliva,
    _FiltroColecao.favoritos => ShemaColors.dourado,
    _FiltroColecao.lidos => ShemaColors.ceu,
    _FiltroColecao.conteudo => ShemaColors.azul,
    _FiltroColecao.versiculos => ShemaColors.terracota,
    _FiltroColecao.oracoes => ShemaColors.vinho,
    _FiltroColecao.santos => ShemaColors.dourado,
  };

  bool aceita(RegistroColecao registro) => switch (this) {
    _FiltroColecao.tudo => true,
    _FiltroColecao.favoritos => registro.favorito,
    _FiltroColecao.lidos => registro.lido,
    _FiltroColecao.conteudo => registro.tipo == TipoColecao.conteudo,
    _FiltroColecao.versiculos => registro.tipo == TipoColecao.versiculo,
    _FiltroColecao.oracoes => registro.tipo == TipoColecao.oracao,
    _FiltroColecao.santos => registro.tipo == TipoColecao.santo,
  };
}

/// Um registro já resolvido contra o catálogo atual, pronto
/// para virar card. [encontrado] falso = órfão honesto.
class _ItemColecaoResolvido {
  const _ItemColecaoResolvido({
    required this.titulo,
    this.subtitulo = '',
    this.trecho = '',
    this.capa,
    required this.icone,
    required this.cor,
    this.encontrado = true,
    this.abrir,
  });

  final String titulo;
  final String subtitulo;
  final String trecho;
  final String? capa;
  final IconData icone;
  final Color cor;
  final bool encontrado;

  /// Abertura do destino; nula quando não há para onde ir
  /// (órfão, Bíblia ainda carregando/falhou).
  final VoidCallback? abrir;
}

class MinhaColecaoScreen extends StatefulWidget {
  const MinhaColecaoScreen({
    super.key,
    this.store,
    this.colecao,
    this.aoAbrirRegistro,
  });

  /// Para abrir oração e leitura da Bíblia nas páginas delas.
  final ShemaStore? store;

  /// Coleção injetável (teste/integração); sem ela vale a
  /// instância compartilhada do aparelho.
  final ColecaoPessoal? colecao;

  /// Interceptação opcional do toque; ver [AoAbrirRegistroColecao].
  final AoAbrirRegistroColecao? aoAbrirRegistro;

  @override
  State<MinhaColecaoScreen> createState() => _MinhaColecaoScreenState();
}

class _MinhaColecaoScreenState extends State<MinhaColecaoScreen> {
  _FiltroColecao _filtro = _FiltroColecao.tudo;
  bool _filtroAberto = false;
  bool _erroCarregar = false;
  Biblia? _biblia;
  bool _bibliaFalhou = false;

  ColecaoPessoal get _colecao => widget.colecao ?? ColecaoPessoal.instancia;

  @override
  void initState() {
    super.initState();
    unawaited(_carregar());
    unawaited(_carregarBiblia());
  }

  Future<void> _carregar() async {
    try {
      await _colecao.carregar();
      if (mounted && _erroCarregar) setState(() => _erroCarregar = false);
    } catch (_) {
      if (mounted) setState(() => _erroCarregar = true);
    }
  }

  /// Versículo guardado só vira referência e texto com a
  /// Bíblia carregada; até lá o card diz que está carregando,
  /// e se falhar diz que falhou — nunca inventa o texto.
  Future<void> _carregarBiblia() async {
    try {
      final biblia = await Biblia.carregar();
      if (mounted) setState(() => _biblia = biblia);
    } catch (_) {
      if (mounted) setState(() => _bibliaFalhou = true);
    }
  }

  Future<void> _alternar(
    RegistroColecao registro, {
    required bool favorito,
  }) async {
    final es = emEspanhol;
    try {
      if (favorito) {
        await _colecao.alternarFavorito(registro.tipo, registro.id);
      } else {
        await _colecao.alternarLido(registro.tipo, registro.id);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            es
                ? 'No se pudo guardar ahora. Inténtalo de nuevo.'
                : 'Não deu para guardar agora. Tente de novo.',
          ),
        ),
      );
    }
  }

  void _abrir(RegistroColecao registro, _ItemColecaoResolvido item) {
    if (widget.aoAbrirRegistro?.call(context, registro) == true) return;
    final abrir = item.abrir;
    if (abrir != null) {
      abrir();
      return;
    }
    // Sem destino: folha honesta em vez de toque morto.
    final es = emEspanhol;
    unawaited(
      _mostrarFolhaTexto(
        context,
        titulo: item.titulo,
        subtitulo: item.subtitulo,
        cor: item.cor,
        blocos: [
          (
            '',
            item.encontrado
                ? (es
                      ? 'Este elemento no se puede abrir ahora.'
                      : 'Este item não dá para abrir agora.')
                : (es
                      ? 'Este elemento ya no está en la app. Puedes '
                            'quitarlo de tu colección con los botones '
                            'de la tarjeta.'
                      : 'Este item não está mais no app. Você pode '
                            'tirar ele da coleção pelos botões do card.'),
          ),
          (es ? 'Registro' : 'Registro', registro.id),
        ],
      ),
    );
  }

  // --- Resolução contra o catálogo -------------------------------------

  _ItemColecaoResolvido _resolver(RegistroColecao registro, bool es) {
    return switch (registro.tipo) {
      TipoColecao.conteudo => _resolverConteudo(registro, es),
      TipoColecao.versiculo => _resolverVersiculo(registro, es),
      TipoColecao.oracao => _resolverOracao(registro, es),
      TipoColecao.santo => _resolverSanto(registro, es),
    };
  }

  _ItemColecaoResolvido _orfao(
    RegistroColecao registro,
    bool es, {
    required String titulo,
    required IconData icone,
    required Color cor,
  }) {
    return _ItemColecaoResolvido(
      titulo: titulo,
      subtitulo: es ? 'Ya no está en la app' : 'Não está mais no app',
      trecho: registro.id,
      icone: icone,
      cor: cor,
      encontrado: false,
    );
  }

  _ItemColecaoResolvido _resolverConteudo(RegistroColecao registro, bool es) {
    PublicacaoInstagram? publicacao;
    for (final candidata in publicacoesInstagram) {
      if (candidata.id == registro.id) {
        publicacao = candidata;
        break;
      }
    }
    if (publicacao == null) {
      return _orfao(
        registro,
        es,
        titulo: es ? 'Contenido guardado' : 'Conteúdo guardado',
        icone: Icons.auto_stories,
        cor: ShemaColors.azul,
      );
    }
    final pub = publicacao;
    return _ItemColecaoResolvido(
      titulo: pub.tituloAtual,
      subtitulo: pub.dataFormatada,
      trecho: pub.citacaoAtual,
      capa: pub.capa,
      icone: Icons.auto_stories,
      cor: ShemaColors.azul,
      abrir: () => _abrirPublicacao(context, pub),
    );
  }

  _ItemColecaoResolvido _resolverVersiculo(RegistroColecao registro, bool es) {
    final partes = registro.id.split('|');
    final capitulo = partes.length == 3 ? int.tryParse(partes[1]) : null;
    final numero = partes.length == 3 ? int.tryParse(partes[2]) : null;
    if (partes.length != 3 || capitulo == null || numero == null) {
      return _orfao(
        registro,
        es,
        titulo: es ? 'Versículo guardado' : 'Versículo guardado',
        icone: Icons.menu_book,
        cor: ShemaColors.terracota,
      );
    }
    final biblia = _biblia;
    if (biblia == null) {
      return _ItemColecaoResolvido(
        titulo: es ? 'Versículo' : 'Versículo',
        subtitulo: _bibliaFalhou
            ? (es ? 'La Biblia no cargó ahora' : 'A Bíblia não carregou agora')
            : (es ? 'Cargando la Biblia…' : 'Carregando a Bíblia…'),
        icone: Icons.menu_book,
        cor: ShemaColors.terracota,
      );
    }
    final versiculo = biblia.versiculo(partes[0], capitulo, numero);
    if (versiculo == null) {
      return _orfao(
        registro,
        es,
        titulo: es ? 'Versículo guardado' : 'Versículo guardado',
        icone: Icons.menu_book,
        cor: ShemaColors.terracota,
      );
    }
    return _ItemColecaoResolvido(
      titulo: versiculo.referencia,
      trecho: versiculo.texto,
      icone: Icons.menu_book,
      cor: ShemaColors.terracota,
      abrir: () =>
          unawaited(_abrirVersiculo(context, versiculo, store: widget.store)),
    );
  }

  _ItemColecaoResolvido _resolverOracao(RegistroColecao registro, bool es) {
    Oracao? oracao;
    for (final candidata in oracoesConhecidas) {
      if (candidata.id == registro.id) {
        oracao = candidata;
        break;
      }
    }
    if (oracao == null) {
      return _orfao(
        registro,
        es,
        titulo: es ? 'Oración guardada' : 'Oração guardada',
        icone: Icons.volunteer_activism,
        cor: ShemaColors.vinho,
      );
    }
    final ora = oracao;
    return _ItemColecaoResolvido(
      titulo: ora.titulo,
      subtitulo: ora.tituloLatim == ora.titulo ? '' : ora.tituloLatim,
      trecho: ora.portugues,
      icone: Icons.volunteer_activism,
      cor: ShemaColors.vinho,
      abrir: () => _abrirOracaoDestino(context, ora, store: widget.store),
    );
  }

  _ItemColecaoResolvido _resolverSanto(RegistroColecao registro, bool es) {
    // Nome tradicional português é o id; slug normalizado
    // também resolve, para não órfão um santo que existe.
    String? nome = santoInfoPorNome(registro.id)?.nome;
    nome ??= santosCompletos.containsKey(registro.id) ? registro.id : null;
    if (nome == null) {
      final alvo = normalizarBusca(registro.id).replaceAll(' ', '-');
      for (final santo in santosBase) {
        if (normalizarBusca(santo.nome).replaceAll(' ', '-') == alvo) {
          nome = santo.nome;
          break;
        }
      }
      if (nome == null) {
        for (final chave in santosCompletos.keys) {
          if (normalizarBusca(chave).replaceAll(' ', '-') == alvo) {
            nome = chave;
            break;
          }
        }
      }
    }
    if (nome == null) {
      return _orfao(
        registro,
        es,
        titulo: es ? 'Santo guardado' : 'Santo guardado',
        icone: Icons.emoji_events,
        cor: ShemaColors.dourado,
      );
    }
    final nomeSanto = nome;
    final info = santoInfoPorNome(nomeSanto);
    final completo = santoCompletoPorNome(nomeSanto);
    final subtitulo = (completo?.localAnos.isNotEmpty ?? false)
        ? completo!.localAnos
        : info == null
        ? ''
        : info.data == 'movel' || info.data.isEmpty
        ? info.grau
        : '${info.grau} · ${info.data.split('-').reversed.join('/')}';
    final trecho = (completo?.bio.isNotEmpty ?? false)
        ? completo!.bio
        : (info?.frase.isNotEmpty ?? false)
        ? info!.frase
        : (info?.fatos.firstOrNull ?? '');
    return _ItemColecaoResolvido(
      titulo: nomeSanto,
      subtitulo: subtitulo,
      trecho: trecho,
      icone: Icons.emoji_events,
      cor: ShemaColors.dourado,
      abrir: () => _abrirSantoDestino(context, nomeSanto, completo: completo),
    );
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
            child: Stack(
              fit: StackFit.expand,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                      child: Cabecalho(titulo: textos.minhaColecao),
                    ),
                    Expanded(child: _corpo(es)),
                  ],
                ),
                _filtroFlutuante(es),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _corpo(bool es) {
    return ListenableBuilder(
      listenable: _colecao,
      builder: (context, _) {
        if (_erroCarregar && _colecao.quantidade == 0) {
          return _estadoVazio(
            icone: Icons.bookmark_border,
            titulo: es
                ? 'No se pudo leer tu colección ahora.'
                : 'Não deu para ler sua coleção agora.',
            texto: '',
            acao: BotaoPrincipal(
              texto: es ? 'Intentar de nuevo' : 'Tentar de novo',
              icone: Icons.refresh,
              altura: 54,
              cor: ShemaColors.dourado,
              onPressed: () => unawaited(_carregar()),
            ),
          );
        }
        if (!_colecao.carregado && _colecao.quantidade == 0) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(
                  color: ShemaColors.douradoClaro,
                ),
                const SizedBox(height: 16),
                Text(
                  es ? 'Cargando tu colección…' : 'Carregando sua coleção…',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: ShemaColors.marfim,
                  ),
                ),
              ],
            ),
          );
        }
        final registros = [
          for (final registro in _colecao.registros)
            if (_filtro.aceita(registro)) registro,
        ];
        if (registros.isEmpty) {
          if (_colecao.quantidade == 0) {
            return _estadoVazio(
              icone: Icons.bookmark_border,
              titulo: textos.nadaGuardado,
              texto: es
                  ? 'Toca en Guardar en un contenido, versículo, '
                        'oración o santo y aparece aquí.'
                  : 'Toque em Guardar num conteúdo, versículo, '
                        'oração ou santo e ele aparece aqui.',
            );
          }
          return _estadoVazio(
            icone: _filtro.icone,
            titulo: es
                ? 'Nada en este filtro todavía.'
                : 'Nada neste filtro ainda.',
            texto: '',
            acao: BotaoPrincipal(
              texto: textos.tudo,
              icone: Icons.all_inclusive,
              altura: 54,
              cor: ShemaColors.oliva,
              onPressed: () => setState(() {
                _filtro = _FiltroColecao.tudo;
                _filtroAberto = false;
              }),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, folgaBarraInferior),
          itemCount: registros.length,
          itemBuilder: (context, i) {
            final registro = registros[i];
            final item = _resolver(registro, es);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _CardColecao(
                registro: registro,
                item: item,
                es: es,
                onTap: () => _abrir(registro, item),
                aoAlternarFavorito: () =>
                    unawaited(_alternar(registro, favorito: true)),
                aoAlternarLido: () =>
                    unawaited(_alternar(registro, favorito: false)),
              ),
            );
          },
        );
      },
    );
  }

  Widget _estadoVazio({
    required IconData icone,
    required String titulo,
    required String texto,
    Widget? acao,
  }) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 24, 28, folgaBarraInferior),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 54, color: ShemaColors.douradoClaro),
            const SizedBox(height: 18),
            Text(titulo, textAlign: TextAlign.center, style: estiloTitulo(23)),
            if (texto.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                texto,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15.5,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                  color: ShemaColors.areia,
                ),
              ),
            ],
            if (acao != null) ...[const SizedBox(height: 20), acao],
          ],
        ),
      ),
    );
  }

  /// Filtro flutuante à esquerda, perto da barra inferior
  /// (regra dos flutuantes): tocou, sobem as pílulas; tocou
  /// numa, filtra e fecha. Sem faixa de chips no topo.
  Widget _filtroFlutuante(bool es) {
    Widget item(_FiltroColecao filtro) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: BotaoPrincipal(
        texto: filtro.rotulo(es),
        icone: _filtro == filtro ? Icons.check : filtro.icone,
        altura: 48,
        cor: filtro.cor,
        selecionado: _filtro == filtro,
        onPressed: () => setState(() {
          _filtro = filtro;
          _filtroAberto = false;
        }),
      ),
    );
    return Positioned(
      left: 18,
      bottom: baseBotoesFlutuantes + MediaQuery.paddingOf(context).bottom,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSlide(
            offset: _filtroAberto ? Offset.zero : const Offset(0, .18),
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            child: AnimatedOpacity(
              opacity: _filtroAberto ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: IgnorePointer(
                ignoring: !_filtroAberto,
                child: SizedBox(
                  width: 250,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(context).height * .58,
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final filtro in _FiltroColecao.values)
                            item(filtro),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          BotaoFiltrosRedondo(
            visiveis: _filtroAberto,
            onTap: () => setState(() => _filtroAberto = !_filtroAberto),
          ),
        ],
      ),
    );
  }
}

/// Card de um item guardado: capa real no conteúdo, medalhão
/// de tinta nos outros tipos, título, linha secundária,
/// trecho, quando foi guardado/lido e os dois botões de
/// estado (bookmark dourado, check verde) sem sair da lista.
class _CardColecao extends StatelessWidget {
  const _CardColecao({
    required this.registro,
    required this.item,
    required this.es,
    required this.onTap,
    required this.aoAlternarFavorito,
    required this.aoAlternarLido,
  });

  final RegistroColecao registro;
  final _ItemColecaoResolvido item;
  final bool es;
  final VoidCallback onTap;
  final VoidCallback aoAlternarFavorito;
  final VoidCallback aoAlternarLido;

  String _data(DateTime data) {
    final local = data.toLocal();
    String dois(int valor) => valor.toString().padLeft(2, '0');
    return '${dois(local.day)}/${dois(local.month)}/${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    final estados = <String>[
      if (registro.favorito && registro.favoritoEm != null)
        '${es ? 'Guardado el' : 'Guardado em'} ${_data(registro.favoritoEm!)}',
      if (registro.lido && registro.lidoEm != null)
        '${es ? 'Leído el' : 'Lido em'} ${_data(registro.lidoEm!)}',
    ];

    Widget medalhao() => Container(
      width: 54,
      height: 54,
      decoration: decoracaoVidro(
        cor: item.cor,
        raio: BorderRadius.circular(18),
        alphaTopo: .94,
        alphaBase: .86,
        elevacao: .6,
      ),
      child: Icon(item.icone, size: 27, color: corTextoSobreVidro(item.cor)),
    );

    Widget botaoEstado({
      required bool ativo,
      required IconData iconeAtivo,
      required IconData iconeInativo,
      required Color cor,
      required String rotulo,
      required VoidCallback onPressed,
    }) {
      return Semantics(
        button: true,
        selected: ativo,
        label: rotulo,
        child: IconButton(
          tooltip: rotulo,
          onPressed: onPressed,
          constraints: const BoxConstraints.tightFor(width: 44, height: 44),
          padding: EdgeInsets.zero,
          icon: Icon(
            ativo ? iconeAtivo : iconeInativo,
            size: 26,
            color: ativo ? cor : ShemaColors.areia,
          ),
        ),
      );
    }

    return Semantics(
      button: true,
      label: item.titulo,
      child: ShemaCard(
        key: ValueKey('colecao-${registro.chave}'),
        cor: ShemaColors.superficieAlta,
        raio: 24,
        padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.capa != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  item.capa!,
                  width: 54,
                  height: 68,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => medalhao(),
                ),
              )
            else
              medalhao(),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.titulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      height: 1.2,
                      fontWeight: FontWeight.w900,
                      color: ShemaColors.marfim,
                    ),
                  ),
                  if (item.subtitulo.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      item.subtitulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: ShemaColors.areia,
                      ),
                    ),
                  ],
                  if (item.trecho.trim().isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      item.trecho.trim(),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        color: ShemaColors.marfim.withValues(alpha: .85),
                      ),
                    ),
                  ],
                  if (estados.isNotEmpty) ...[
                    const SizedBox(height: 7),
                    Text(
                      estados.join(' · '),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: ShemaColors.douradoClaro,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                botaoEstado(
                  ativo: registro.favorito,
                  iconeAtivo: Icons.bookmark,
                  iconeInativo: Icons.bookmark_border,
                  cor: ShemaColors.douradoClaro,
                  rotulo: registro.favorito ? textos.guardado : textos.guardar,
                  onPressed: aoAlternarFavorito,
                ),
                botaoEstado(
                  ativo: registro.lido,
                  iconeAtivo: Icons.check_circle,
                  iconeInativo: Icons.check_circle_outline,
                  cor: ShemaColors.oliva,
                  rotulo: registro.lido ? textos.jaLido : textos.marcarLido,
                  onPressed: aoAlternarLido,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
