/// Elementos do topo arrastáveis + modo gravidade (Cainã,
/// 2026-12-28): perfil, logo VLD e configurações saem do lugar
/// arrastando, como o botão de voltar. Segurar abre a
/// configuração do elemento: voltar à posição original, travar,
/// restaurar os três e ligar o modo gravidade. Na gravidade os
/// três caem, quicam nas bordas e na barra inferior (o chão)
/// como bolinhas pula-pula, dá para pegar e jogar para cima, e
/// param sozinhos. Segurar de novo sai do modo e restaura.
library;

import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'barra_auxiliar.dart';

class ElementoTopo {
  const ElementoTopo({
    required this.id,
    required this.rotulo,
    required this.tamanho,
    required this.child,
    this.onTap,
  });
  final String id;
  final String rotulo;
  final Size tamanho;
  final Widget child;
  final VoidCallback? onTap;
}

class _Corpo {
  Offset pos = Offset.zero;
  Offset vel = Offset.zero;
  double angulo = 0;
  double velAngular = 0;
  bool arrastando = false;
  bool travado = false;
  bool inicializado = false;
}

class TopoArrastavelGravidade extends StatefulWidget {
  const TopoArrastavelGravidade({
    super.key,
    required this.elementos,
    required this.chaoY,
    this.topoY = 8,
    this.margem = 14,
    this.gravidadeInicial = false,
  });

  final List<ElementoTopo> elementos;

  /// Y do topo da barra inferior: o chão onde os elementos quicam.
  final double chaoY;
  final double topoY;
  final double margem;
  final bool gravidadeInicial;

  @override
  State<TopoArrastavelGravidade> createState() =>
      TopoArrastavelGravidadeState();
}

class TopoArrastavelGravidadeState extends State<TopoArrastavelGravidade>
    with SingleTickerProviderStateMixin {
  final _corpos = <String, _Corpo>{};
  late bool _gravidade = widget.gravidadeInicial;
  Ticker? _ticker;
  Duration _ultimo = Duration.zero;
  Size _area = Size.zero;

  bool get gravidadeAtiva => _gravidade;

  /// Chão: barra inferior e, aberta, a barra auxiliar café
  /// também (o mais alto dos dois).
  double get _chao {
    final aux = topoBarraAuxiliarAberta.value;
    return aux == null ? widget.chaoY : math.min(widget.chaoY, aux);
  }

  /// Colisão no formato EXATO do elemento: cápsula de raio
  /// altura/2 (perfil/config círculo, VLD pílula arredondada),
  /// nunca quadrado invisível — e ORIENTADA pelo ângulo atual,
  /// porque girando a pílula do VLD o formato gira junto.
  /// Devolve normal+penetração.
  (Offset, double)? _colisaoCapsula(
    ElementoTopo a,
    _Corpo ca,
    ElementoTopo b,
    _Corpo cb,
  ) {
    // Segmento central da cápsula, girado em volta do centro.
    (Offset, Offset) segmento(ElementoTopo e, _Corpo c) {
      final centro = c.pos + Offset(e.tamanho.width / 2, e.tamanho.height / 2);
      final meia = math.max(0.0, (e.tamanho.width - e.tamanho.height) / 2);
      final dir = Offset(math.cos(c.angulo), math.sin(c.angulo));
      return (centro - dir * meia, centro + dir * meia);
    }

    Offset maisProximo((Offset, Offset) seg, Offset alvo) {
      final (p1, p2) = seg;
      final eixo = p2 - p1;
      final comp2 = eixo.dx * eixo.dx + eixo.dy * eixo.dy;
      if (comp2 == 0) return p1;
      final t =
          (((alvo.dx - p1.dx) * eixo.dx + (alvo.dy - p1.dy) * eixo.dy) / comp2)
              .clamp(0.0, 1.0);
      return p1 + eixo * t;
    }

    final segA = segmento(a, ca);
    final segB = segmento(b, cb);
    var pa = maisProximo(segA, (segB.$1 + segB.$2) / 2);
    var pb = maisProximo(segB, pa);
    pa = maisProximo(segA, pb);
    pb = maisProximo(segB, pa);
    final delta = pb - pa;
    final raios = a.tamanho.height / 2 + b.tamanho.height / 2;
    final dist = delta.distance;
    if (dist >= raios) return null;
    final normal = dist == 0 ? const Offset(1, 0) : delta / dist;
    return (normal, raios - dist);
  }

  Offset _limitar(ElementoTopo e, Offset pos) => Offset(
    pos.dx.clamp(0.0, math.max(0.0, _area.width - e.tamanho.width)),
    pos.dy.clamp(0.0, math.max(0.0, _area.height - e.tamanho.height)),
  );

  /// Arrastando um, empurra os outros: nunca atravessa. Se o
  /// outro está encostado na parede (ou travado), quem volta
  /// é o arrastado — sem sobreposição no fim.
  void _empurrarOutros(ElementoTopo movido) {
    final cm = _corpo(movido);
    for (var volta = 0; volta < 3; volta++) {
      var colidiu = false;
      for (final outro in widget.elementos) {
        if (outro.id == movido.id) continue;
        final co = _corpo(outro);
        final col = _colisaoCapsula(movido, cm, outro, co);
        if (col == null) continue;
        colidiu = true;
        final (normal, pen) = col;
        if (!co.travado) {
          co.pos = _limitar(outro, co.pos + normal * pen);
          if (_gravidade) co.vel += normal * 260;
        }
        // Restou penetração (parede/travado): recua o movido.
        final resto = _colisaoCapsula(movido, cm, outro, co);
        if (resto != null) {
          cm.pos = _limitar(movido, cm.pos - resto.$1 * resto.$2);
        }
      }
      if (!colidiu) break;
    }
  }

  Offset posicaoDe(String id) => _corpos[id]?.pos ?? Offset.zero;

  _Corpo _corpo(ElementoTopo e) => _corpos.putIfAbsent(e.id, _Corpo.new);

  Offset _padrao(int i, ElementoTopo e) {
    final w = _area.width;
    return switch (i) {
      0 => Offset(widget.margem, widget.topoY),
      1 => Offset((w - e.tamanho.width) / 2, widget.topoY),
      _ => Offset(w - widget.margem - e.tamanho.width, widget.topoY),
    };
  }

  void _garantirPosicoes() {
    for (var i = 0; i < widget.elementos.length; i++) {
      final e = widget.elementos[i];
      final c = _corpo(e);
      if (!c.inicializado && _area.width > 0) {
        c.pos = _padrao(i, e);
        c.inicializado = true;
      }
    }
  }

  void restaurarElemento(String id) {
    final i = widget.elementos.indexWhere((e) => e.id == id);
    if (i < 0) return;
    final c = _corpo(widget.elementos[i]);
    setState(() {
      c.pos = _padrao(i, widget.elementos[i]);
      c.vel = Offset.zero;
      c.angulo = 0;
      c.velAngular = 0;
    });
  }

  void restaurarTodos() {
    for (final e in widget.elementos) {
      restaurarElemento(e.id);
    }
  }

  void definirGravidade(bool ligada) {
    if (_gravidade == ligada) return;
    setState(() {
      _gravidade = ligada;
      for (final c in _corpos.values) {
        c.vel = Offset.zero;
        c.velAngular = 0;
        if (!ligada) c.angulo = 0;
      }
      if (!ligada) {
        for (var i = 0; i < widget.elementos.length; i++) {
          _corpo(widget.elementos[i]).pos = _padrao(i, widget.elementos[i]);
        }
      }
    });
    if (ligada) {
      _ultimo = Duration.zero;
      _ticker ??= createTicker(_passo);
      if (!_ticker!.isActive) _ticker!.start();
    } else {
      _ticker?.stop();
    }
  }

  @override
  void initState() {
    super.initState();
    topoBarraAuxiliarAberta.addListener(_acordar);
    if (_gravidade) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _ultimo = Duration.zero;
        _ticker = createTicker(_passo)..start();
      });
    }
  }

  @override
  void dispose() {
    topoBarraAuxiliarAberta.removeListener(_acordar);
    _ticker?.dispose();
    super.dispose();
  }

  void _passo(Duration agora) {
    if (!_gravidade || _area == Size.zero) return;
    if (_ultimo == Duration.zero) {
      _ultimo = agora;
      return;
    }
    var dt = (agora - _ultimo).inMicroseconds / 1e6;
    _ultimo = agora;
    dt = dt.clamp(0, 1 / 30);
    const gravidade = 2100.0; // px/s²: queda rápida e divertida
    const restituicao = 0.84; // quica bastante, como pula-pula
    var mexendo = false;
    for (final e in widget.elementos) {
      final c = _corpo(e);
      if (c.arrastando || c.travado) continue;
      c.vel = Offset(c.vel.dx * 0.999, c.vel.dy + gravidade * dt);
      c.pos += c.vel * dt;
      c.angulo += c.velAngular * dt;
      final maxX = _area.width - e.tamanho.width;
      final maxY = _chao - e.tamanho.height;
      if (c.pos.dx < 0) {
        c.pos = Offset(0, c.pos.dy);
        c.vel = Offset(-c.vel.dx * restituicao, c.vel.dy);
        c.velAngular = -c.velAngular * 0.7 + c.vel.dy / 260;
      } else if (c.pos.dx > maxX) {
        c.pos = Offset(maxX, c.pos.dy);
        c.vel = Offset(-c.vel.dx * restituicao, c.vel.dy);
        c.velAngular = -c.velAngular * 0.7 - c.vel.dy / 260;
      }
      if (c.pos.dy > maxY) {
        c.pos = Offset(c.pos.dx, maxY);
        if (c.vel.dy.abs() < 90) {
          c.vel = Offset(c.vel.dx * 0.86, 0);
          c.velAngular *= 0.6;
          if (c.vel.dx.abs() < 8) {
            c.vel = Offset.zero;
            c.velAngular = 0;
            c.angulo *= 0.8;
          }
        } else {
          c.vel = Offset(c.vel.dx * 0.94, -c.vel.dy * restituicao);
          c.velAngular = c.vel.dx / 90;
        }
      }
      if (c.pos.dy < 0) {
        c.pos = Offset(c.pos.dx, 0);
        c.vel = Offset(c.vel.dx, -c.vel.dy * restituicao);
      }
      if (c.vel.distance > 4 || c.pos.dy < maxY - 1) mexendo = true;
    }
    // Colisão cápsula exata entre os três: empurra e troca
    // velocidade; arrastando um, ele empurra os outros.
    for (var i = 0; i < widget.elementos.length; i++) {
      for (var j = i + 1; j < widget.elementos.length; j++) {
        final a = widget.elementos[i], b = widget.elementos[j];
        final ca = _corpo(a), cb = _corpo(b);
        final col = _colisaoCapsula(a, ca, b, cb);
        if (col == null) continue;
        final (normal, pen) = col;
        final aImovel = ca.arrastando || ca.travado;
        final bImovel = cb.arrastando || cb.travado;
        if (aImovel && !bImovel) {
          cb.pos = _limitar(b, cb.pos + normal * pen);
          cb.vel += normal * 300;
        } else if (bImovel && !aImovel) {
          ca.pos = _limitar(a, ca.pos - normal * pen);
          ca.vel -= normal * 300;
        } else if (!aImovel && !bImovel) {
          ca.pos -= normal * (pen / 2);
          cb.pos += normal * (pen / 2);
          final va = ca.vel.dx * normal.dx + ca.vel.dy * normal.dy;
          final vb = cb.vel.dx * normal.dx + cb.vel.dy * normal.dy;
          final troca = (vb - va) * 0.82;
          ca.vel += normal * troca;
          cb.vel -= normal * troca;
        }
        mexendo = true;
      }
    }
    if (mounted) setState(() {});
    if (!mexendo && !_corpos.values.any((c) => c.arrastando)) {
      // Pararam: ticker dorme até alguém pegar/jogar de novo.
      _ticker?.stop();
      _ultimo = Duration.zero;
    }
  }

  void _acordar() {
    if (!_gravidade) return;
    _ticker ??= createTicker(_passo);
    if (!_ticker!.isActive) {
      _ultimo = Duration.zero;
      _ticker!.start();
    }
  }

  Future<void> _configurar(ElementoTopo e) async {
    final c = _corpo(e);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1D2B4F),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                e.rotulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              _opcao(Icons.restart_alt, 'Voltar à posição original', () {
                Navigator.pop(context);
                restaurarElemento(e.id);
              }),
              _opcao(
                _gravidade ? Icons.pause_circle_outline : Icons.sports_baseball,
                _gravidade ? 'Sair do modo gravidade' : 'Modo gravidade',
                () {
                  Navigator.pop(context);
                  definirGravidade(!_gravidade);
                },
              ),
              _opcao(
                c.travado ? Icons.lock_open : Icons.lock_outline,
                c.travado ? 'Destravar neste lugar' : 'Travar neste lugar',
                () {
                  Navigator.pop(context);
                  setState(() => c.travado = !c.travado);
                },
              ),
              _opcao(Icons.grid_view_rounded, 'Restaurar os três', () {
                Navigator.pop(context);
                definirGravidade(false);
                restaurarTodos();
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _opcao(IconData icone, String texto, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: FilledButton.icon(
        onPressed: onTap,
        icon: Icon(icone),
        label: Text(texto),
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF9A6B3F),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _area = Size(constraints.maxWidth, constraints.maxHeight);
        _garantirPosicoes();
        return Stack(
          children: [
            for (final e in widget.elementos)
              Positioned(
                left: _corpo(e).pos.dx,
                top: _corpo(e).pos.dy,
                width: e.tamanho.width,
                height: e.tamanho.height,
                child: Transform.rotate(
                  angle: _gravidade ? _corpo(e).angulo : 0,
                  child: Semantics(
                    button: true,
                    label: e.rotulo,
                    child: GestureDetector(
                      key: ValueKey('topo-${e.id}'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        // Funções continuam clicáveis na gravidade
                        // (perfil/configurações abrem); sem função,
                        // toque dá pulo.
                        if (e.onTap != null) {
                          e.onTap!.call();
                        } else if (_gravidade) {
                          final c = _corpo(e);
                          c.vel = Offset(c.vel.dx, -950);
                          c.velAngular = (c.vel.dx >= 0 ? 1 : -1) * 2.4;
                          _acordar();
                        }
                      },
                      onLongPress: () => _configurar(e),
                      onPanStart: (_) {
                        if (_corpo(e).travado) return;
                        _corpo(e).arrastando = true;
                        _corpo(e).vel = Offset.zero;
                        _acordar();
                      },
                      onPanUpdate: (d) {
                        final c = _corpo(e);
                        if (c.travado || !c.arrastando) return;
                        setState(() {
                          c.pos += d.delta;
                          c.pos = Offset(
                            c.pos.dx.clamp(0, _area.width - e.tamanho.width),
                            c.pos.dy.clamp(
                              0,
                              (_gravidade ? _chao : _area.height) -
                                  e.tamanho.height,
                            ),
                          );
                          _empurrarOutros(e);
                        });
                        _acordar();
                      },
                      onPanEnd: (d) {
                        final c = _corpo(e);
                        c.arrastando = false;
                        if (_gravidade) {
                          // Jogar: velocidade do dedo vira voo.
                          c.vel = d.velocity.pixelsPerSecond;
                          c.velAngular = c.vel.dx / 110;
                          _acordar();
                        }
                      },
                      onPanCancel: () => _corpo(e).arrastando = false,
                      child: e.child,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
