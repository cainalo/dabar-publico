/// Barra auxiliar por abinhas (Cainã, 2026-12-28): nada de
/// botão redondo de menu nem setinhas soltas. Logo acima da
/// barra inferior, grudadas nas bordas esquerda e direita,
/// ficam duas abinhas pequenas da mesma espessura da barra.
/// Puxar qualquer uma para dentro abre a barra auxiliar —
/// mesmo formato, tamanho e espessura da principal, cor de
/// café/papel manchado de café com textura de tinta — com as
/// funções da página. A barra surge ACOMPANHANDO O DEDO (a
/// abinha continua montada durante o arrasto, senão o gesto
/// morre no meio e a barra fica presa entreaberta). As
/// abinhas somem ao abrir; arrastar a barra para fora da
/// tela fecha e as abinhas voltam. Rolar o conteúdo da
/// barra (chips do filtro) não fecha a barra.
library;

import 'package:material_ui/material_ui.dart';

import 'theme.dart';

const alturaBarraAuxiliar = 44.0;
const baseBarraAuxiliar = 88.0;
const corCafeBarra = Color(0xFF9A6B3F);

/// Topo (Y na área do topo arrastável, abaixo da barra de
/// status) da barra auxiliar aberta: também é chão do modo
/// gravidade (Cainã, 2026-12-28). Null = fechada.
final topoBarraAuxiliarAberta = ValueNotifier<double?>(null);

class BarraAuxiliarAbinhas extends StatefulWidget {
  const BarraAuxiliarAbinhas({
    super.key,
    required this.child,
    this.abertaInicial = false,
    this.rotulo = 'Barra auxiliar',
  });
  final Widget child;
  final bool abertaInicial;
  final String rotulo;
  @override
  State<BarraAuxiliarAbinhas> createState() => _BarraAuxiliarAbinhasState();
}

class _BarraAuxiliarAbinhasState extends State<BarraAuxiliarAbinhas> {
  late bool _aberta = widget.abertaInicial;
  double _arrasto = 0;
  late double _abertura = widget.abertaInicial ? 1 : 0;
  bool _daEsquerda = true;
  bool _arrastandoAbinha = false;
  bool _rolandoFilho = false;
  DateTime? _fechouEm;

  /// Último topo que ESTA barra publicou: com várias páginas
  /// vivas (feed, Liturgia), uma fechada não apaga o chão da
  /// outra que está aberta.
  double? _topoPublicado;

  void _terminarArrastoAbinha() {
    _arrasto = 0;
    setState(() {
      _arrastandoAbinha = false;
      if (_abertura < .25) {
        _aberta = false;
        _abertura = 0;
      } else {
        _aberta = true;
        _abertura = 1;
      }
    });
  }

  BoxDecoration _decoracao(BorderRadius raio) => BoxDecoration(
    image: DecorationImage(
      image: const AssetImage('assets/capas/impasto-clara-1.webp'),
      fit: BoxFit.cover,
      colorFilter: filtroTintaForte(corCafeBarra),
    ),
    borderRadius: raio,
    border: Border.all(color: const Color(0xFF6B4423), width: 1.2),
    boxShadow: const [
      BoxShadow(color: Color(0x55000000), offset: Offset(0, 6), blurRadius: 16),
    ],
  );

  Widget _abinha({required bool esquerda}) {
    return Semantics(
      button: true,
      label: widget.rotulo,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() {
          _aberta = true;
          _abertura = 1;
          _daEsquerda = esquerda;
        }),
        onHorizontalDragStart: (_) {
          _arrasto = 0;
          _daEsquerda = esquerda;
          _arrastandoAbinha = true;
        },
        onHorizontalDragUpdate: (d) {
          if (_fechouEm != null &&
              DateTime.now().difference(_fechouEm!) <
                  const Duration(milliseconds: 500)) {
            return;
          }
          // A barra surge acompanhando o dedo, trazendo o meio:
          // a abertura é proporcional ao quanto puxou.
          _arrasto += esquerda ? d.delta.dx : -d.delta.dx;
          final largura = MediaQuery.sizeOf(context).width;
          setState(() {
            _abertura = (_arrasto / (largura * .45)).clamp(0.0, 1.0);
            if (_abertura > .04) _aberta = true;
          });
        },
        onHorizontalDragEnd: (_) => _terminarArrastoAbinha(),
        onHorizontalDragCancel: _terminarArrastoAbinha,
        child: Container(
          key: ValueKey(esquerda ? 'abinha-esquerda' : 'abinha-direita'),
          width: 30,
          height: alturaBarraAuxiliar,
          decoration: _decoracao(
            BorderRadius.horizontal(
              left: esquerda ? Radius.zero : const Radius.circular(999),
              right: esquerda ? const Radius.circular(999) : Radius.zero,
            ),
          ),
          child: Align(
            alignment: esquerda ? Alignment.centerRight : Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(
                right: esquerda ? 3 : 0,
                left: esquerda ? 0 : 3,
              ),
              child: Icon(
                esquerda ? Icons.chevron_right : Icons.chevron_left,
                size: 18,
                color: const Color(0xFFFFF3DC),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final margem = MediaQuery.paddingOf(context);
    final base = baseBarraAuxiliar + margem.bottom;
    final tela = MediaQuery.sizeOf(context);
    // Chão da gravidade: publica o topo da barra aberta, já
    // descontado o inset do topo (a área do topo arrastável
    // começa abaixo da barra de status).
    final topo = _aberta && _abertura > .9
        ? tela.height - margem.top - base - alturaBarraAuxiliar
        : null;
    if (topo != _topoPublicado) {
      final anterior = _topoPublicado;
      _topoPublicado = topo;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (topo != null || topoBarraAuxiliarAberta.value == anterior) {
          topoBarraAuxiliarAberta.value = topo;
        }
      });
    }
    final larguraTotal = tela.width - 28;
    final largura = 30 + (larguraTotal - 30) * _abertura;
    return SizedBox.expand(
      child: Stack(
        children: [
          if (_aberta)
            Positioned(
              // Chaves: sem elas, inserir a barra no Stack
              // troca os elementos e mata o gesto da abinha.
              key: const ValueKey('pos-barra-auxiliar'),
              left: _daEsquerda ? 14 : null,
              right: _daEsquerda ? null : 14,
              bottom: base,
              width: largura,
              child: Listener(
                behavior: HitTestBehavior.translucent,
                onPointerMove: (e) {
                  // Rolar os chips da barra não fecha a barra.
                  if (_rolandoFilho || _arrastandoAbinha) return;
                  // Fechar também acompanha o dedo para fora.
                  final paraFora = _daEsquerda ? -e.delta.dx : e.delta.dx;
                  if (paraFora > 0) {
                    setState(() {
                      _abertura = (_abertura - paraFora / (tela.width * .45))
                          .clamp(0.0, 1.0);
                    });
                  }
                },
                onPointerUp: (_) {
                  if (_rolandoFilho || _arrastandoAbinha) return;
                  setState(() {
                    if (_abertura < .65) {
                      _aberta = false;
                      _abertura = 0;
                      _fechouEm = DateTime.now();
                    } else {
                      _abertura = 1;
                    }
                  });
                },
                onPointerCancel: (_) {
                  if (_arrastandoAbinha) return;
                  setState(() => _abertura = _aberta ? 1 : 0);
                },
                child: AnimatedContainer(
                  key: const ValueKey('barra-auxiliar-cafe'),
                  // Acompanhando o dedo: sem animação atrasando
                  // atrás do arrasto; anima só ao assentar.
                  duration: _arrastandoAbinha
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  height: alturaBarraAuxiliar,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: _decoracao(BorderRadius.circular(999)),
                  child: _abertura > .55
                      ? NotificationListener<ScrollNotification>(
                          onNotification: (n) {
                            if (n is ScrollStartNotification) {
                              _rolandoFilho = true;
                              if (_abertura != 1) {
                                setState(() => _abertura = 1);
                              }
                            } else if (n is ScrollEndNotification) {
                              _rolandoFilho = false;
                            }
                            return false;
                          },
                          child: widget.child,
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ),
          // Abinhas por cima e montadas durante o arrasto:
          // desmontar no meio matava o gesto.
          if (!_aberta || _arrastandoAbinha) ...[
            Positioned(
              key: const ValueKey('pos-abinha-esquerda'),
              left: 0,
              bottom: base,
              child: _abinha(esquerda: true),
            ),
            Positioned(
              key: const ValueKey('pos-abinha-direita'),
              right: 0,
              bottom: base,
              child: _abinha(esquerda: false),
            ),
          ],
        ],
      ),
    );
  }
}
