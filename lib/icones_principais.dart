/// Ícones exclusivos das páginas principais do Dabar, desenhados em
/// vetor no código: traço grosso arredondado, um acento cheio por
/// ícone, mesma família visual da marca (chama, ficha, pauta, livro).
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

enum IconePrincipal {
  inicio,
  liturgia,
  conteudo,
  biblia,
  oracoes,
  santo,
  config,
  voltar,
  busca,
  fita,
  ampulheta,
  sino,
  renovar,
  moldura,
  chama,
  preparacao,
  cantos,
  studio,
  lectio,
  exame,
  combate,
  rotina,
  catequese,
  caminhoSanto,
}

class IconePrincipalDesenho extends StatelessWidget {
  const IconePrincipalDesenho({
    super.key,
    required this.icone,
    required this.cor,
    this.tamanho = 26,
  });

  final IconePrincipal icone;
  final Color cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: tamanho,
      height: tamanho,
      child: CustomPaint(painter: _IconePrincipalPainter(icone, cor)),
    );
  }
}

class _IconePrincipalPainter extends CustomPainter {
  _IconePrincipalPainter(this.icone, this.cor);

  final IconePrincipal icone;
  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final traco = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.095
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final cheio = Paint()..color = cor;

    switch (icone) {
      case IconePrincipal.inicio:
        // Dalet da caverna: arco de pedra com a chama dentro.
        final arco = Path()
          ..moveTo(s * 0.16, s * 0.90)
          ..lineTo(s * 0.16, s * 0.44)
          ..cubicTo(s * 0.16, s * 0.20, s * 0.32, s * 0.08, s * 0.50, s * 0.08)
          ..cubicTo(s * 0.68, s * 0.08, s * 0.84, s * 0.20, s * 0.84, s * 0.44)
          ..lineTo(s * 0.84, s * 0.90);
        canvas.drawPath(arco, traco);
        canvas.drawLine(
          Offset(s * 0.08, s * 0.90),
          Offset(s * 0.92, s * 0.90),
          traco,
        );
        final chamaInicio = Path()
          ..moveTo(s * 0.50, s * 0.34)
          ..cubicTo(s * 0.62, s * 0.48, s * 0.64, s * 0.60, s * 0.57, s * 0.69)
          ..cubicTo(s * 0.52, s * 0.75, s * 0.48, s * 0.75, s * 0.43, s * 0.69)
          ..cubicTo(s * 0.36, s * 0.60, s * 0.40, s * 0.46, s * 0.50, s * 0.34)
          ..close();
        canvas.drawPath(chamaInicio, cheio);

      case IconePrincipal.conteudo:
        // Capas do perfil empilhadas, a da frente com a cruz.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(s * 0.30, s * 0.06, s * 0.56, s * 0.72),
            Radius.circular(s * 0.09),
          ),
          Paint()
            ..color = cor.withValues(alpha: 0.45)
            ..style = PaintingStyle.stroke
            ..strokeWidth = s * 0.08
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(s * 0.14, s * 0.20, s * 0.56, s * 0.72),
            Radius.circular(s * 0.09),
          ),
          traco,
        );
        canvas.drawLine(
          Offset(s * 0.42, s * 0.38),
          Offset(s * 0.42, s * 0.66),
          traco,
        );
        canvas.drawLine(
          Offset(s * 0.31, s * 0.49),
          Offset(s * 0.53, s * 0.49),
          traco,
        );

      case IconePrincipal.santo:
        // Auréola sobre a chama do santo.
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(s * 0.50, s * 0.20),
            width: s * 0.62,
            height: s * 0.24,
          ),
          traco,
        );
        final chamaSanto = Path()
          ..moveTo(s * 0.50, s * 0.32)
          ..cubicTo(s * 0.68, s * 0.50, s * 0.70, s * 0.68, s * 0.60, s * 0.81)
          ..cubicTo(s * 0.53, s * 0.89, s * 0.47, s * 0.89, s * 0.40, s * 0.81)
          ..cubicTo(s * 0.30, s * 0.68, s * 0.34, s * 0.48, s * 0.50, s * 0.32)
          ..close();
        canvas.drawPath(chamaSanto, cheio);
        canvas.drawLine(
          Offset(s * 0.28, s * 0.94),
          Offset(s * 0.72, s * 0.94),
          traco,
        );

      case IconePrincipal.config:
        // Engrenagem desenhada da casa, cruz no centro.
        for (var i = 0; i < 8; i++) {
          final ang = i * math.pi / 4;
          canvas.drawLine(
            Offset(s * 0.50, s * 0.50) +
                Offset(math.cos(ang), math.sin(ang)) * s * 0.30,
            Offset(s * 0.50, s * 0.50) +
                Offset(math.cos(ang), math.sin(ang)) * s * 0.44,
            traco,
          );
        }
        canvas.drawCircle(Offset(s * 0.50, s * 0.50), s * 0.30, traco);
        canvas.drawLine(
          Offset(s * 0.50, s * 0.36),
          Offset(s * 0.50, s * 0.64),
          traco,
        );
        canvas.drawLine(
          Offset(s * 0.40, s * 0.46),
          Offset(s * 0.60, s * 0.46),
          traco,
        );

      case IconePrincipal.voltar:
        // Seta de pedra voltando pelo arco.
        canvas.drawLine(
          Offset(s * 0.84, s * 0.50),
          Offset(s * 0.24, s * 0.50),
          traco,
        );
        final ponta = Path()
          ..moveTo(s * 0.44, s * 0.26)
          ..lineTo(s * 0.18, s * 0.50)
          ..lineTo(s * 0.44, s * 0.74);
        canvas.drawPath(ponta, traco);

      case IconePrincipal.busca:
        // Lupa com a chama no centro da lente.
        canvas.drawCircle(Offset(s * 0.42, s * 0.42), s * 0.30, traco);
        canvas.drawLine(
          Offset(s * 0.64, s * 0.64),
          Offset(s * 0.90, s * 0.90),
          traco,
        );
        canvas.drawCircle(Offset(s * 0.42, s * 0.42), s * 0.07, cheio);

      case IconePrincipal.fita:
        // Fita marcadora da Palavra.
        final fita = Path()
          ..moveTo(s * 0.28, s * 0.08)
          ..lineTo(s * 0.72, s * 0.08)
          ..lineTo(s * 0.72, s * 0.92)
          ..lineTo(s * 0.50, s * 0.72)
          ..lineTo(s * 0.28, s * 0.92)
          ..close();
        canvas.drawPath(fita, traco);
        canvas.drawLine(
          Offset(s * 0.50, s * 0.24),
          Offset(s * 0.50, s * 0.46),
          traco,
        );
        canvas.drawLine(
          Offset(s * 0.41, s * 0.33),
          Offset(s * 0.59, s * 0.33),
          traco,
        );

      case IconePrincipal.ampulheta:
        // Ampulheta do tempo guardado.
        canvas.drawLine(
          Offset(s * 0.24, s * 0.08),
          Offset(s * 0.76, s * 0.08),
          traco,
        );
        canvas.drawLine(
          Offset(s * 0.24, s * 0.92),
          Offset(s * 0.76, s * 0.92),
          traco,
        );
        final ampulheta = Path()
          ..moveTo(s * 0.30, s * 0.08)
          ..cubicTo(s * 0.30, s * 0.34, s * 0.44, s * 0.40, s * 0.50, s * 0.50)
          ..cubicTo(s * 0.56, s * 0.60, s * 0.70, s * 0.66, s * 0.70, s * 0.92)
          ..moveTo(s * 0.70, s * 0.08)
          ..cubicTo(s * 0.70, s * 0.34, s * 0.56, s * 0.40, s * 0.50, s * 0.50)
          ..cubicTo(s * 0.44, s * 0.60, s * 0.30, s * 0.66, s * 0.30, s * 0.92);
        canvas.drawPath(ampulheta, traco);
        canvas.drawCircle(Offset(s * 0.50, s * 0.78), s * 0.06, cheio);

      case IconePrincipal.sino:
        // Sino da voz que lê.
        final sino = Path()
          ..moveTo(s * 0.50, s * 0.12)
          ..cubicTo(s * 0.68, s * 0.12, s * 0.76, s * 0.30, s * 0.76, s * 0.52)
          ..lineTo(s * 0.84, s * 0.72)
          ..lineTo(s * 0.16, s * 0.72)
          ..lineTo(s * 0.24, s * 0.52)
          ..cubicTo(s * 0.24, s * 0.30, s * 0.32, s * 0.12, s * 0.50, s * 0.12)
          ..close();
        canvas.drawPath(sino, traco);
        canvas.drawCircle(Offset(s * 0.50, s * 0.86), s * 0.08, cheio);

      case IconePrincipal.renovar:
        // Arco de renovação com a chama.
        canvas.drawArc(
          Rect.fromCircle(center: Offset(s * 0.50, s * 0.52), radius: s * 0.34),
          -0.6,
          4.6,
          false,
          traco,
        );
        final pontaRenovar = Path()
          ..moveTo(s * 0.84, s * 0.18)
          ..lineTo(s * 0.80, s * 0.42)
          ..lineTo(s * 0.60, s * 0.30)
          ..close();
        canvas.drawPath(pontaRenovar, cheio);
        canvas.drawCircle(Offset(s * 0.50, s * 0.52), s * 0.07, cheio);

      case IconePrincipal.moldura:
        // Moldura do perfil com o arco dentro.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(s * 0.12, s * 0.12, s * 0.76, s * 0.76),
            Radius.circular(s * 0.22),
          ),
          traco,
        );
        canvas.drawCircle(Offset(s * 0.50, s * 0.50), s * 0.20, traco);
        canvas.drawCircle(Offset(s * 0.74, s * 0.26), s * 0.05, cheio);

      case IconePrincipal.chama:
        // Chama sozinha, acento do tempo litúrgico.
        final chama = Path()
          ..moveTo(s * 0.50, s * 0.06)
          ..cubicTo(s * 0.68, s * 0.28, s * 0.72, s * 0.48, s * 0.62, s * 0.66)
          ..cubicTo(s * 0.55, s * 0.78, s * 0.45, s * 0.78, s * 0.38, s * 0.66)
          ..cubicTo(s * 0.28, s * 0.48, s * 0.34, s * 0.26, s * 0.50, s * 0.06)
          ..close();
        canvas.drawPath(chama, cheio);
        canvas.drawLine(
          Offset(s * 0.26, s * 0.92),
          Offset(s * 0.74, s * 0.92),
          traco,
        );

      case IconePrincipal.liturgia:
        // Lecionário aberto com a chama sobre a dobra central.
        final livro = Path()
          ..moveTo(s * 0.50, s * 0.42)
          ..cubicTo(s * 0.38, s * 0.34, s * 0.24, s * 0.32, s * 0.13, s * 0.36)
          ..lineTo(s * 0.13, s * 0.82)
          ..cubicTo(s * 0.24, s * 0.78, s * 0.38, s * 0.80, s * 0.50, s * 0.88)
          ..cubicTo(s * 0.62, s * 0.80, s * 0.76, s * 0.78, s * 0.87, s * 0.82)
          ..lineTo(s * 0.87, s * 0.36)
          ..cubicTo(s * 0.76, s * 0.32, s * 0.62, s * 0.34, s * 0.50, s * 0.42);
        canvas.drawPath(livro, traco);
        canvas.drawLine(
          Offset(s * 0.50, s * 0.42),
          Offset(s * 0.50, s * 0.88),
          traco,
        );
        // Chama.
        final chama = Path()
          ..moveTo(s * 0.50, s * 0.06)
          ..cubicTo(s * 0.60, s * 0.16, s * 0.62, s * 0.24, s * 0.56, s * 0.30)
          ..cubicTo(s * 0.52, s * 0.34, s * 0.48, s * 0.34, s * 0.44, s * 0.30)
          ..cubicTo(s * 0.38, s * 0.24, s * 0.42, s * 0.14, s * 0.50, s * 0.06)
          ..close();
        canvas.drawPath(chama, cheio);

      case IconePrincipal.preparacao:
        // Ficha da celebração: prancheta com as partes marcadas.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(s * 0.20, s * 0.14, s * 0.60, s * 0.74),
            Radius.circular(s * 0.10),
          ),
          traco,
        );
        // Presilha.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(s * 0.38, s * 0.06, s * 0.24, s * 0.16),
            Radius.circular(s * 0.06),
          ),
          cheio,
        );
        // Três partes: ponto cheio + linha, a primeira com visto.
        for (var i = 0; i < 3; i++) {
          final y = s * (0.42 + i * 0.18);
          canvas.drawCircle(Offset(s * 0.34, y), s * 0.045, cheio);
          canvas.drawLine(Offset(s * 0.46, y), Offset(s * 0.68, y), traco);
        }

      case IconePrincipal.cantos:
        // Pauta com duas notas ligadas pela haste.
        final pauta = Paint()
          ..color = cor.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.06
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 3; i++) {
          final y = s * (0.32 + i * 0.19);
          canvas.drawLine(Offset(s * 0.08, y), Offset(s * 0.92, y), pauta);
        }
        // Hastes e bandeira.
        canvas.drawLine(
          Offset(s * 0.38, s * 0.78),
          Offset(s * 0.38, s * 0.24),
          traco,
        );
        canvas.drawLine(
          Offset(s * 0.74, s * 0.68),
          Offset(s * 0.74, s * 0.14),
          traco,
        );
        canvas.drawLine(
          Offset(s * 0.38, s * 0.24),
          Offset(s * 0.74, s * 0.14),
          traco,
        );
        // Cabeças das notas.
        canvas.save();
        canvas.translate(s * 0.30, s * 0.80);
        canvas.rotate(-0.35);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: s * 0.24,
            height: s * 0.17,
          ),
          cheio,
        );
        canvas.restore();
        canvas.save();
        canvas.translate(s * 0.66, s * 0.70);
        canvas.rotate(-0.35);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: s * 0.24,
            height: s * 0.17,
          ),
          cheio,
        );
        canvas.restore();

      case IconePrincipal.oracoes:
        // Contas do terço em arco, com cruz no centro.
        for (var i = 0; i < 12; i++) {
          final ang = -math.pi / 2 + i * math.pi * 2 / 12;
          final pos = Offset(
            s * 0.50 + math.cos(ang) * s * 0.36,
            s * 0.46 + math.sin(ang) * s * 0.36,
          );
          canvas.drawCircle(pos, s * (i % 3 == 0 ? 0.055 : 0.040), cheio);
        }
        canvas.drawLine(
          Offset(s * 0.50, s * 0.30),
          Offset(s * 0.50, s * 0.66),
          traco,
        );
        canvas.drawLine(
          Offset(s * 0.38, s * 0.42),
          Offset(s * 0.62, s * 0.42),
          traco,
        );
        canvas.drawLine(
          Offset(s * 0.50, s * 0.82),
          Offset(s * 0.50, s * 0.97),
          traco,
        );

      case IconePrincipal.biblia:
        // Bíblia fechada: lombada, cruz e fita marcadora.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(s * 0.24, s * 0.08, s * 0.56, s * 0.78),
            Radius.circular(s * 0.09),
          ),
          traco,
        );
        canvas.drawLine(
          Offset(s * 0.38, s * 0.08),
          Offset(s * 0.38, s * 0.86),
          traco,
        );
        // Cruz na capa.
        canvas.drawLine(
          Offset(s * 0.60, s * 0.30),
          Offset(s * 0.60, s * 0.58),
          traco,
        );
        canvas.drawLine(
          Offset(s * 0.50, s * 0.40),
          Offset(s * 0.70, s * 0.40),
          traco,
        );
        // Fita saindo embaixo.
        final fita = Path()
          ..moveTo(s * 0.62, s * 0.86)
          ..lineTo(s * 0.62, s * 0.98)
          ..lineTo(s * 0.69, s * 0.92)
          ..lineTo(s * 0.76, s * 0.98)
          ..lineTo(s * 0.76, s * 0.86);
        canvas.drawPath(fita, cheio);

      case IconePrincipal.studio:
        // Cartão comemorativo com a estrela no meio.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(s * 0.16, s * 0.10, s * 0.68, s * 0.80),
            Radius.circular(s * 0.10),
          ),
          traco,
        );
        final estrela = Path();
        for (var i = 0; i < 8; i++) {
          final ang = -math.pi / 2 + i * math.pi / 4;
          final r = i.isEven ? s * 0.20 : s * 0.085;
          final ponto = Offset(
            s * 0.50 + math.cos(ang) * r,
            s * 0.44 + math.sin(ang) * r,
          );
          if (i == 0) {
            estrela.moveTo(ponto.dx, ponto.dy);
          } else {
            estrela.lineTo(ponto.dx, ponto.dy);
          }
        }
        estrela.close();
        canvas.drawPath(estrela, cheio);
        canvas.drawLine(
          Offset(s * 0.34, s * 0.76),
          Offset(s * 0.66, s * 0.76),
          traco,
        );

      case IconePrincipal.lectio:
        // Degraus da Lectio Divina subindo até a chama.
        final degraus = Path()
          ..moveTo(s * 0.10, s * 0.90)
          ..lineTo(s * 0.34, s * 0.90)
          ..lineTo(s * 0.34, s * 0.72)
          ..lineTo(s * 0.56, s * 0.72)
          ..lineTo(s * 0.56, s * 0.54)
          ..lineTo(s * 0.78, s * 0.54)
          ..lineTo(s * 0.78, s * 0.36)
          ..lineTo(s * 0.92, s * 0.36);
        canvas.drawPath(degraus, traco);
        final chamaLectio = Path()
          ..moveTo(s * 0.66, s * 0.06)
          ..cubicTo(s * 0.78, s * 0.16, s * 0.80, s * 0.26, s * 0.73, s * 0.33)
          ..cubicTo(s * 0.68, s * 0.38, s * 0.63, s * 0.38, s * 0.59, s * 0.33)
          ..cubicTo(s * 0.52, s * 0.25, s * 0.56, s * 0.15, s * 0.66, s * 0.06)
          ..close();
        canvas.drawPath(chamaLectio, cheio);

      case IconePrincipal.exame:
        // Coração examinado à luz: contorno com a chama dentro.
        final coracao = Path()
          ..moveTo(s * 0.50, s * 0.88)
          ..cubicTo(s * 0.14, s * 0.62, s * 0.12, s * 0.34, s * 0.30, s * 0.22)
          ..cubicTo(s * 0.42, s * 0.14, s * 0.50, s * 0.22, s * 0.50, s * 0.30)
          ..cubicTo(s * 0.50, s * 0.22, s * 0.58, s * 0.14, s * 0.70, s * 0.22)
          ..cubicTo(s * 0.88, s * 0.34, s * 0.86, s * 0.62, s * 0.50, s * 0.88)
          ..close();
        canvas.drawPath(coracao, traco);
        final chamaExame = Path()
          ..moveTo(s * 0.50, s * 0.36)
          ..cubicTo(s * 0.60, s * 0.46, s * 0.61, s * 0.55, s * 0.55, s * 0.61)
          ..cubicTo(s * 0.51, s * 0.65, s * 0.48, s * 0.65, s * 0.45, s * 0.61)
          ..cubicTo(s * 0.39, s * 0.54, s * 0.42, s * 0.45, s * 0.50, s * 0.36)
          ..close();
        canvas.drawPath(chamaExame, cheio);

      case IconePrincipal.combate:
        // Escudo com a cruz: as armas simples.
        final escudo = Path()
          ..moveTo(s * 0.50, s * 0.08)
          ..cubicTo(s * 0.62, s * 0.16, s * 0.74, s * 0.18, s * 0.84, s * 0.18)
          ..lineTo(s * 0.84, s * 0.48)
          ..cubicTo(s * 0.84, s * 0.72, s * 0.68, s * 0.86, s * 0.50, s * 0.94)
          ..cubicTo(s * 0.32, s * 0.86, s * 0.16, s * 0.72, s * 0.16, s * 0.48)
          ..lineTo(s * 0.16, s * 0.18)
          ..cubicTo(s * 0.26, s * 0.18, s * 0.38, s * 0.16, s * 0.50, s * 0.08)
          ..close();
        canvas.drawPath(escudo, traco);
        canvas.drawLine(
          Offset(s * 0.50, s * 0.30),
          Offset(s * 0.50, s * 0.70),
          traco,
        );
        canvas.drawLine(
          Offset(s * 0.36, s * 0.44),
          Offset(s * 0.64, s * 0.44),
          traco,
        );

      case IconePrincipal.rotina:
        // Sol nascendo e lua: acordar e dormir.
        canvas.drawArc(
          Rect.fromCircle(center: Offset(s * 0.38, s * 0.58), radius: s * 0.22),
          math.pi,
          math.pi,
          false,
          traco,
        );
        for (var i = 0; i < 5; i++) {
          final ang = math.pi + i * math.pi / 4;
          canvas.drawLine(
            Offset(s * 0.38, s * 0.58) +
                Offset(math.cos(ang), math.sin(ang)) * s * 0.30,
            Offset(s * 0.38, s * 0.58) +
                Offset(math.cos(ang), math.sin(ang)) * s * 0.40,
            traco,
          );
        }
        canvas.drawLine(
          Offset(s * 0.06, s * 0.82),
          Offset(s * 0.70, s * 0.82),
          traco,
        );
        final lua = Path()
          ..moveTo(s * 0.86, s * 0.14)
          ..cubicTo(s * 0.70, s * 0.24, s * 0.66, s * 0.42, s * 0.76, s * 0.54)
          ..cubicTo(s * 0.82, s * 0.60, s * 0.90, s * 0.62, s * 0.94, s * 0.58)
          ..cubicTo(s * 0.84, s * 0.66, s * 0.68, s * 0.62, s * 0.60, s * 0.46)
          ..cubicTo(s * 0.53, s * 0.30, s * 0.66, s * 0.16, s * 0.86, s * 0.14)
          ..close();
        canvas.drawPath(lua, cheio);

      case IconePrincipal.catequese:
        // Tela de story com a chama e as barrinhas de progresso.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(s * 0.22, s * 0.06, s * 0.56, s * 0.88),
            Radius.circular(s * 0.14),
          ),
          traco,
        );
        canvas.drawLine(
          Offset(s * 0.34, s * 0.20),
          Offset(s * 0.48, s * 0.20),
          traco,
        );
        canvas.drawLine(
          Offset(s * 0.54, s * 0.20),
          Offset(s * 0.68, s * 0.20),
          Paint()
            ..color = cor.withValues(alpha: 0.45)
            ..style = PaintingStyle.stroke
            ..strokeWidth = s * 0.08
            ..strokeCap = StrokeCap.round,
        );
        final chamaCatequese = Path()
          ..moveTo(s * 0.50, s * 0.34)
          ..cubicTo(s * 0.64, s * 0.48, s * 0.66, s * 0.62, s * 0.58, s * 0.71)
          ..cubicTo(s * 0.53, s * 0.77, s * 0.47, s * 0.77, s * 0.42, s * 0.71)
          ..cubicTo(s * 0.34, s * 0.61, s * 0.38, s * 0.47, s * 0.50, s * 0.34)
          ..close();
        canvas.drawPath(chamaCatequese, cheio);

      case IconePrincipal.caminhoSanto:
        // Caminho em curva subindo até a auréola.
        final caminho = Path()
          ..moveTo(s * 0.18, s * 0.94)
          ..cubicTo(s * 0.18, s * 0.72, s * 0.62, s * 0.74, s * 0.62, s * 0.56)
          ..cubicTo(s * 0.62, s * 0.42, s * 0.44, s * 0.40, s * 0.48, s * 0.30);
        canvas.drawPath(caminho, traco);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(s * 0.52, s * 0.16),
            width: s * 0.56,
            height: s * 0.22,
          ),
          traco,
        );
        canvas.drawCircle(Offset(s * 0.18, s * 0.94), s * 0.055, cheio);
        canvas.drawCircle(Offset(s * 0.62, s * 0.56), s * 0.045, cheio);
    }
  }

  @override
  bool shouldRepaint(_IconePrincipalPainter old) =>
      old.icone != icone || old.cor != cor;
}
