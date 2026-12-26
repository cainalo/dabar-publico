import 'package:dabar/aprofundamento.dart';
import 'package:dabar/biblia.dart';
import 'package:dabar/biblia_marcacoes.dart';
import 'package:dabar/liturgia.dart';
import 'package:dabar/notificacoes_publico.dart';
import 'package:dabar/oracoes.dart';
import 'package:dabar/santos_base.dart';
import 'package:dabar/santos_completos.dart';
import 'package:dabar/screens.dart';
import 'package:dabar/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({});

  test('lectio do dia: ler, meditar, orar, contemplar', () async {
    final liturgia = liturgiaDoDia(DateTime(2026, 12, 25));
    final evangelho = evangelhoDoDia(liturgia);
    expect(evangelho, isNotNull);
    expect(evangelho!.referencia, contains('Jo 1'));
    final biblia = await Biblia.carregar();
    final versiculos = biblia.resolver(evangelho.referencia);
    expect(versiculos, isNotEmpty);
    final telas = lectioDoDia(liturgia, versiculos);
    expect(telas.length, 5);
    expect(telas[1].kicker, contains('L E R'));
    expect(telas[1].texto, contains(versiculos.first.texto.trim()));
    expect(telas[2].kicker, contains('M E D I T A R'));
    expect(telas[2].texto, liturgia.reflexao);
    expect(telas[3].kicker, contains('O R A R'));
    expect(telas[3].oracao, oracaoPaiNosso);
    expect(telas[4].kicker, contains('C O N T E M P L A R'));
    expect(telas[4].texto, liturgia.proposito);
  });

  test('exame guiado usa as perguntas do acervo e fecha em contrição', () {
    final telas = exameGuiado();
    expect(telas.length, perguntasExame.length + 2);
    final texto = telas.map((t) => t.texto).join(' ');
    expect(texto, contains('Onde Ele esteve hoje?'));
    expect(texto, contains('fechei a porta a Cristo'));
    expect(texto, contains('pensamentos'));
    expect(telas.last.oracao, oracaoAtoDeContricao);
  });

  test('combate: armas do artigo e orações só do catálogo', () {
    expect(armasCombate.map((a) => a.$1), [
      'Confissão',
      'Eucaristia',
      'Caridade escondida',
      'Oração da noite',
    ]);
    for (final oracao in oracoesCombate) {
      expect(oracoesConhecidas, contains(oracao));
    }
  });

  test('rotina manhã/noite só com oração do catálogo e voz gravada', () {
    final manha = rotinaManha(tempoPascal: false);
    expect(manha.last, oracaoAngelus);
    expect(rotinaManha(tempoPascal: true).last, oracaoReginaCaeli);
    for (final oracao in [...manha, ...rotinaNoite]) {
      expect(oracoesConhecidas, contains(oracao));
    }
  });

  test('catequese: artigo inteiro em stories, sem os segurados', () {
    expect(acervoPerfil.length, 17);
    for (final artigo in acervoPerfil) {
      final telas = catequeseDoArtigo(artigo);
      expect(telas.length, artigo.paragrafos.length + 1);
      for (var i = 0; i < artigo.paragrafos.length; i++) {
        expect(telas[i + 1].texto, artigo.paragrafos[i]);
      }
    }
    final ids = acervoPerfil.map((a) => a.id);
    expect(ids, isNot(contains('deus-se-fez-homem')));
    expect(ids, isNot(contains('a-palavra-se-fez-carne')));
    expect(ids, isNot(contains('sao-paulo-novo-arcebispo-dom-sergio')));
    // Um por dia, rodando o acervo inteiro sem repetir na volta.
    final volta = {
      for (var d = 0; d < acervoPerfil.length; d++)
        catequeseDoDia(
          acervoPerfil,
          DateTime(2027, 1, 1).add(Duration(days: d)),
        ).id,
    };
    expect(volta.length, acervoPerfil.length);
  });

  test('caminho do santo não repete bio, feed nem história', () {
    final info = santoInfoPorNome('São Francisco de Assis')!;
    final completo = santoCompletoPorNome(info.nome)!;
    final telas = caminhoDoSanto(
      nome: info.nome,
      info: info,
      completo: completo,
      propositoDoDia: 'Propósito de teste',
    );
    final cenas = completo.destaques.fold<int>(
      0,
      (soma, d) => soma + d.telas.length,
    );
    expect(telas.length, cenas + 2);
    final texto = telas.map((t) => t.texto).join('\n');
    expect(texto, isNot(contains(completo.bio)));
    for (final paragrafo in completo.historia) {
      expect(texto, isNot(contains(paragrafo)));
    }
    for (final post in completo.posts) {
      expect(texto, isNot(contains(post.texto)));
    }
    expect(telas.last.texto, 'Propósito de teste');
  });

  test('busca com várias palavras: frase exata primeiro', () {
    final biblia = Biblia([
      LivroBiblia(
        codigo: 'GEN',
        nome: 'Gênesis',
        abrev: 'Gn',
        capitulos: [
          ['No princípio Deus criou o céu e a terra.'],
          ['Deus disse: haja luz, e houve luz no princípio.'],
        ],
      ),
    ]);
    final busca = biblia.buscarTexto('no princípio Deus');
    expect(busca.total, 2);
    expect(busca.versiculos.first.capitulo, 1);
    expect(biblia.buscarTexto('princípio inexistente').total, 0);
    expect(biblia.indiceDoLivro('GEN'), 0);
  });

  test('marcações: filtrar por palavra/cor e agrupar por livro', () {
    MarcacaoVersiculo m(
      String livro,
      int capitulo,
      int numero, {
      CorMarcacao? cor,
      String nota = '',
      String texto = 'texto',
    }) => MarcacaoVersiculo(
      livroCodigo: livro,
      livroNome: livro,
      livroAbrev: livro,
      capitulo: capitulo,
      numero: numero,
      texto: texto,
      cor: cor,
      nota: nota,
    );
    final lista = [
      m('Lucas', 2, 19, cor: CorMarcacao.dourado, nota: 'guardava'),
      m('João', 1, 1, cor: CorMarcacao.azul),
      m('Lucas', 1, 38, cor: CorMarcacao.dourado),
    ];
    expect(filtrarMarcacoes(lista, busca: 'guardava').length, 1);
    expect(filtrarMarcacoes(lista, busca: 'joao').length, 1);
    expect(filtrarMarcacoes(lista, cor: CorMarcacao.dourado).length, 2);
    final grupos = agruparMarcacoesPorLivro(lista);
    expect(grupos.map((g) => g.$1), ['Lucas', 'João']);
    expect(grupos.first.$2.map((x) => x.capitulo), [1, 2]);
  });

  test('lembretes nascem desligados e planejam só os ligados', () {
    const prefs = PreferenciasLembretes();
    expect(planejarLembretes(prefs, agora: DateTime(2026, 12, 25, 6)), isEmpty);
    final ligadas = prefs
        .copiar(tipo: TipoLembrete.liturgia, ligado: true)
        .copiar(tipo: TipoLembrete.noite, ligado: true, hora: 22 * 60);
    final plano = planejarLembretes(
      ligadas,
      agora: DateTime(2026, 12, 25, 6),
      dias: 3,
    );
    expect(plano.length, 6);
    expect(plano.first.payload, 'liturgia');
    expect(plano.first.corpo, contains('Evangelho'));
    expect(plano.where((n) => n.payload == 'rotina:noite').length, 3);
    // Angelus vira Regina Caeli no Tempo Pascal (Páscoa 2027: 28/3).
    final pascal = textoLembrete(TipoLembrete.angelus, DateTime(2027, 4, 4));
    expect(pascal.$1, 'Regina Caeli');
  });

  testWidgets('ferramentas mostra tudo organizado', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(home: FerramentasScreen(store: ShemaStore(), aoIr: (_) {})),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('REZAR'), findsOneWidget);
    expect(find.text('Terço guiado'), findsOneWidget);
    expect(find.text('Exame da noite'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Lectio Divina'), findsOneWidget);
  });

  testWidgets('stories avançam e mostram a oração com Ouvir', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(home: ExameScreen(store: ShemaStore())),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Sonda-me, ó Deus'), findsOneWidget);
    expect(find.text('Ouvir'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    expect(find.textContaining('Onde Ele esteve hoje?'), findsOneWidget);
  });

  testWidgets('lembretes abrem desligados', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: LembretesScreen()));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Liturgia do dia'), findsOneWidget);
    expect(find.text('Orações da manhã'), findsOneWidget);
    expect(find.text('07:00'), findsOneWidget);
    final switches = tester.widgetList<Switch>(find.byType(Switch));
    expect(switches.every((s) => !s.value), isTrue);
  });
}
