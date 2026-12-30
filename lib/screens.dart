/// Telas do Dabar: home, capas, áreas, sala, ranking e álbum.
/// Regras da casa: uma decisão por tela, sem rolagem vertical, botão
/// principal embaixo, cards de vidro flutuante sem borda.
library;

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:confetti/confetti.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

import 'avatar.dart';
import 'avisos.dart';
import 'biblia.dart';
import 'barra_auxiliar.dart';
import 'biblia_marcacoes.dart';
import 'capela_secreta.dart';
import 'busca.dart';
import 'conteudo_carrosseis.dart';
import 'idioma.dart';
import 'comentarios_biblia.dart';
import 'escolha_leitura.dart';
import 'estudo_eucaristia.dart';
import 'fundo_pagina_inteira.dart';
import 'icones_principais.dart';
import 'icones_versiculo.dart';
import 'liturgia.dart';
import 'marca.dart';
import 'media.dart';
import 'models.dart';
import 'notificacoes.dart';
import 'oracoes.dart';
import 'preparacao_data.dart';
import 'screens_preparacao_data.dart';
import 'room.dart';
import 'santos_base.dart';
import 'santos_completos.dart';
import 'roteiro_arte.dart';
import 'sound.dart';
import 'store.dart';
import 'sugestoes.dart';
import 'tags_simetricas.dart';
import 'tempo_liturgico.dart';
import 'theme.dart';
import 'topo_arrastavel_gravidade.dart';
import 'voz_gravada_leitura.dart';
import 'voz_leitura.dart';

part 'screens_areas.dart';
part 'screens_preparacao.dart';
part 'screens_biblia.dart';
part 'screens_liturgia.dart';
part 'screens_oracoes.dart';
part 'screens_sala.dart';
part 'screens_progressao.dart';
part 'screens_santo_perfil.dart';
part 'screens_conteudo.dart';
part 'screens_busca.dart';
part 'screens_colecao.dart';
part 'screens_sugestoes.dart';
part 'screens_feed_social.dart';
part 'screens_estudo.dart';

/// Reconstrói a tela quando o idioma do app muda (abas que ficam
/// montadas atrás das Configurações).
class _ReageIdioma extends StatelessWidget {
  const _ReageIdioma({required this.builder});
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<IdiomaApp>(
    valueListenable: idiomaAtual,
    builder: (context, _, _) => builder(context),
  );
}

class AreaInfo {
  const AreaInfo({
    required this.id,
    required this.nome,
    required this.cor,
    required this.pastel,
    required this.icone,
    this.imagemCapa,
  });

  /// Ilustração da capa: estilo sereno dourado aprovado pelo Cainã
  /// (referência "Ó Raiz de Jessé"), símbolo central por área.
  String get imagem => imagemCapa ?? 'assets/capas/$id.webp';
  final String? imagemCapa;

  final String id;
  final String nome;
  final Color cor;
  final Color pastel;
  final IconData icone;
}

const areas = <AreaInfo>[
  AreaInfo(
    id: 'liturgia',
    nome: 'Liturgia',
    cor: ShemaColors.ceu,
    pastel: ShemaColors.pastelAzul,
    icone: Icons.menu_book,
    imagemCapa: 'assets/capas/album.webp',
  ),
  AreaInfo(
    id: 'mural',
    nome: 'Mural',
    cor: ShemaColors.tijolo,
    pastel: ShemaColors.pastelTijolo,
    icone: Icons.photo_library,
  ),
  AreaInfo(
    id: 'preparacao',
    nome: 'Preparação',
    cor: ShemaColors.oliva,
    pastel: ShemaColors.pastelOliva,
    icone: Icons.checklist,
  ),
  AreaInfo(
    id: 'festival',
    nome: 'Festival',
    cor: ShemaColors.vinho,
    pastel: ShemaColors.pastelVinho,
    icone: Icons.emoji_events,
  ),
  AreaInfo(
    id: 'desafio',
    nome: 'Desafio',
    cor: ShemaColors.terracota,
    pastel: ShemaColors.pastelTerracota,
    icone: Icons.camera_alt,
  ),
  AreaInfo(
    id: 'album',
    nome: 'Álbum',
    cor: ShemaColors.dourado,
    pastel: ShemaColors.pastelDourado,
    icone: Icons.auto_stories,
  ),
];

AreaInfo areaPorId(String id) => areas.firstWhere((a) => a.id == id);

/// Áreas fora por enquanto (decisão do Cainã, 2026-12-20): mural,
/// festival, desafio e álbum saem da navegação; o código fica para
/// voltarem quando ele pedir. Ranking saiu junto do rodapé. Orações
/// entrou em 2026-12-21, com terço guiado.
const areasVisiveis = <AreaInfo>[
  AreaInfo(
    id: 'liturgia',
    nome: 'Liturgia',
    cor: ShemaColors.ceu,
    pastel: ShemaColors.pastelAzul,
    icone: Icons.menu_book,
    imagemCapa: 'assets/capas/album.webp',
  ),
  AreaInfo(
    id: 'oracoes',
    nome: 'Orações',
    cor: ShemaColors.dourado,
    pastel: ShemaColors.pastelDourado,
    icone: Icons.auto_awesome,
  ),
];

/// Voltar da regra (Cainã, 2026-12-27): nada de seta no
/// topo — botão redondo flutuante à direita, logo acima da
/// barra inferior, mesmo formato do menu da esquerda. No
/// layout ocupa zero; aparece sobreposto na rota da frente.
Widget _voltarVidro(BuildContext context, Color cor) {
  return const BotaoVoltarSobreposto();
}

/// Capa de área em tela inteira, como capa de jogo: a ilustração cobre
/// tudo, o nome vem embaixo sobre o véu da noite. Tocou, entrou.
class CapaArea extends StatelessWidget {
  const CapaArea({super.key, required this.area, required this.aoEntrar});

  final AreaInfo area;
  final VoidCallback aoEntrar;

  @override
  Widget build(BuildContext context) {
    final deitado = MediaQuery.sizeOf(context).height < 520;
    return Scaffold(
      body: GestureDetector(
        onTap: () {
          ShemaSom.instancia.tocar('abrir_area');
          ShemaSom.instancia.vibrarLeve();
          aoEntrar();
        },
        child: IlustracaoTelaInteira(
          caminho: area.imagem,
          child: Padding(
            padding: EdgeInsets.fromLTRB(24, 8, 24, deitado ? 16 : 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: _voltarVidro(context, ShemaColors.douradoClaro),
                ),
                const Spacer(),
                Align(
                  alignment: deitado ? Alignment.centerLeft : Alignment.center,
                  child: MedallhaoArea(
                    icone: area.icone,
                    cor: area.cor,
                    tamanho: deitado ? 48 : 60,
                  ),
                ),
                SizedBox(height: deitado ? 8 : 14),
                Text(
                  nomeCapaAreaIdioma(area.id, area.nome),
                  textAlign: deitado ? TextAlign.left : TextAlign.center,
                  style: estiloTitulo(
                    deitado ? 40 : 50,
                    cor: ShemaColors.douradoClaro,
                  ),
                ),
                SizedBox(height: deitado ? 12 : 20),
                Align(
                  alignment: deitado ? Alignment.centerLeft : Alignment.center,
                  child: Selo(texto: textos.entrar, icone: Icons.touch_app),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tempo ou data litúrgica com ilustração própria em tela inteira.
/// Compatibilidade: o conteúdo vem de [decoracaoDoDia].
class TempoLiturgico {
  const TempoLiturgico({required this.nome, required this.imagem});

  final String nome;
  final String imagem;
}

/// O tempo de hoje. Sempre há um: no Tempo Comum, verde de crescimento.
TempoLiturgico tempoLiturgico([DateTime? agora]) {
  final d = decoracaoDoDia(agora);
  return TempoLiturgico(
    nome:
        d.liturgia.grau == 'Solenidade' ||
            d.liturgia.grau == 'Festa' ||
            d.liturgia.grau == 'Comemoração' ||
            d.liturgia.titulo.contains('Natal do Senhor') ||
            d.liturgia.titulo.contains('Páscoa') ||
            d.liturgia.titulo.contains('Pentecostes') ||
            d.liturgia.titulo.contains('Epifania')
        ? d.liturgia.titulo
        : d.nomeTempo,
    imagem: d.imagem,
  );
}

/// Ilustração da abertura e do tempo, em tela inteira.
String capaDoTempo([DateTime? agora]) => decoracaoDoDia(agora).imagem;

void _abrirAcaoTempo(
  BuildContext context,
  ShemaStore? store,
  DecoracaoTempo d,
) {
  if (store == null) {
    Navigator.of(context).maybePop();
    return;
  }
  final areaId = switch (d.acao) {
    AcaoTempo.foto => 'mural',
    AcaoTempo.preparacao => 'liturgia',
    AcaoTempo.canto => 'liturgia',
    AcaoTempo.intencao => 'liturgia',
    AcaoTempo.silencio => null,
  };
  if (areaId == null) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => TelaSilencio(decoracao: d)));
    return;
  }
  abrirArea(context, store, areaPorId(areaId));
}

String _rotuloAcao(AcaoTempo acao) => switch (acao) {
  AcaoTempo.intencao => textos.partilharIntencao,
  AcaoTempo.foto => textos.partilharFoto,
  AcaoTempo.preparacao => textos.liturgiaDoDia,
  AcaoTempo.canto => textos.liturgiaDoDia,
  AcaoTempo.silencio => textos.silencio,
};

IconData _iconeAcao(AcaoTempo acao) => switch (acao) {
  AcaoTempo.intencao => Icons.favorite,
  AcaoTempo.foto => Icons.photo_camera,
  AcaoTempo.preparacao => Icons.menu_book,
  AcaoTempo.canto => Icons.menu_book,
  AcaoTempo.silencio => Icons.nightlight,
};

/// Abertura do app em tela inteira: ilustração do tempo, cor do dia,
/// título curto e frase. Ao entrar, já se sabe a cor do tempo.
class AberturaShema extends StatelessWidget {
  const AberturaShema({
    super.key,
    required this.aoEntrar,
    this.agora,
    this.aguardando = false,
  });

  final VoidCallback aoEntrar;

  /// Enquanto a abertura confere tour/atualização, não entra:
  /// havendo atualização, ela ocupa a tela inteira antes de
  /// qualquer uso do app (Cainã, 2026-12-22).
  final bool aguardando;

  /// Só para teste e print; no app vale o relógio.
  final DateTime? agora;

  @override
  Widget build(BuildContext context) {
    final d = decoracaoDoDia(agora);
    final deitado = MediaQuery.sizeOf(context).height < 520;
    return TemaLiturgicoScope(
      paleta: d.paleta,
      child: Scaffold(
        body: GestureDetector(
          onTap: aguardando
              ? null
              : () {
                  ShemaSom.instancia.tocar('abrir_area');
                  ShemaSom.instancia.vibrarLeve();
                  aoEntrar();
                },
          child: Stack(
            fit: StackFit.expand,
            children: [
              IlustracaoTelaInteira(
                caminho: d.imagem,
                simbolo: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(38, 30, 38, deitado ? 24 : 44),
                  child: Column(
                    children: [
                      const Spacer(flex: 2),
                      ArteEntradaVld(tamanho: deitado ? 170 : 252),
                      const Spacer(flex: 3),
                      if (aguardando)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: d.paleta.acentoClaro,
                              ),
                            ),
                            SizedBox(width: 10),
                            Selo(
                              texto: textos.preparando,
                              cor: d.paleta.acento,
                            ),
                          ],
                        )
                      else
                        Selo(
                          texto: textos.entrar,
                          cor: d.paleta.acento,
                          icone: Icons.touch_app,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tela inteira do tempo/festa: ilustração, título, frase e uma ação.
class TempoScreen extends StatelessWidget {
  const TempoScreen({super.key, this.tempo, this.store, this.agora});

  final TempoLiturgico? tempo;
  final ShemaStore? store;
  final DateTime? agora;

  @override
  Widget build(BuildContext context) {
    final d = decoracaoDoDia(agora);
    final deitado = MediaQuery.sizeOf(context).height < 520;
    return TemaLiturgicoScope(
      paleta: d.paleta,
      child: Scaffold(
        body: IlustracaoTelaInteira(
          caminho: d.imagem,
          child: Padding(
            padding: EdgeInsets.fromLTRB(24, 8, 24, deitado ? 14 : 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _voltarVidro(context, d.paleta.acentoClaro),
                    const Spacer(),
                    Selo(
                      texto:
                          '${nomeTempoIdioma(d.nomeTempo)} · ${nomeCorLiturgica(d.nomeCor)}',
                      cor: d.paleta.acento,
                      icone: Icons.circle,
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  d.ehFesta
                      ? tituloLiturgiaIdioma(d.liturgia.titulo)
                      : textoTempoIdioma(d.tituloCurto),
                  textAlign: TextAlign.center,
                  style: estiloTitulo(
                    deitado ? 32 : 42,
                    cor: d.paleta.acentoClaro,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  textoTempoIdioma(d.frase),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: ShemaColors.marfim,
                  ),
                ),
                if (d.temSanto && d.liturgia.santo != d.liturgia.titulo) ...[
                  const SizedBox(height: 14),
                  Align(
                    child: GestureDetector(
                      onTap: store == null
                          ? null
                          : () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    SantoScreen(store: store!, decoracao: d),
                              ),
                            ),
                      child: Selo(
                        texto: d.liturgia.santo,
                        cor: d.paleta.acento,
                        icone: Icons.wb_sunny,
                      ),
                    ),
                  ),
                ],
                SizedBox(height: deitado ? 14 : 24),
                BotaoPrincipal(
                  texto: _rotuloAcao(d.acao),
                  icone: _iconeAcao(d.acao),
                  cor: d.paleta.acento,
                  onPressed: () => _abrirAcaoTempo(context, store, d),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Dia de santo: ilustração inteira, nome, frase e partilha.
class SantoScreen extends StatelessWidget {
  const SantoScreen({super.key, required this.store, required this.decoracao});

  final ShemaStore store;
  final DecoracaoTempo decoracao;

  @override
  Widget build(BuildContext context) {
    final d = decoracao;
    final deitado = MediaQuery.sizeOf(context).height < 520;
    // Santo do dia com a pintura do próprio santo como fundo da
    // tela, fundindo na textura impasto — nunca o logo no lugar
    // dele (Cainã, 2026-12-27).
    final info =
        santoInfoPorNome(d.liturgia.santo) ?? santoInfoPorData(d.liturgia.data);
    final completo = info == null ? null : santoCompletoPorNome(info.nome);
    final imagem = (completo?.imagem.isNotEmpty ?? false)
        ? completo!.imagem
        : info?.imagem ?? '';
    return TemaLiturgicoScope(
      paleta: d.paleta,
      child: Scaffold(
        body: FundoShema(
          // Pintura até o topo físico, sem faixa de textura
          // nem corte reto abaixo da barra de status.
          seguroTopo: false,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (imagem.isNotEmpty)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: MediaQuery.sizeOf(context).height * .62,
                  child: ShaderMask(
                    shaderCallback: (retangulo) => const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.black, Colors.black, Colors.transparent],
                      stops: [0, .72, 1],
                    ).createShader(retangulo),
                    blendMode: BlendMode.dstIn,
                    child: _ImagemSanto(
                      imagem,
                      width: MediaQuery.sizeOf(context).width,
                      height: MediaQuery.sizeOf(context).height * .62,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                )
              else
                Align(
                  alignment: const Alignment(0, -.60),
                  child: SimboloShema(tamanho: 165, corSol: d.paleta.acento),
                ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  24,
                  8 + MediaQuery.paddingOf(context).top,
                  24,
                  (deitado ? 14 : 28) + MediaQuery.paddingOf(context).bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _voltarVidro(context, d.paleta.acentoClaro),
                    ),
                    const Spacer(),
                    Text(
                      d.liturgia.santo,
                      textAlign: TextAlign.center,
                      style: estiloTitulo(deitado ? 30 : 40),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      textoTempoIdioma(fraseDoSanto(d.liturgia)),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: ShemaColors.marfim,
                      ),
                    ),
                    SizedBox(height: deitado ? 14 : 24),
                    BotaoPrincipal(
                      texto: textos.historiaSanto,
                      icone: Icons.auto_stories,
                      altura: 58,
                      cor: d.paleta.acento,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => HistoriaSantoScreen(decoracao: d),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Silêncio do tempo: ilustração inteira e nada mais.
class TelaSilencio extends StatelessWidget {
  const TelaSilencio({super.key, required this.decoracao});

  final DecoracaoTempo decoracao;

  @override
  Widget build(BuildContext context) {
    final d = decoracao;
    return TemaLiturgicoScope(
      paleta: d.paleta,
      child: Scaffold(
        body: GestureDetector(
          onTap: () => Navigator.of(context).maybePop(),
          child: IlustracaoTelaInteira(
            caminho: d.imagem,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
              child: Column(
                children: [
                  const Spacer(),
                  Text(
                    textoTempoIdioma(d.tituloCurto),
                    textAlign: TextAlign.center,
                    style: estiloTitulo(36, cor: d.paleta.acentoClaro),
                  ),
                  SizedBox(height: 24),
                  Selo(
                    texto: textos.voltar,
                    cor: d.paleta.acento,
                    icone: Icons.touch_app,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Abre uma área: capa em tela inteira, tocou entrou. Sem guia.
void abrirArea(
  BuildContext context,
  ShemaStore store,
  AreaInfo area, {
  SalaSessao? sessao,
}) {
  final navegador = Navigator.of(context);
  navegador.push(
    MaterialPageRoute<void>(
      builder: (_) => CapaArea(
        area: area,
        aoEntrar: () {
          store.perfil.areasVisitadas = {
            ...store.perfil.areasVisitadas,
            area.id,
          };
          store.atualizar();
          navegador.pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => telaDaArea(store, area, sessao: sessao),
            ),
          );
        },
      ),
    ),
  );
}

Widget telaDaArea(ShemaStore store, AreaInfo area, {SalaSessao? sessao}) {
  return switch (area.id) {
    'liturgia' => LiturgiaScreen(store: store, sessao: sessao),
    'mural' => MuralScreen(store: store, sessao: sessao),
    'preparacao' => LiturgiaScreen(store: store, sessao: sessao),
    'festival' => CompeticaoScreen(
      store: store,
      sessao: sessao,
      tipo: 'festival',
    ),
    'desafio' => CompeticaoScreen(
      store: store,
      sessao: sessao,
      tipo: 'desafio',
    ),
    _ => AlbumScreen(store: store),
  };
}

// ---------------------------------------------------------------------------
// Casca principal (revisão do Cainã, 2026-12-20): a página inicial é a
// Liturgia Diária — não existe página "Início". Páginas principais:
// Liturgia, Orações e Bíblia, com gesto lateral
// página. No topo não há barra: cada elemento flutua por si só (avatar,
// logo, cor do tempo, sala, som). Embaixo, barra fina só com os ícones
// exclusivos das páginas.
// ---------------------------------------------------------------------------

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store, this.agora});
  final ShemaStore store;

  /// Só para teste e print; no app vale o relógio.
  final DateTime? agora;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _controlador = PageController();

  /// Página atual só para acender o ícone da barra inferior. Como
  /// notificador separado, trocar de página reconstrói só a barra —
  /// não a casca inteira no meio do gesto.
  final _pagina = ValueNotifier<int>(0);

  /// Páginas principais criadas uma vez só. Reusar a mesma instância
  /// faz o Flutter pular a reconstrução da página inteira quando a
  /// casca reconstrói (troca de página, aviso da store): antes, cada
  /// `setState` da casca reconstruía todas as páginas vivas (milhares
  /// de elementos) no meio da animação. Cada página ouve a store por
  /// conta própria onde precisa ou é conteúdo fixo
  /// (Liturgia do dia, Bíblia); paleta e insets
  /// continuam chegando pelos widgets herdados.
  late List<Widget> _paginas = _criarPaginas();

  // Feed é a página inicial (Cainã, 2026-12-28): rede
  // social de verdade; Liturgia vem logo depois.
  List<Widget> _criarPaginas() => [
    ConteudoScreen(store: widget.store),
    LiturgiaScreen(store: widget.store, data: widget.agora),
    EstudoScreen(store: widget.store),
    OracoesScreen(store: widget.store, agora: widget.agora),
    BibliaScreen(store: widget.store),
  ];

  /// Quantas páginas vizinhas ficam pré-construídas (em larguras de
  /// tela). Começa em 1 — a vizinha já nasce pronta e o primeiro
  /// gesto não constrói página no meio da animação — e cresce até
  /// cobrir as cinco durante o repouso, uma por vez, para nenhuma
  /// troca de página pagar construção+layout+pintura da página nova
  /// (era o travamento relatado: picos de 120–300ms no harness).
  double _cachePaginas = 1;
  int _quadrosRepouso = 0;

  @override
  void initState() {
    super.initState();
    cabecalhoPaginaVisivel.value = true;
    // A Bíblia (1,4 MB comprimidos) é lida e interpretada uma vez;
    // adiantar aqui tira esse custo da primeira entrada na página.
    unawaited(Biblia.carregar().then((_) {}, onError: (_) {}));
    WidgetsBinding.instance.addPostFrameCallback(_expandirCache);
  }

  void _expandirCache(Duration _) {
    if (!mounted || _cachePaginas >= 4) return;
    // O avatar animado mantém os quadros fluindo; contar quadros em
    // vez de usar Timer evita relógio pendurado e espaça a
    // construção de cada página vizinha por ~0,7s de repouso.
    if (++_quadrosRepouso >= 45) {
      _quadrosRepouso = 0;
      setState(() => _cachePaginas += 1);
    }
    WidgetsBinding.instance.addPostFrameCallback(_expandirCache);
  }

  @override
  void didUpdateWidget(HomeScreen old) {
    super.didUpdateWidget(old);
    if (old.store != widget.store || old.agora != widget.agora) {
      _paginas = _criarPaginas();
    }
  }

  static const _itens = <(String, IconePrincipal, Color)>[
    ('Conteúdo', IconePrincipal.conteudo, ShemaColors.vinho),
    ('Liturgia', IconePrincipal.liturgia, ShemaColors.ceu),
    ('Estudo', IconePrincipal.estudo, ShemaColors.douradoClaro),
    ('Orações', IconePrincipal.oracoes, ShemaColors.dourado),
    ('Bíblia', IconePrincipal.biblia, ShemaColors.terracota),
  ];

  @override
  void dispose() {
    _controlador.dispose();
    _pagina.dispose();
    super.dispose();
  }

  bool _pelaBarra = false;

  void _irPara(int pagina) {
    ShemaSom.instancia.tocar('abrir_area');
    ShemaSom.instancia.vibrarLeve();
    // A animação atravessa páginas intermediárias: o som já
    // tocou uma vez aqui, não repete a cada página passada.
    _pelaBarra = true;
    _controlador
        .animateToPage(
          pagina,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
        )
        .whenComplete(() => _pelaBarra = false);
  }

  /// Elemento flutuante do topo: vidro desfocado tingido pela cor
  /// do tempo, flutuando sobre sombra macia, sem borda.
  Widget _flutuante({
    required Widget child,
    VoidCallback? onTap,
    String? rotulo,
  }) {
    final caixa = Vidro(
      // Barra flutuante azul de tinta impasto (Cainã, 2026-12-27).
      cor: ShemaColors.azulBarra,
      raio: BorderRadius.circular(999),
      padding: const EdgeInsets.all(5),
      elevacao: .8,
      // Flutua sobre as páginas que deslizam por trás: desfoque real.
      desfoque: 10,
      child: child,
    );
    if (onTap == null) return caixa;
    return Semantics(
      button: true,
      label: rotulo,
      child: GestureDetector(onTap: onTap, child: caixa),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final decoracao = decoracaoDoDia(widget.agora);
        final paleta = decoracao.paleta;
        final deitado = MediaQuery.sizeOf(context).height < 520;
        // Respiro via SafeArea das páginas: o fundo vetorial pinta a
        // tela inteira e os elementos flutuam sobre ele, sem faixa.
        // Somar os insets reais do aparelho: substituir o padding do
        // MediaQuery apagava a barra de navegação do Android.
        // Embaixo, decisão do Cainã (2026-12-21): a barra inferior é
        // flutuante e translúcida, então o conteúdo das páginas —
        // lista de livros da Bíblia — passa por baixo
        // dela; cada página reserva folgaBarraInferior dentro da
        // própria lista/coluna para o último item parar acima dela.
        final inset = MediaQuery.paddingOf(context);
        final respiro = EdgeInsets.only(
          top: inset.top + (deitado ? 48 : 58),
          bottom: inset.bottom,
          left: inset.left,
          right: inset.right,
        );
        final tamanhoTopo = deitado ? 36.0 : 42.0;
        return TemaLiturgicoScope(
          paleta: paleta,
          child: Scaffold(
            body: Stack(
              fit: StackFit.expand,
              children: [
                // Sem fundo próprio aqui: o impasto único da raiz
                // rola junto na vertical e fica fixo no gesto
                // lateral; abrir perfil/configurações troca só
                // os elementos, sem piscada de fundo.
                MediaQuery(
                  data: MediaQuery.of(context).copyWith(padding: respiro),
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      scaffoldBackgroundColor: Colors.transparent,
                      splashFactory: InkRipple.splashFactory,
                    ),
                    child: FundoFixoScope(
                      child: PageView(
                        controller: _controlador,
                        onPageChanged: (p) {
                          // Arrastar para o lado também faz o som
                          // da troca de página, não só a barra.
                          if (!_pelaBarra) {
                            ShemaSom.instancia.tocar('abrir_area');
                          }
                          _pagina.value = p;
                          // Página nova nasce com o cabeçalho à vista.
                          cabecalhoPaginaVisivel.value = true;
                        },
                        // Vizinhas pré-construídas: o gesto só desliza
                        // camadas prontas, sem construir página no meio.
                        allowImplicitScrolling: true,
                        scrollCacheExtent: ScrollCacheExtent.viewport(
                          _cachePaginas,
                        ),
                        children: _paginas,
                      ),
                    ),
                  ),
                ),
                // Topo arrastável (Cainã, 2026-12-28): perfil,
                // logo e configurações arrastam como o voltar;
                // segurar abre configuração do elemento e o
                // modo gravidade, com a barra inferior de chão.
                Positioned.fill(
                  child: SafeArea(
                    bottom: false,
                    child: TopoArrastavelGravidade(
                      chaoY:
                          MediaQuery.sizeOf(context).height -
                          inset.top -
                          inset.bottom -
                          80,
                      topoY: 8,
                      elementos: [
                        ElementoTopo(
                          id: 'perfil',
                          rotulo: textos.meuPerfil,
                          tamanho: Size(tamanhoTopo, tamanhoTopo),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => PerfilScreen(store: store),
                            ),
                          ),
                          child: _flutuante(
                            child: AvatarJogador(
                              estilo: store.perfil.estilo,
                              tamanho: tamanhoTopo - 10,
                              animado: true,
                            ),
                          ),
                        ),
                        ElementoTopo(
                          id: 'logo',
                          rotulo: 'Verbum Logos Dabar',
                          tamanho: Size(tamanhoTopo * 2.1, tamanhoTopo),
                          child: _flutuante(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: MarcaLogoHorizontal(
                                  altura: tamanhoTopo - 14,
                                  corSol: paleta.acento,
                                ),
                              ),
                            ),
                          ),
                        ),
                        ElementoTopo(
                          id: 'configuracoes',
                          rotulo: textos.configuracoes,
                          tamanho: Size(tamanhoTopo, tamanhoTopo),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ConfiguracoesScreen(
                                store: store,
                                agora: widget.agora,
                              ),
                            ),
                          ),
                          child: _flutuante(
                            child: SizedBox(
                              width: tamanhoTopo - 10,
                              height: tamanhoTopo - 10,
                              child: Icon(
                                Icons.settings,
                                size: tamanhoTopo - 22,
                                color: ShemaColors.dourado,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Barra inferior fina, só ícones exclusivos,
                // sempre visível, um pouco mais para cima:
                // confortável para o dedo sem encostar na
                // borda (decisão do Cainã).
                Positioned(
                  bottom: 0,
                  left: 14,
                  right: 14,
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 38),
                      child: Vidro(
                        // Barra inferior azul de tinta impasto.
                        cor: ShemaColors.azulBarra,
                        raio: BorderRadius.circular(999),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        elevacao: 1.1,
                        // Barra flutua sobre as páginas: desfoque real.
                        desfoque: 10,
                        child: ValueListenableBuilder<IdiomaApp>(
                          valueListenable: idiomaAtual,
                          builder: (context, _, _) =>
                              ValueListenableBuilder<int>(
                                valueListenable: _pagina,
                                builder: (context, pagina, _) => Row(
                                  children: [
                                    for (var i = 0; i < _itens.length; i++)
                                      Expanded(
                                        child: _ItemMenuPrincipal(
                                          rotulo: [
                                            textos.navConteudo,
                                            textos.navLiturgia,
                                            textos.navEstudo,
                                            textos.navOracoes,
                                            textos.navBiblia,
                                          ][i],
                                          icone: _itens[i].$2,
                                          cor: _itens[i].$3,
                                          selecionado: pagina == i,
                                          onTap: () => _irPara(i),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ItemMenuPrincipal extends StatelessWidget {
  const _ItemMenuPrincipal({
    required this.rotulo,
    required this.icone,
    required this.cor,
    required this.selecionado,
    required this.onTap,
  });

  final String rotulo;
  final IconePrincipal icone;
  final Color cor;
  final bool selecionado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selecionado,
      label: rotulo,
      child: Tooltip(
        message: rotulo,
        child: InkWell(
          onTap: onTap,
          // Item de menu impasto: sem splash (e sem o shader
          // ink sparkle, que não carrega em teste/CI).
          splashFactory: NoSplash.splashFactory,
          borderRadius: BorderRadius.circular(999),
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
              decoration: BoxDecoration(
                // Selecionado amarelo de tinta impasto, como a
                // barra azul (Cainã, 2026-12-27).
                image: selecionado
                    ? DecorationImage(
                        image: const AssetImage(
                          'assets/capas/impasto-clara-1.webp',
                        ),
                        fit: BoxFit.cover,
                        colorFilter: filtroTintaForte(ShemaColors.dourado),
                      )
                    : null,
                borderRadius: BorderRadius.circular(999),
                boxShadow: selecionado
                    ? [
                        BoxShadow(
                          color: ShemaColors.dourado.withValues(alpha: .65),
                          offset: const Offset(0, 3),
                          blurRadius: 14,
                          spreadRadius: 1,
                        ),
                      ]
                    : const [],
              ),
              child: IconePrincipalDesenho(
                icone: icone,
                cor: selecionado ? ShemaColors.tinta : cor,
                tamanho: 24,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Perfil e editor de personagem
// ---------------------------------------------------------------------------

/// Configurações simples, sem letrinha miúda: som, sala com a
/// turma e tempo litúrgico — que saíram do topo (Cainã,
/// 2026-12-21: no topo só perfil, logo e configurações).
class ConfiguracoesScreen extends StatelessWidget {
  const ConfiguracoesScreen({super.key, required this.store, this.agora});
  final ShemaStore store;
  final DateTime? agora;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final som = store.perfil.somLigado;
        return Scaffold(
          body: FundoShema(
            child: ValueListenableBuilder<IdiomaApp>(
              valueListenable: idiomaAtual,
              builder: (context, idioma, _) => SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Cabecalho(titulo: textos.configuracoes),
                    const SizedBox(height: 18),
                    // Idioma do app (Cainã, 2026-12-27):
                    // Português ou Español, guardado no aparelho.
                    Row(
                      children: [
                        Expanded(
                          child: BotaoPrincipal(
                            texto: 'Português',
                            icone: idioma == IdiomaApp.portugues
                                ? Icons.check
                                : Icons.language,
                            cor: ShemaColors.oliva,
                            selecionado: idioma == IdiomaApp.portugues,
                            onPressed: () => definirIdioma(IdiomaApp.portugues),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: BotaoPrincipal(
                            texto: 'Español',
                            icone: idioma == IdiomaApp.espanol
                                ? Icons.check
                                : Icons.language,
                            cor: ShemaColors.tijolo,
                            selecionado: idioma == IdiomaApp.espanol,
                            onPressed: () => definirIdioma(IdiomaApp.espanol),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    BotaoPrincipal(
                      texto: textos.buscar,
                      icone: Icons.search,
                      cor: ShemaColors.azul,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => BuscaScreen(store: store),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),
                    BotaoPrincipal(
                      texto: som ? textos.somLigado : textos.somDesligado,
                      icone: som ? Icons.volume_up : Icons.volume_off,
                      cor: ShemaColors.dourado,
                      onPressed: () {
                        store.perfil.somLigado = !som;
                        ShemaSom.instancia.ligado = store.perfil.somLigado;
                        if (store.perfil.somLigado) {
                          ShemaSom.instancia.trilhaHome();
                        } else {
                          ShemaSom.instancia.pararTrilha();
                        }
                        store.atualizar();
                      },
                    ),
                    SizedBox(height: 12),
                    BotaoPrincipal(
                      texto: textos.notificacoes,
                      icone: Icons.notifications_active,
                      cor: ShemaColors.ceu,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (contexto) => NotificacoesScreen(
                            aoAbrirOracao: (id) => Navigator.of(contexto).push(
                              MaterialPageRoute<void>(
                                builder: (_) => OracaoScreen(
                                  store: store,
                                  oracao: oracaoPorId(id),
                                ),
                              ),
                            ),
                            aoAbrirLiturgia: () => Navigator.of(contexto).push(
                              MaterialPageRoute<void>(
                                builder: (_) => LiturgiaScreen(store: store),
                              ),
                            ),
                            aoAbrirTerco: () => Navigator.of(contexto).push(
                              MaterialPageRoute<void>(
                                builder: (_) => TercoInicioScreen(store: store),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),
                    BotaoPrincipal(
                      texto: textos.criarSala,
                      icone: Icons.qr_code_2,
                      cor: ShemaColors.vinho,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => CriarSalaScreen(store: store),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),
                    BotaoPrincipal(
                      texto: textos.entrarComQr,
                      icone: Icons.qr_code_scanner,
                      cor: ShemaColors.azul,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => EntrarSalaScreen(store: store),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),
                    BotaoPrincipal(
                      texto: textos.tempoLiturgico,
                      icone: Icons.circle,
                      cor: ShemaColors.oliva,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              TempoScreen(store: store, agora: agora),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),
                    BotaoPrincipal(
                      texto: textos.sugestoesErros,
                      icone: Icons.rate_review,
                      cor: ShemaColors.vinho,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => SugestoesScreen(store: store),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),
                    BotaoPrincipal(
                      texto: textos.creditos,
                      icone: Icons.info,
                      cor: ShemaColors.terracota,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const CreditosVldScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key, required this.store});
  final ShemaStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      // Idioma junto: os rótulos novos (Minha coleção) acompanham
      // a troca PT/ES feita nas Configurações.
      listenable: Listenable.merge([store, idiomaAtual]),
      builder: (context, _) {
        final perfil = store.perfil;
        final tamanho = MediaQuery.sizeOf(context);
        final baixa = tamanho.height < 520;
        final deitado = tamanho.width > tamanho.height;

        Widget botoes() => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Minha coleção primeiro: é o que a pessoa guardou
            // (favoritos e lidos), antes do avatar.
            BotaoPrincipal(
              texto: textos.minhaColecao,
              icone: Icons.bookmark,
              cor: ShemaColors.dourado,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => MinhaColecaoScreen(store: store),
                ),
              ),
            ),
            SizedBox(height: 10),
            BotaoPrincipal(
              texto: textos.meuAvatar,
              icone: Icons.face,
              cor: ShemaColors.azul,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => EditorPersonagemScreen(store: store),
                ),
              ),
            ),
            SizedBox(height: 10),
            BotaoPrincipal(
              texto: textos.vozesLeitura,
              icone: Icons.record_voice_over,
              cor: ShemaColors.vinho,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => VozesScreen(store: store),
                ),
              ),
            ),
            SizedBox(height: 10),
            BotaoPrincipal(
              texto: textos.creditos,
              icone: Icons.info,
              cor: ShemaColors.azul,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CreditosVldScreen(),
                ),
              ),
            ),
          ],
        );

        Widget identidade() => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AvatarJogador(
              estilo: perfil.estilo,
              tamanho: baixa ? 92 : 150,
              animado: true,
            ),
            SizedBox(height: baixa ? 6 : 12),
            Text(
              perfil.nome.isEmpty ? textos.semNomeAinda : perfil.nome,
              style: estiloTitulo(baixa ? 24 : 28),
            ),
            Text(
              tituloPerfilIdioma(perfil.titulo),
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: baixa ? 6 : 14),
            Selo(
              texto: textos.pontosN(perfil.pontos),
              cor: ShemaColors.pastelOliva,
              icone: Icons.star,
            ),
            SizedBox(height: baixa ? 5 : 10),
            Text(textos.diasSeguidosN(perfil.sequenciaDias)),
          ],
        );

        return Scaffold(
          body: FundoShema(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, baixa ? 14 : 24),
              child: Column(
                children: [
                  Cabecalho(titulo: textos.meuPerfil),
                  Expanded(
                    child: deitado
                        ? Row(
                            children: [
                              Expanded(child: Center(child: identidade())),
                              const SizedBox(width: 24),
                              Expanded(child: Center(child: botoes())),
                            ],
                          )
                        : Column(
                            children: [identidade(), const Spacer(), botoes()],
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Créditos do app público VLD, no mesmo desenho de sempre
/// (cards bege impasto, título em lettering pintada — a arte
/// de "Créditos" serve nos dois idiomas), mas só com o que
/// existe neste app: Bíblia, Liturgia, imagens, comentários e
/// sons. A seção da área que o app público não tem saiu nos
/// dois idiomas, PT e ES (regra do Cainã, 2026-12-28: página
/// em espanhol idêntica à em português, mudando só o idioma;
/// exceção única, essa seção não pode ser citada em nenhum
/// idioma). Fica aqui porque screens_biblia.dart, onde mora a
/// tela antiga, não é tocado nesta cópia.
class CreditosVldScreen extends StatelessWidget {
  const CreditosVldScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final baixa = MediaQuery.sizeOf(context).height < 520;
    return ValueListenableBuilder<IdiomaApp>(
      valueListenable: idiomaAtual,
      builder: (context, idioma, _) {
        final es = idioma == IdiomaApp.espanol;
        final itens = <(String, String)>[
          (textos.creditosBibliaTitulo, textos.creditosBiblia),
          (textos.creditosLiturgiaTitulo, textos.creditosLiturgia),
          (textos.creditosImagensTitulo, textos.creditosImagens),
          (
            textos.creditosComentariosTitulo,
            // Sem a frase final dos textos antigos: ela citava
            // a área que não existe no app público.
            es
                ? 'Comentarios de los versículos: redacción de Dabar, '
                      'en la tradición de la Iglesia.'
                : 'Comentários dos versículos: redação do Dabar, '
                      'na tradição da Igreja.',
          ),
          (textos.creditosSonsTitulo, textos.creditosSons),
        ];
        return Scaffold(
          body: FundoShema(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, baixa ? 10 : 18),
              child: Column(
                children: [
                  Cabecalho(
                    titulo: textos.creditos,
                    centro: _TituloTinta(
                      textos.creditos,
                      tamanho: 24,
                      largura: 170,
                    ),
                  ),
                  Expanded(
                    child: ListaCardsAjustada(
                      colunasLargas: 3,
                      children: [
                        for (final (titulo, texto) in itens)
                          ShemaCard(
                            padding: EdgeInsets.all(baixa ? 10 : 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  titulo,
                                  style: estiloTitulo(
                                    baixa ? 15 : 17,
                                    cor: ShemaColors.douradoClaro,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  texto,
                                  style: TextStyle(
                                    fontSize: baixa ? 12 : 13.5,
                                    height: baixa ? 1.14 : 1.22,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class EditorPersonagemScreen extends StatefulWidget {
  const EditorPersonagemScreen({super.key, required this.store});
  final ShemaStore store;

  @override
  State<EditorPersonagemScreen> createState() => _EditorPersonagemScreenState();
}

class _EditorPersonagemScreenState extends State<EditorPersonagemScreen> {
  late EstiloAvatar _estilo = widget.store.perfil.estilo;
  late final TextEditingController _nome = TextEditingController(
    text: widget.store.perfil.nome,
  );
  int _aba = 0;
  final List<EstiloAvatar> _historico = [];

  // 'Fundo' é o fundo real da imagem (a folha dourada atrás do
  // personagem, agora em várias cores); o antigo 'fundo' — a
  // faixa em degradê ao redor do retrato — virou 'Resplendor'
  // (pedido do Cainã, 2026-12-23).
  List<String> get _abas => [
    textos.avatar,
    textos.cor,
    textos.acessorio,
    textos.moldura,
    textos.formato,
    textos.fundo,
    textos.resplendor,
  ];

  void _mudar(EstiloAvatar novo) {
    setState(() {
      _historico.add(_estilo);
      if (_historico.length > 30) _historico.removeAt(0);
      _estilo = novo;
    });
    ShemaSom.instancia.tocar('confirmar');
  }

  void _aleatorizar() {
    final rnd = math.Random();
    _mudar(
      EstiloAvatar(
        personagem: personagensAvatar[rnd.nextInt(personagensAvatar.length)].$1,
        cor: rnd.nextInt(coresAvatar.length),
        acessorio: acessoriosAvatar[rnd.nextInt(acessoriosAvatar.length)].$1,
        expressao: expressoesAvatar[rnd.nextInt(expressoesAvatar.length)].$1,
        moldura: moldurasAvatar[rnd.nextInt(moldurasAvatar.length)].$1,
        pele: rnd.nextInt(tonsPele.length),
        cabelo: rnd.nextInt(coresCabelo.length),
        roupa: rnd.nextInt(coresRoupa.length),
        formato: formatosAvatar[rnd.nextInt(formatosAvatar.length)].$1,
        resplendor:
            resplendoresAvatar[rnd.nextInt(resplendoresAvatar.length)].$1,
        fundoImagem:
            fundosImagemAvatar[rnd.nextInt(fundosImagemAvatar.length)].$1,
      ),
    );
  }

  /// Grade de opções com célula de altura confortável e fixa:
  /// quem rola é a página (pedido do Cainã, 2026-12-23 — os
  /// avatares estavam espremidos para caber tudo sem rolagem).
  /// Nada aqui encolhe para caber: o excedente vira rolagem.
  Widget _gradeOpcoes<T>(
    List<T> opcoes,
    bool Function(T) selecionado,
    void Function(T) aoTocar,
    Widget Function(T) conteudo, {
    required double alturaCelula,
  }) {
    return LayoutBuilder(
      builder: (context, limites) {
        final colunas = limites.maxWidth >= 700
            ? 8
            : limites.maxWidth >= 520
            ? 6
            : 4;
        const espaco = 10.0;
        final larguraCelula =
            (limites.maxWidth - espaco * (colunas - 1)) / colunas;
        return GridView.count(
          crossAxisCount: colunas,
          childAspectRatio: larguraCelula / alturaCelula,
          mainAxisSpacing: espaco,
          crossAxisSpacing: espaco,
          shrinkWrap: true,
          primary: false,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final opcao in opcoes)
              ShemaCard(
                cor: selecionado(opcao)
                    ? Color.lerp(
                        ShemaColors.pastelDourado,
                        ShemaColors.dourado,
                        .38,
                      )!
                    : ShemaColors.superficie,
                padding: const EdgeInsets.all(6),
                onTap: () => aoTocar(opcao),
                child: Center(child: conteudo(opcao)),
              ),
          ],
        );
      },
    );
  }

  /// Opção com retrato e nome embaixo, no tamanho de verdade.
  Widget _opcaoComNome(EstiloAvatar estilo, String nome, double tamanho) =>
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AvatarJogador(estilo: estilo, tamanho: tamanho),
          const SizedBox(height: 4),
          Text(
            nome,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              height: 1,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      );

  Widget _conteudoAba() {
    switch (_aba) {
      case 0:
        return _gradeOpcoes(
          personagensAvatar,
          (p) => p.$1 == _estilo.personagem,
          (p) => _mudar(_estilo.copyWith(personagem: p.$1)),
          (p) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AvatarJogador(
                estilo: _estilo.copyWith(personagem: p.$1, acessorio: 'nenhum'),
                tamanho: 74,
                animado: p.$1 == _estilo.personagem,
              ),
              const SizedBox(height: 4),
              Text(
                nomeOpcaoAvatar(p.$2),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          alturaCelula: 116,
        );
      case 1:
        return _gradeOpcoes(
          List.generate(coresAvatar.length, (i) => i),
          (i) => i == _estilo.cor,
          (i) => _mudar(_estilo.copyWith(cor: i)),
          (i) => AvatarJogador(estilo: _estilo.copyWith(cor: i), tamanho: 78),
          alturaCelula: 98,
        );
      case 2:
        return _gradeOpcoes(
          acessoriosAvatar,
          (a) => a.$1 == _estilo.acessorio,
          (a) => _mudar(_estilo.copyWith(acessorio: a.$1)),
          (a) => _opcaoComNome(
            _estilo.copyWith(acessorio: a.$1),
            nomeOpcaoAvatar(a.$2),
            66,
          ),
          alturaCelula: 108,
        );
      case 3:
        return _gradeOpcoes(
          moldurasAvatar,
          (m) => m.$1 == _estilo.moldura,
          (m) => _mudar(_estilo.copyWith(moldura: m.$1)),
          (m) => _opcaoComNome(
            _estilo.copyWith(moldura: m.$1),
            nomeOpcaoAvatar(m.$2),
            66,
          ),
          alturaCelula: 108,
        );
      case 4:
        return _gradeOpcoes(
          formatosAvatar,
          (f) => f.$1 == _estilo.formato,
          (f) => _mudar(_estilo.copyWith(formato: f.$1)),
          (f) => _opcaoComNome(
            _estilo.copyWith(formato: f.$1),
            nomeOpcaoAvatar(f.$2),
            66,
          ),
          alturaCelula: 108,
        );
      case 5:
        return _gradeOpcoes(
          fundosImagemAvatar,
          (f) => f.$1 == _estilo.fundoImagem,
          (f) => _mudar(_estilo.copyWith(fundoImagem: f.$1)),
          (f) => _opcaoComNome(
            _estilo.copyWith(fundoImagem: f.$1),
            nomeOpcaoAvatar(f.$2),
            66,
          ),
          alturaCelula: 108,
        );
      case 6:
        return _gradeOpcoes(
          resplendoresAvatar,
          (f) => f.$1 == _estilo.resplendor,
          (f) => _mudar(_estilo.copyWith(resplendor: f.$1)),
          (f) => _opcaoComNome(
            _estilo.copyWith(resplendor: f.$1),
            nomeOpcaoAvatar(f.$2),
            66,
          ),
          alturaCelula: 108,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    final baixa = MediaQuery.sizeOf(context).height < 520;
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelAzul,
        child: Padding(
          padding: EdgeInsets.fromLTRB(18, 8, 18, baixa ? 12 : 20),
          child: Column(
            children: [
              Cabecalho(
                titulo: textos.meuAvatar,
                acoes: [
                  IconButton(
                    icon: Icon(Icons.undo),
                    tooltip: textos.desfazer,
                    onPressed: _historico.isEmpty
                        ? null
                        : () =>
                              setState(() => _estilo = _historico.removeLast()),
                  ),
                  IconButton(
                    icon: Icon(Icons.casino),
                    tooltip: textos.aleatorizar,
                    onPressed: _aleatorizar,
                  ),
                ],
              ),
              // Rolagem vertical de verdade (pedido do Cainã,
              // 2026-12-23): avatar grande, nome, abas, grade em
              // tamanho confortável e o Salvar no fim da rolagem,
              // sem nada espremido nem cortado. O cabeçalho fica
              // fixo, com voltar/desfazer/aleatorizar à mão.
              Expanded(
                child: SingleChildScrollView(
                  key: const Key('rolagem-meu-avatar'),
                  // Respiro no topo para as cruzes/faíscas que
                  // passam da caixa do avatar não cortarem.
                  padding: const EdgeInsets.only(top: 12, bottom: 4),
                  child: Column(
                    children: [
                      AvatarJogador(
                        estilo: _estilo,
                        tamanho: baixa ? 118 : 185,
                        animado: true,
                      ),
                      const SizedBox(height: 10),
                      Vidro(
                        cor: Color.lerp(
                          ShemaColors.superficie,
                          ShemaColors.dourado,
                          .10,
                        )!,
                        raio: BorderRadius.circular(999),
                        elevacao: .7,
                        child: TextField(
                          controller: _nome,
                          textAlign: TextAlign.center,
                          maxLength: 24,
                          cursorColor: ShemaColors.douradoClaro,
                          decoration: InputDecoration(
                            isDense: baixa,
                            contentPadding: baixa
                                ? const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  )
                                : EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                            hintText: textos.seuNomeApelido,
                            hintStyle: const TextStyle(
                              color: ShemaColors.areia,
                            ),
                            counterText: '',
                            filled: true,
                            fillColor: Colors.transparent,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(999),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(999),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(999),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TagsSimetricas(
                        larguraMinima: 78,
                        espaco: 8,
                        espacoFileiras: 8,
                        children: [
                          for (var i = 0; i < _abas.length; i++)
                            ChoiceChip(
                              label: SizedBox(
                                width: double.infinity,
                                child: Text(
                                  _abas[i],
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              selected: _aba == i,
                              backgroundColor: ShemaColors.superficie
                                  .withValues(alpha: .72),
                              selectedColor: Color.lerp(
                                ShemaColors.pastelDourado,
                                ShemaColors.dourado,
                                .42,
                              ),
                              side: BorderSide.none,
                              elevation: 3,
                              shadowColor: const Color(0x66000000),
                              selectedShadowColor: ShemaColors.dourado
                                  .withValues(alpha: .8),
                              showCheckmark: false,
                              shape: const StadiumBorder(),
                              labelPadding: const EdgeInsets.symmetric(
                                horizontal: 2,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 7,
                              ),
                              checkmarkColor: ShemaColors.douradoClaro,
                              labelStyle: const TextStyle(
                                fontWeight: FontWeight.w900,
                              ),
                              onSelected: (_) => setState(() => _aba = i),
                            ),
                        ],
                      ),
                      SizedBox(height: 12),
                      _conteudoAba(),
                      SizedBox(height: 12),
                      BotaoPrincipal(
                        texto: textos.salvarAvatar,
                        icone: Icons.check,
                        cor: ShemaColors.oliva,
                        onPressed: () {
                          widget.store.perfil.estilo = _estilo;
                          widget.store.perfil.nome = _nome.text.trim();
                          widget.store.atualizar();
                          ShemaSom.instancia.tocar('vitoria');
                          Navigator.of(context).pop();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
