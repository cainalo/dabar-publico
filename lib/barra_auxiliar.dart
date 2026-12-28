/// Barra auxiliar por abinhas (Cainã, 2026-12-28): nada de
/// botão redondo de menu nem setinhas soltas. Logo acima da
/// barra inferior, grudadas nas bordas esquerda e direita,
/// ficam duas abinhas pequenas da mesma espessura da barra.
/// Puxar qualquer uma para dentro abre a barra auxiliar —
/// mesmo formato, tamanho e espessura da principal, cor de
/// café/papel manchado de café com textura de tinta — com as
/// funções da página. As abinhas somem; arrastar a barra
/// para fora da tela fecha e as abinhas voltam.
library;

import 'package:material_ui/material_ui.dart';

import 'theme.dart';

const alturaBarraAuxiliar = 44.0;
const baseBarraAuxiliar = 88.0;
const corCafeBarra = Color(0xFF9A6B3F);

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
  DateTime? _fechouEm;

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
        onTap: () => setState(() => _aberta = true),
        onHorizontalDragUpdate: (d) {
          // O mesmo arrasto que fechou a barra não reabre
          // pela abinha que surge embaixo do dedo.
          if (_fechouEm != null &&
              DateTime.now().difference(_fechouEm!) <
                  const Duration(milliseconds: 500)) {
            return;
          }
          _arrasto += d.delta.dx;
          final puxouParaDentro = esquerda ? _arrasto > 22 : _arrasto < -22;
          if (puxouParaDentro) {
            _arrasto = 0;
            setState(() => _aberta = true);
          }
        },
        onHorizontalDragEnd: (_) => _arrasto = 0,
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
    final base = baseBarraAuxiliar + MediaQuery.paddingOf(context).bottom;
    return SizedBox.expand(
      child: Stack(
        children: [
          if (!_aberta) ...[
            Positioned(left: 0, bottom: base, child: _abinha(esquerda: true)),
            Positioned(right: 0, bottom: base, child: _abinha(esquerda: false)),
          ] else
            Positioned(
              left: 14,
              right: 14,
              bottom: base,
              child: Listener(
                behavior: HitTestBehavior.translucent,
                onPointerMove: (e) {
                  _arrasto += e.delta.dx;
                  if (_arrasto.abs() > 90 && _aberta) {
                    _fechouEm = DateTime.now();
                    setState(() => _aberta = false);
                  }
                },
                onPointerUp: (_) => _arrasto = 0,
                onPointerCancel: (_) => _arrasto = 0,
                child: AnimatedContainer(
                  key: const ValueKey('barra-auxiliar-cafe'),
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  height: alturaBarraAuxiliar,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: _decoracao(BorderRadius.circular(999)),
                  child: widget.child,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
