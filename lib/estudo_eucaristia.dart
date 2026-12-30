/// Estudo completo da Eucaristia (Cainã, 2026-12-29): trilha
/// guiada em 12 etapas — origem, desenvolvimento histórico,
/// teologia, transubstanciação, celebração atual, forma de
/// comungar e requisitos — seguindo o caminho de documentos
/// pedido em 28/12/2026.
///
/// Honestidade de completude (regra da casa: documento da
/// Igreja só se completo, senão nada): os textos integrais
/// do Catecismo, dos concílios e das encíclicas têm tradução
/// protegida e NÃO são reproduzidos aqui como se fossem o
/// documento. Cada etapa é estudo guiado em palavras
/// próprias, com as referências exatas para ler o texto
/// integral na fonte oficial e citações curtas reais, com
/// fonte. Nada de citação inventada.
library;

import 'idioma.dart';

class SecaoEstudo {
  const SecaoEstudo(this.tituloPt, this.tituloEs, this.textoPt, this.textoEs);
  final String tituloPt;
  final String tituloEs;
  final String textoPt;
  final String textoEs;
  String get titulo => emEspanhol ? tituloEs : tituloPt;
  String get texto => emEspanhol ? textoEs : textoPt;
}

class EtapaEstudo {
  const EtapaEstudo({
    required this.id,
    required this.tituloPt,
    required this.tituloEs,
    required this.referencia,
    required this.referenciaEs,
    required this.minutos,
    required this.aberturaPt,
    required this.aberturaEs,
    required this.secoes,
    required this.repararPt,
    required this.repararEs,
    required this.citacaoPt,
    required this.citacaoEs,
    required this.citacaoFonte,
    required this.perguntaPt,
    required this.perguntaEs,
    required this.fontes,
  });

  final String id;
  final String tituloPt;
  final String tituloEs;

  /// Referência principal da etapa (igual nos dois idiomas).
  final String referencia;
  final String referenciaEs;
  final int minutos;
  final String aberturaPt;
  final String aberturaEs;
  final List<SecaoEstudo> secoes;
  final List<String> repararPt;
  final List<String> repararEs;
  final String citacaoPt;
  final String citacaoEs;
  final String citacaoFonte;
  final String perguntaPt;
  final String perguntaEs;

  /// Referências exatas para ler integral nas fontes.
  final List<String> fontes;

  String get titulo => emEspanhol ? tituloEs : tituloPt;
  String get referenciaLocal => emEspanhol ? referenciaEs : referencia;
  String get abertura => emEspanhol ? aberturaEs : aberturaPt;
  List<String> get reparar => emEspanhol ? repararEs : repararPt;
  String get citacao => emEspanhol ? citacaoEs : citacaoPt;
  String get pergunta => emEspanhol ? perguntaEs : perguntaPt;

  /// Corpo pesquisável nos dois idiomas (busca global).
  String get corpoBusca => [
    tituloPt,
    referencia,
    aberturaPt,
    for (final s in secoes) ...[s.tituloPt, s.textoPt],
    ...repararPt,
    citacaoPt,
    citacaoFonte,
    ...fontes,
    tituloEs,
    referenciaEs,
    aberturaEs,
    for (final s in secoes) ...[s.tituloEs, s.textoEs],
    ...repararEs,
    citacaoEs,
  ].join('\n');
}

const etapasEucaristia = <EtapaEstudo>[
  EtapaEstudo(
    id: 'mapa',
    tituloPt: 'Reconhecer Cristo no partir do pão',
    tituloEs: 'Reconocer a Cristo al partir el pan',
    referencia: 'Catecismo §§1322–1347',
    referenciaEs: 'Catecismo §§1322–1347',
    minutos: 15,
    aberturaPt:
        'Começamos pelo mapa inteiro em miniatura. O Catecismo abre o '
        'tratado da Eucaristia chamando-a fonte e ápice de toda a vida '
        'cristã (§1324) e apresenta, em poucas páginas, o que o '
        'sacramento é, os nomes que recebe, os sinais do pão e do '
        'vinho, a instituição na Última Ceia e a celebração da Igreja '
        'desde o princípio. Quem entende este mapa não se perde nas '
        'etapas seguintes.',
    aberturaEs:
        'Empezamos por el mapa entero en miniatura. El Catecismo abre '
        'el tratado de la Eucaristía llamándola fuente y cumbre de toda '
        'la vida cristiana (§1324) y presenta, en pocas páginas, qué es '
        'el sacramento, los nombres que recibe, los signos del pan y '
        'del vino, la institución en la Última Cena y la celebración de '
        'la Iglesia desde el principio. Quien entiende este mapa no se '
        'pierde en las etapas siguientes.',
    secoes: [
      SecaoEstudo(
        'Os nomes são um programa',
        'Los nombres son un programa',
        'Eucaristia, Ceia do Senhor, Fração do Pão, Memorial, Santo '
            'Sacrifício, Comunhão, Santa Missa (§§1328–1332): cada nome '
            'guarda um aspecto do mistério. Ação de graças ao Pai, '
            'banquete pascal, gesto de Emaús, presença do sacrifício da '
            'cruz, união com Cristo e com os irmãos, envio em missão. '
            'Nenhum nome sozinho esgota o sacramento; é por isso que '
            'toda discussão que reduz a Eucaristia a um só nome — só '
            'refeição, só símbolo, só sacrifício sem comunhão — perde '
            'alguma coisa essencial.',
        'Eucaristía, Cena del Señor, Fracción del Pan, Memorial, Santo '
            'Sacrificio, Comunión, Santa Misa (§§1328–1332): cada nombre '
            'guarda un aspecto del misterio. Acción de gracias al Padre, '
            'banquete pascual, gesto de Emaús, presencia del sacrificio '
            'de la cruz, unión con Cristo y con los hermanos, envío en '
            'misión. Ningún nombre solo agota el sacramento; por eso toda '
            'discusión que reduce la Eucaristía a un solo nombre —solo '
            'comida, solo símbolo, solo sacrificio sin comunión— pierde '
            'algo esencial.',
      ),
      SecaoEstudo(
        'Pão e vinho, sinais que falam',
        'Pan y vino, signos que hablan',
        'Antes de ser sacramento, pão e vinho já dizem muito: fruto da '
            'terra e do trabalho humano, alimento da vida cotidiana, '
            'sinal de festa e de aliança na Bíblia, do encontro de '
            'Melquisedec com Abraão ao maná no deserto (§§1333–1336). '
            'Jesus não escolheu sinais mudos: escolheu o alimento que '
            'sustenta e o vinho que alegra, para dizer que ele mesmo é '
            'o alimento da vida eterna. Os milagres da multiplicação '
            'dos pães preparam esse sinal; o discurso de João 6, que '
            'veremos na próxima etapa, revela o seu sentido.',
        'Antes de ser sacramento, el pan y el vino ya dicen mucho: '
            'fruto de la tierra y del trabajo humano, alimento de la '
            'vida cotidiana, signo de fiesta y de alianza en la Biblia, '
            'del encuentro de Melquisedec con Abrahán al maná en el '
            'desierto (§§1333–1336). Jesús no eligió signos mudos: '
            'eligió el alimento que sostiene y el vino que alegra, para '
            'decir que él mismo es el alimento de la vida eterna. Los '
            'milagros de la multiplicación de los panes preparan ese '
            'signo; el discurso de Juan 6, que veremos en la próxima '
            'etapa, revela su sentido.',
      ),
      SecaoEstudo(
        'Memorial não é lembrança',
        'Memorial no es recuerdo',
        '«Fazei isto em memória de mim» não pede apenas recordar um '
            'fato passado. No sentido bíblico, memorial é a celebração '
            'que torna presente, diante de Deus e da assembleia, a obra '
            'salvadora celebrada (§§1340–1341). Por isso a Igreja '
            'primitiva era «assídua à fração do pão» (At 2,42) e São '
            'Justino, por volta do ano 155, já descreve a missa de '
            'domingo com a estrutura que reconhecemos hoje: leituras, '
            'exortação, orações, pão e cálice, ação de graças, Amém do '
            'povo e distribuição também aos ausentes (§1345). A '
            'continuidade é verificável, não é uma invenção tardia.',
        '«Haced esto en memoria mía» no pide solo recordar un hecho '
            'pasado. En el sentido bíblico, memorial es la celebración '
            'que hace presente, ante Dios y la asamblea, la obra '
            'salvadora celebrada (§§1340–1341). Por eso la Iglesia '
            'primitiva era «asidua a la fracción del pan» (Hch 2,42) y '
            'san Justino, hacia el año 155, ya describe la misa del '
            'domingo con la estructura que reconocemos hoy: lecturas, '
            'exhortación, oraciones, pan y cáliz, acción de gracias, '
            'Amén del pueblo y distribución también a los ausentes '
            '(§1345). La continuidad es verificable, no es una invención '
            'tardía.',
      ),
    ],
    repararPt: [
      'Qual dos nomes do sacramento menos aparece na tua maneira de viver a missa?',
      'Memorial bíblico torna presente; lembrança só recorda. Guarda a distinção: ela volta em Trento.',
      'A estrutura da missa de Justino, no século II, já é a de hoje.',
    ],
    repararEs: [
      '¿Cuál de los nombres del sacramento aparece menos en tu manera de vivir la misa?',
      'El memorial bíblico hace presente; el recuerdo solo evoca. Guarda la distinción: vuelve en Trento.',
      'La estructura de la misa de Justino, en el siglo II, ya es la de hoy.',
    ],
    citacaoPt:
        '«Em síntese, a Eucaristia é o resumo e a súmula da nossa fé: a '
        'nossa maneira de pensar está de acordo com a Eucaristia; e, por '
        'sua vez, a Eucaristia confirma a nossa maneira de pensar.»',
    citacaoEs:
        '«En síntesis, la Eucaristía es el resumen y la suma de nuestra '
        'fe: nuestra manera de pensar está de acuerdo con la Eucaristía; '
        'y, a su vez, la Eucaristía confirma nuestra manera de pensar.»',
    citacaoFonte: 'Catecismo §1327, citando Santo Irineu',
    perguntaPt:
        'Se a Eucaristia é fonte e ápice da vida cristã, o que na tua '
        'semana nasce dela e o que nela desemboca?',
    perguntaEs:
        'Si la Eucaristía es fuente y cumbre de la vida cristiana, ¿qué '
        'en tu semana nace de ella y qué desemboca en ella?',
    fontes: [
      'Catecismo da Igreja Católica, §§1322–1347',
      'Atos dos Apóstolos 2,42-47',
      'São Justino, Primeira Apologia, 65–67 (citado no §1345)',
    ],
  ),
  EtapaEstudo(
    id: 'escritura',
    tituloPt: 'O Pão da Vida na Escritura',
    tituloEs: 'El Pan de Vida en la Escritura',
    referencia: 'João 6 · Mt 26 · 1Cor 10–11',
    referenciaEs: 'Juan 6 · Mt 26 · 1Cor 10–11',
    minutos: 25,
    aberturaPt:
        'Antes dos Padres e dos concílios, a Escritura. Três lugares '
        'sustentam tudo: o discurso do Pão da Vida em João 6, as '
        'palavras da instituição na Última Ceia e o ensino de São '
        'Paulo aos coríntios. Lê João 6 inteiro, devagar, na página da '
        'Bíblia deste app, antes de seguir: é o texto que escandalizou '
        'os discípulos e continua a decidir a fé eucarística.',
    aberturaEs:
        'Antes de los Padres y de los concilios, la Escritura. Tres '
        'lugares sostienen todo: el discurso del Pan de Vida en Juan 6, '
        'las palabras de la institución en la Última Cena y la enseñanza '
        'de san Pablo a los corintios. Lee Juan 6 entero, despacio, en '
        'la página de la Biblia de esta app, antes de seguir: es el '
        'texto que escandalizó a los discípulos y sigue decidiendo la fe '
        'eucarística.',
    secoes: [
      SecaoEstudo(
        'João 6: comer a carne, beber o sangue',
        'Juan 6: comer la carne, beber la sangre',
        'O discurso começa com o maná e termina com uma promessa que '
            'muitos acharam dura demais: «se não comerdes a carne do '
            'Filho do Homem e não beberdes o seu sangue, não tereis a '
            'vida em vós» (Jo 6,53). Jesus não suaviza quando os '
            'discípulos murmuram nem quando muitos se retiram; pergunta '
            'aos Doze se também querem ir embora, e Pedro responde com '
            'a confissão de fé (Jo 6,66-69). A leitura católica sempre '
            'viu aqui mais que metáfora da fé: a fé é a porta, mas o '
            'dom prometido é a própria carne dada «pela vida do mundo» '
            '(Jo 6,51).',
        'El discurso empieza con el maná y termina con una promesa que '
            'muchos encontraron demasiado dura: «si no coméis la carne '
            'del Hijo del Hombre y no bebéis su sangre, no tenéis vida '
            'en vosotros» (Jn 6,53). Jesús no suaviza cuando los '
            'discípulos murmuran ni cuando muchos se retiran; pregunta a '
            'los Doce si también quieren irse, y Pedro responde con la '
            'confesión de fe (Jn 6,66-69). La lectura católica siempre '
            'vio aquí más que una metáfora de la fe: la fe es la puerta, '
            'pero el don prometido es la propia carne dada «por la vida '
            'del mundo» (Jn 6,51).',
      ),
      SecaoEstudo(
        'A instituição: isto é o meu corpo',
        'La institución: esto es mi cuerpo',
        'Na Última Ceia, dentro da Páscoa judaica, Jesus toma o pão, '
            'dá graças, parte e diz: «Tomai, comei: isto é o meu '
            'corpo»; e do cálice: «isto é o meu sangue da aliança, '
            'derramado por muitos para remissão dos pecados» (Mt '
            '26,26-28; Mc 14,22-24; Lc 22,19-20). Lucas e Paulo '
            'acrescentam a ordem: «fazei isto em memória de mim». As '
            'palavras são de aliança e de sacrifício: o corpo entregue '
            'e o sangue derramado antecipam, no sinal sacramental, a '
            'entrega da cruz no dia seguinte. A Igreja não inventou o '
            'rito: recebeu-o com as palavras que o constituem.',
        'En la Última Cena, dentro de la Pascua judía, Jesús toma el '
            'pan, da gracias, lo parte y dice: «Tomad, comed: esto es mi '
            'cuerpo»; y del cáliz: «esto es mi sangre de la alianza, '
            'derramada por muchos para el perdón de los pecados» (Mt '
            '26,26-28; Mc 14,22-24; Lc 22,19-20). Lucas y Pablo añaden '
            'la orden: «haced esto en memoria mía». Las palabras son de '
            'alianza y de sacrificio: el cuerpo entregado y la sangre '
            'derramada anticipan, en el signo sacramental, la entrega de '
            'la cruz al día siguiente. La Iglesia no inventó el rito: lo '
            'recibió con las palabras que lo constituyen.',
      ),
      SecaoEstudo(
        'Paulo: comunhão e discernimento',
        'Pablo: comunión y discernimiento',
        'São Paulo transmite o que recebeu (1Cor 11,23-26) e tira duas '
            'consequências. Primeira: o cálice e o pão são comunhão com '
            'o sangue e o corpo de Cristo, e quem come do único pão '
            'forma um só corpo (1Cor 10,16-17) — a Eucaristia faz a '
            'Igreja. Segunda: comer e beber sem discernir o corpo é '
            'comer e beber a própria condenação; por isso, «examine-se '
            'cada um a si mesmo» antes de comer (1Cor 11,27-29). '
            'Presença real, unidade eclesial e exigência moral nascem '
            'juntas, no mesmo texto apostólico.',
        'San Pablo transmite lo que recibió (1Cor 11,23-26) y saca dos '
            'consecuencias. Primera: el cáliz y el pan son comunión con '
            'la sangre y el cuerpo de Cristo, y quienes comen del único '
            'pan forman un solo cuerpo (1Cor 10,16-17): la Eucaristía '
            'hace la Iglesia. Segunda: comer y beber sin discernir el '
            'cuerpo es comer y beber la propia condenación; por eso, '
            '«examínese cada uno a sí mismo» antes de comer (1Cor '
            '11,27-29). Presencia real, unidad eclesial y exigencia '
            'moral nacen juntas, en el mismo texto apostólico.',
      ),
    ],
    repararPt: [
      'Jesus não corrige os que se escandalizam em João 6: deixa-os ir e pergunta aos Doze.',
      'As palavras da instituição são de aliança e sacrifício, não de simples recordação.',
      'Em Paulo, presença real e exame de consciência vêm no mesmo fôlego.',
    ],
    repararEs: [
      'Jesús no corrige a los que se escandalizan en Juan 6: los deja ir y pregunta a los Doce.',
      'Las palabras de la institución son de alianza y sacrificio, no de simple recuerdo.',
      'En Pablo, presencia real y examen de conciencia vienen en el mismo aliento.',
    ],
    citacaoPt:
        '«Eu sou o pão vivo que desceu do céu; se alguém comer deste '
        'pão, viverá eternamente; e o pão que eu darei é a minha carne, '
        'pela vida do mundo.»',
    citacaoEs:
        '«Yo soy el pan vivo bajado del cielo; si uno come de este pan, '
        'vivirá para siempre; y el pan que yo daré es mi carne, por la '
        'vida del mundo.»',
    citacaoFonte: 'João 6,51',
    perguntaPt:
        'Com Pedro, consegues dizer «a quem iremos? Tu tens palavras de '
        'vida eterna» diante do que não compreendes de todo?',
    perguntaEs:
        'Con Pedro, ¿puedes decir «¿a quién vamos a ir? Tú tienes '
        'palabras de vida eterna» ante lo que no comprendes del todo?',
    fontes: [
      'João 6,22-71',
      'Mateus 26,26-29 · Marcos 14,22-25 · Lucas 22,14-20',
      '1 Coríntios 10,16-17 e 11,23-29',
      'Catecismo §§1336–1340',
    ],
  ),
  EtapaEstudo(
    id: 'primitiva',
    tituloPt: 'A Igreja primitiva celebra',
    tituloEs: 'La Iglesia primitiva celebra',
    referencia: 'Didaqué 9–10 · Justino, Apologia 65–67',
    referenciaEs: 'Didajé 9–10 · Justino, Apología 65–67',
    minutos: 20,
    aberturaPt:
        'Os primeiros séculos não têm tratados sistemáticos sobre a '
        'Eucaristia: têm a celebração descrita por quem a vivia. A '
        'Didaqué, a Primeira Apologia de São Justino e as cartas de '
        'Santo Inácio de Antioquia mostram uma fé já inteira — ação de '
        'graças, presença real, unidade da Igreja e disciplina de '
        'admissão à comunhão — antes de qualquer controvérsia.',
    aberturaEs:
        'Los primeros siglos no tienen tratados sistemáticos sobre la '
        'Eucaristía: tienen la celebración descrita por quienes la '
        'vivían. La Didajé, la Primera Apología de san Justino y las '
        'cartas de san Ignacio de Antioquía muestran una fe ya entera '
        '—acción de gracias, presencia real, unidad de la Iglesia y '
        'disciplina de admisión a la comunión— antes de cualquier '
        'controversia.',
    secoes: [
      SecaoEstudo(
        'Didaqué: ação de graças e unidade',
        'Didajé: acción de gracias y unidad',
        'A Didaqué, manual cristão do fim do século I ou início do II, '
            'traz as orações de ação de graças sobre o cálice e o pão '
            'partido (caps. 9–10) e manda reunir-se no dia do Senhor '
            'para partir o pão e dar graças, confessando antes as '
            'faltas, «para que o vosso sacrifício seja puro» (cap. 14, '
            'citando Malaquias 1,11). A imagem do pão é eclesial: como '
            'o grão disperso nos montes se reúne num só pão, assim a '
            'Igreja se reúne dos confins da terra. E já há fronteira: '
            'só come e bebe quem foi batizado no nome do Senhor.',
        'La Didajé, manual cristiano de finales del siglo I o comienzos '
            'del II, trae las oraciones de acción de gracias sobre el '
            'cáliz y el pan partido (caps. 9–10) y manda reunirse en el '
            'día del Señor para partir el pan y dar gracias, confesando '
            'antes las faltas, «para que vuestro sacrificio sea puro» '
            '(cap. 14, citando Malaquías 1,11). La imagen del pan es '
            'eclesial: como el grano disperso en los montes se reúne en '
            'un solo pan, así la Iglesia se reúne desde los confines de '
            'la tierra. Y ya hay frontera: solo come y bebe quien ha '
            'sido bautizado en el nombre del Señor.',
      ),
      SecaoEstudo(
        'Justino: a missa do século II',
        'Justino: la misa del siglo II',
        'São Justino, filósofo e mártir, descreve ao imperador, por '
            'volta de 155, o que os cristãos fazem: no dia do sol, '
            'todos se reúnem, leem-se as memórias dos apóstolos e os '
            'profetas, o presidente exorta, fazem-se orações comuns, '
            'trazem-se pão, vinho e água, o presidente eleva a ação de '
            'graças, o povo responde Amém, distribui-se a cada um e '
            'leva-se aos ausentes pelos diáconos; quem tem posses ajuda '
            'os necessitados (Apologia 65–67). E explica o que se '
            'recebe: não é pão comum nem bebida comum, mas a carne e o '
            'sangue de Jesus encarnado, alimento «eucaristizado» pela '
            'palavra de oração que vem dele.',
        'San Justino, filósofo y mártir, describe al emperador, hacia '
            '155, lo que hacen los cristianos: en el día del sol, todos '
            'se reúnen, se leen las memorias de los apóstoles y los '
            'profetas, el presidente exhorta, se hacen oraciones '
            'comunes, se traen pan, vino y agua, el presidente eleva la '
            'acción de gracias, el pueblo responde Amén, se distribuye a '
            'cada uno y se lleva a los ausentes por los diáconos; quien '
            'tiene bienes ayuda a los necesitados (Apología 65–67). Y '
            'explica lo que se recibe: no es pan común ni bebida común, '
            'sino la carne y la sangre de Jesús encarnado, alimento '
            '«eucaristizado» por la palabra de oración que viene de él.',
      ),
      SecaoEstudo(
        'Inácio: remédio de imortalidade',
        'Ignacio: remedio de inmortalidad',
        'Santo Inácio de Antioquia, a caminho do martírio por volta de '
            '107, escreve aos efésios que a Eucaristia é «remédio de '
            'imortalidade, antídoto para não morrer, mas viver para '
            'sempre em Jesus Cristo». Aos esmirnenses, denuncia os que '
            'se afastam da Eucaristia por não confessarem que ela é a '
            'carne do Salvador que sofreu por nós (Esmirnenses 7). E '
            'insiste na unidade: uma só Eucaristia, um só altar, um só '
            'bispo com o presbitério e os diáconos. Presença real e '
            'unidade visível da Igreja nascem juntas também aqui.',
        'San Ignacio de Antioquía, camino del martirio hacia 107, '
            'escribe a los efesios que la Eucaristía es «remedio de '
            'inmortalidad, antídoto para no morir, sino vivir para '
            'siempre en Jesucristo». A los esmirniotas denuncia a '
            'quienes se apartan de la Eucaristía por no confesar que es '
            'la carne del Salvador que sufrió por nosotros (Esmirniotas '
            '7). E insiste en la unidad: una sola Eucaristía, un solo '
            'altar, un solo obispo con el presbiterio y los diáconos. '
            'Presencia real y unidad visible de la Iglesia nacen juntas '
            'también aquí.',
      ),
    ],
    repararPt: [
      'Na Didaqué, confessar as faltas vem antes de partir o pão: sacrifício puro.',
      'Justino liga liturgia e caridade: a coleta pelos pobres faz parte da missa.',
      'Inácio chama a Eucaristia de remédio: recebe-se para viver, não como prêmio de perfeição.',
    ],
    repararEs: [
      'En la Didajé, confesar las faltas viene antes de partir el pan: sacrificio puro.',
      'Justino une liturgia y caridad: la colecta por los pobres forma parte de la misa.',
      'Ignacio llama a la Eucaristía remedio: se recibe para vivir, no como premio de perfección.',
    ],
    citacaoPt:
        '«Graças te damos, Pai santo, pelo teu santo nome, que fizeste '
        'habitar nos nossos corações.»',
    citacaoEs:
        '«Te damos gracias, Padre santo, por tu santo nombre, que '
        'hiciste habitar en nuestros corazones.»',
    citacaoFonte: 'Didaqué 10',
    perguntaPt:
        'A tua missa de domingo se parece com a de Justino — Palavra, '
        'ação de graças, comunhão e caridade juntas?',
    perguntaEs:
        '¿Tu misa del domingo se parece a la de Justino: Palabra, '
        'acción de gracias, comunión y caridad juntas?',
    fontes: [
      'Didaqué 9–10 e 14',
      'São Justino, Primeira Apologia 65–67',
      'Santo Inácio de Antioquia, Aos Efésios 20; Aos Esmirnenses 7–8',
      'Catecismo §§1342–1347',
    ],
  ),
  EtapaEstudo(
    id: 'padres',
    tituloPt: 'Os Padres: sacrifício e presença',
    tituloEs: 'Los Padres: sacrificio y presencia',
    referencia: 'Irineu · Cipriano · Agostinho',
    referenciaEs: 'Ireneo · Cipriano · Agustín',
    minutos: 25,
    aberturaPt:
        'Entre os séculos II e V, os Padres aprofundam o que a Igreja '
        'celebrava: a Eucaristia como sacrifício da Nova Aliança, '
        'presença verdadeira do corpo e do sangue, e sinal que faz a '
        'unidade do Corpo de Cristo. Irineu contra os gnósticos, '
        'Cipriano sobre o cálice, Agostinho sobre o sinal e a coisa '
        'significada: três vozes que a teologia posterior nunca deixou '
        'de ouvir.',
    aberturaEs:
        'Entre los siglos II y V, los Padres profundizan lo que la '
        'Iglesia celebraba: la Eucaristía como sacrificio de la Nueva '
        'Alianza, presencia verdadera del cuerpo y de la sangre, y '
        'signo que hace la unidad del Cuerpo de Cristo. Ireneo contra '
        'los gnósticos, Cipriano sobre el cáliz, Agustín sobre el signo '
        'y la cosa significada: tres voces que la teología posterior '
        'nunca dejó de escuchar.',
    secoes: [
      SecaoEstudo(
        'Irineu: o pão que recebe a invocação',
        'Ireneo: el pan que recibe la invocación',
        'Contra os gnósticos, que desprezavam a carne, Santo Irineu '
            'argumenta a partir da Eucaristia: o pão da terra, ao '
            'receber a invocação de Deus, já não é pão comum, mas '
            'Eucaristia, composta de duas realidades, terrena e '
            'celeste; assim também os nossos corpos, ao receberem a '
            'Eucaristia, já não são corruptíveis, pois têm a esperança '
            'da ressurreição (Contra as Heresias IV,18). E a Igreja '
            'oferece a Deus as primícias da criação, não porque Deus '
            'precise, mas para não sermos ingratos (IV,17). A matéria '
            'não é obstáculo à graça: é o seu caminho.',
        'Contra los gnósticos, que despreciaban la carne, san Ireneo '
            'argumenta desde la Eucaristía: el pan de la tierra, al '
            'recibir la invocación de Dios, ya no es pan común, sino '
            'Eucaristía, compuesta de dos realidades, terrena y '
            'celeste; así también nuestros cuerpos, al recibir la '
            'Eucaristía, ya no son corruptibles, pues tienen la '
            'esperanza de la resurrección (Contra las Herejías IV,18). Y '
            'la Iglesia ofrece a Dios las primicias de la creación, no '
            'porque Dios lo necesite, sino para no ser ingratos (IV,17). '
            'La materia no es obstáculo para la gracia: es su camino.',
      ),
      SecaoEstudo(
        'Cipriano: o cálice do Senhor',
        'Cipriano: el cáliz del Señor',
        'São Cipriano de Cartago, no século III, escreve a Carta 63 '
            'contra o costume de oferecer só água no cálice: deve-se '
            'fazer o que o Senhor fez, vinho misturado com água, porque '
            'o cálice do Senhor não é outra coisa senão o seu sangue, e '
            'o sacerdote age em lugar de Cristo ao repetir o gesto da '
            'Ceia. A carta é um dos testemunhos mais antigos e claros '
            'de duas convicções: a Eucaristia é sacrifício oferecido '
            'pela Igreja e o ministro não inventa o rito, obedece à '
            'tradição recebida do Senhor.',
        'San Cipriano de Cartago, en el siglo III, escribe la Carta 63 '
            'contra la costumbre de ofrecer solo agua en el cáliz: hay '
            'que hacer lo que el Señor hizo, vino mezclado con agua, '
            'porque el cáliz del Señor no es otra cosa que su sangre, y '
            'el sacerdote actúa en lugar de Cristo al repetir el gesto '
            'de la Cena. La carta es uno de los testimonios más antiguos '
            'y claros de dos convicciones: la Eucaristía es sacrificio '
            'ofrecido por la Iglesia y el ministro no inventa el rito, '
            'obedece a la tradición recibida del Señor.',
      ),
      SecaoEstudo(
        'Agostinho: sede o que vedes',
        'Agustín: sed lo que veis',
        'Santo Agostinho, nos Sermões 227 e 272, pregados aos '
            'neófitos, explica o sacramento pela gramática do sinal: o '
            'pão sobre o altar é o corpo de Cristo, e o que a assembleia '
            'é chamada a ser é também corpo de Cristo. «Sede o que '
            'vedes e recebei o que sois»: um só pão feito de muitos '
            'grãos, um só corpo feito de muitos membros. Sinal, para '
            'Agostinho, não quer dizer fingimento: o sacramento '
            'significa e realiza, e o seu fruto próprio é a unidade e a '
            'caridade da Igreja. Quem recebe o sinal da unidade e vive '
            'dividido recebe contra si o testemunho do próprio sinal.',
        'San Agustín, en los Sermones 227 y 272, predicados a los '
            'neófitos, explica el sacramento con la gramática del signo: '
            'el pan sobre el altar es el cuerpo de Cristo, y lo que la '
            'asamblea es llamada a ser es también cuerpo de Cristo. «Sed '
            'lo que veis y recibid lo que sois»: un solo pan hecho de '
            'muchos granos, un solo cuerpo hecho de muchos miembros. '
            'Signo, para Agustín, no quiere decir fingimiento: el '
            'sacramento significa y realiza, y su fruto propio es la '
            'unidad y la caridad de la Iglesia. Quien recibe el signo de '
            'la unidad y vive dividido recibe contra sí el testimonio '
            'del propio signo.',
      ),
    ],
    repararPt: [
      'Irineu: se o pão comum se torna Eucaristia, o corpo que a recebe tem esperança de ressurreição.',
      'Cipriano: o sacerdote faz o que Cristo fez; a tradição manda no rito, não o gosto do ministro.',
      'Agostinho: o fruto da comunhão é a unidade; comungar e dividir-se contradiz o sinal.',
    ],
    repararEs: [
      'Ireneo: si el pan común se vuelve Eucaristía, el cuerpo que la recibe tiene esperanza de resurrección.',
      'Cipriano: el sacerdote hace lo que Cristo hizo; la tradición manda en el rito, no el gusto del ministro.',
      'Agustín: el fruto de la comunión es la unidad; comulgar y dividirse contradice el signo.',
    ],
    citacaoPt: '«Sede o que vedes e recebei o que sois.»',
    citacaoEs: '«Sed lo que veis y recibid lo que sois.»',
    citacaoFonte: 'Santo Agostinho, Sermão 272',
    perguntaPt:
        'A tua comunhão tem produzido unidade e caridade concretas, ou '
        'fica só no momento da missa?',
    perguntaEs:
        '¿Tu comunión ha producido unidad y caridad concretas, o se '
        'queda solo en el momento de la misa?',
    fontes: [
      'Santo Irineu, Contra as Heresias IV,17–18 e V,2',
      'São Cipriano, Carta 63',
      'Santo Agostinho, Sermões 227 e 272',
    ],
  ),
  EtapaEstudo(
    id: 'medieval',
    tituloPt: 'A controvérsia medieval',
    tituloEs: 'La controversia medieval',
    referencia: 'Pascásio · Ratramno · IV Latrão 1215',
    referenciaEs: 'Pascasio · Ratramno · IV Letrán 1215',
    minutos: 20,
    aberturaPt:
        'Na Idade Média, a pergunta muda: já não é só «o que '
        'celebramos?», mas «como Cristo está presente?». A discussão '
        'entre Pascásio Radberto e Ratramno, no século IX, e a crise '
        'de Berengário, no XI, obrigaram a Igreja a precisar a '
        'linguagem. O IV Concílio de Latrão, em 1215, consagra a '
        'palavra que ficará: transubstanciação.',
    aberturaEs:
        'En la Edad Media, la pregunta cambia: ya no es solo «¿qué '
        'celebramos?», sino «¿cómo está Cristo presente?». La discusión '
        'entre Pascasio Radberto y Ratramno, en el siglo IX, y la crisis '
        'de Berengario, en el XI, obligaron a la Iglesia a precisar el '
        'lenguaje. El IV Concilio de Letrán, en 1215, consagra la '
        'palabra que quedará: transubstanciación.',
    secoes: [
      SecaoEstudo(
        'Pascásio e Ratramno: verdade e figura',
        'Pascasio y Ratramno: verdad y figura',
        'Pascásio Radberto, em «Sobre o corpo e o sangue do Senhor» '
            '(831), afirma com força que o corpo recebido no altar é o '
            'mesmo nascido de Maria. Ratramno, respondendo ao rei '
            'Carlos, o Calvo, distingue verdade e figura: o corpo está '
            'presente de modo espiritual e sacramental, não do modo '
            'carnal e sensível do corpo histórico. Lidos hoje, os dois '
            'guardam metades da verdade: identidade real do dom e modo '
            'sacramental da presença. A teologia posterior precisará '
            'dizer as duas coisas juntas, sem cair nem no materialismo '
            'grosseiro nem no simbolismo vazio.',
        'Pascasio Radberto, en «Sobre el cuerpo y la sangre del Señor» '
            '(831), afirma con fuerza que el cuerpo recibido en el '
            'altar es el mismo nacido de María. Ratramno, respondiendo '
            'al rey Carlos el Calvo, distingue verdad y figura: el '
            'cuerpo está presente de modo espiritual y sacramental, no '
            'del modo carnal y sensible del cuerpo histórico. Leídos '
            'hoy, los dos guardan mitades de la verdad: identidad real '
            'del don y modo sacramental de la presencia. La teología '
            'posterior necesitará decir las dos cosas juntas, sin caer '
            'ni en el materialismo grosero ni en el simbolismo vacío.',
      ),
      SecaoEstudo(
        'Berengário e a reação da Igreja',
        'Berengario y la reacción de la Iglesia',
        'No século XI, Berengário de Tours ensinou que pão e vinho '
            'permanecem na sua substância e que o corpo de Cristo está '
            'presente só espiritualmente para a fé de quem comunga. A '
            'Igreja reagiu em vários sínodos e exigiu dele profissões de '
            'fé que afirmassem a conversão real do pão e do vinho. O '
            'episódio mostra o critério em jogo: se nada muda no dom '
            'oferecido e tudo depende da fé de quem recebe, as palavras '
            '«isto é o meu corpo» deixam de ser verdadeiras sobre o que '
            'está no altar. A fé reconhece a presença; não a fabrica.',
        'En el siglo XI, Berengario de Tours enseñó que el pan y el '
            'vino permanecen en su sustancia y que el cuerpo de Cristo '
            'está presente solo espiritualmente para la fe de quien '
            'comulga. La Iglesia reaccionó en varios sínodos y le exigió '
            'profesiones de fe que afirmaran la conversión real del pan '
            'y del vino. El episodio muestra el criterio en juego: si '
            'nada cambia en el don ofrecido y todo depende de la fe de '
            'quien recibe, las palabras «esto es mi cuerpo» dejan de ser '
            'verdaderas sobre lo que está en el altar. La fe reconoce la '
            'presencia; no la fabrica.',
      ),
      SecaoEstudo(
        'IV Latrão: transubstanciação',
        'IV Letrán: transubstanciación',
        'O cânone 1 do IV Concílio de Latrão (1215), na profissão de '
            'fé «Firmiter», confessa que no sacramento do altar o corpo '
            'e o sangue de Cristo estão verdadeiramente contidos sob as '
            'espécies do pão e do vinho, «transubstanciados o pão no '
            'corpo e o vinho no sangue» pelo poder divino. A palavra é '
            'nova, a fé é antiga: o que muda é a substância, aquilo que '
            'a coisa é; o que permanece são os acidentes, aquilo que os '
            'sentidos alcançam — cor, sabor, quantidade. É a gramática '
            'que Tomás de Aquino, na próxima etapa, levará à precisão '
            'máxima.',
        'El canon 1 del IV Concilio de Letrán (1215), en la profesión '
            'de fe «Firmiter», confiesa que en el sacramento del altar '
            'el cuerpo y la sangre de Cristo están verdaderamente '
            'contenidos bajo las especies del pan y del vino, '
            '«transubstanciados el pan en el cuerpo y el vino en la '
            'sangre» por el poder divino. La palabra es nueva, la fe es '
            'antigua: lo que cambia es la sustancia, aquello que la cosa '
            'es; lo que permanece son los accidentes, aquello que los '
            'sentidos alcanzan: color, sabor, cantidad. Es la gramática '
            'que Tomás de Aquino, en la próxima etapa, llevará a la '
            'precisión máxima.',
      ),
    ],
    repararPt: [
      'Pascásio guarda a identidade do dom; Ratramno, o modo sacramental. A fé precisa dos dois.',
      'A presença não depende da fé de quem comunga: a fé reconhece, não fabrica.',
      'Transubstanciação nomeia a mudança de substância com permanência dos acidentes.',
    ],
    repararEs: [
      'Pascasio guarda la identidad del don; Ratramno, el modo sacramental. La fe necesita los dos.',
      'La presencia no depende de la fe de quien comulga: la fe reconoce, no fabrica.',
      'Transubstanciación nombra el cambio de sustancia con permanencia de los accidentes.',
    ],
    citacaoPt:
        '«Transubstanciados o pão no corpo e o vinho no sangue pelo '
        'poder divino.»',
    citacaoEs:
        '«Transubstanciados el pan en el cuerpo y el vino en la sangre '
        'por el poder divino.»',
    citacaoFonte: 'IV Concílio de Latrão, cânone 1 (1215)',
    perguntaPt:
        'Consigues confessar as duas coisas juntas: presença verdadeira '
        'e modo sacramental, sem reduzir uma à outra?',
    perguntaEs:
        '¿Puedes confesar las dos cosas juntas: presencia verdadera y '
        'modo sacramental, sin reducir una a la otra?',
    fontes: [
      'Pascásio Radberto, Sobre o corpo e o sangue do Senhor (831)',
      'Ratramno de Corbie, Sobre o corpo e o sangue do Senhor',
      'IV Concílio de Latrão, cânone 1 «Firmiter» (1215)',
      'Catecismo §§1373–1377',
    ],
  ),
  EtapaEstudo(
    id: 'tomas',
    tituloPt: 'Tomás de Aquino: a teologia precisa',
    tituloEs: 'Tomás de Aquino: la teología precisa',
    referencia: 'Suma Teológica III, qq. 73–83',
    referenciaEs: 'Suma Teológica III, qq. 73–83',
    minutos: 30,
    aberturaPt:
        'Santo Tomás trata da Eucaristia em onze questões da Suma '
        'Teológica (III, qq. 73–83), além de compor o ofício de Corpus '
        'Christi com hinos como o «Adoro te devote» e o «Tantum '
        'ergo». Não é preciso ler tudo de uma vez: esta etapa dá o '
        'mapa questão a questão, para saberes onde cada resposta mora.',
    aberturaEs:
        'Santo Tomás trata de la Eucaristía en once cuestiones de la '
        'Suma Teológica (III, qq. 73–83), además de componer el oficio '
        'de Corpus Christi con himnos como el «Adoro te devote» y el '
        '«Tantum ergo». No hace falta leerlo todo de una vez: esta '
        'etapa da el mapa cuestión a cuestión, para que sepas dónde '
        'vive cada respuesta.',
    secoes: [
      SecaoEstudo(
        'O sacramento e a matéria (qq. 73–74)',
        'El sacramento y la materia (qq. 73–74)',
        'A q. 73 pergunta o que a Eucaristia é: sacramento da unidade '
            'da Igreja, memorial da paixão, alimento espiritual que '
            'sustenta a vida da graça como o alimento sustenta o corpo. '
            'A q. 74 trata da matéria: pão de trigo e vinho de uva, '
            'com um pouco de água misturada, porque foi isso que Cristo '
            'tomou e porque o sinal precisa ser alimento verdadeiro. A '
            'Igreja não pode trocar a matéria por outra mais '
            'conveniente: o sacramento é recebido, não desenhado.',
        'La q. 73 pregunta qué es la Eucaristía: sacramento de la '
            'unidad de la Iglesia, memorial de la pasión, alimento '
            'espiritual que sostiene la vida de la gracia como el '
            'alimento sostiene el cuerpo. La q. 74 trata de la materia: '
            'pan de trigo y vino de uva, con un poco de agua mezclada, '
            'porque eso fue lo que Cristo tomó y porque el signo debe '
            'ser alimento verdadero. La Iglesia no puede cambiar la '
            'materia por otra más conveniente: el sacramento se recibe, '
            'no se diseña.',
      ),
      SecaoEstudo(
        'A conversão e o modo da presença (qq. 75–77)',
        'La conversión y el modo de la presencia (qq. 75–77)',
        'O coração está nas qq. 75–77. A q. 75 defende a conversão de '
            'toda a substância do pão no corpo de Cristo e de toda a '
            'substância do vinho no seu sangue — transubstanciação —, '
            'rejeitando tanto a permanência da substância do pão quanto '
            'a sua aniquilação: ela se converte. A q. 76 explica o modo: '
            'Cristo está presente por concomitância todo em cada '
            'espécie e todo em cada parte da espécie, não como um corpo '
            'num lugar, medido pelas dimensões do pão. A q. 77 trata '
            'dos acidentes que permanecem sem o seu sujeito natural, '
            'sustentados pelo poder divino, e que podem nutrir e '
            'corromper-se como antes.',
        'El corazón está en las qq. 75–77. La q. 75 defiende la '
            'conversión de toda la sustancia del pan en el cuerpo de '
            'Cristo y de toda la sustancia del vino en su sangre '
            '—transubstanciación—, rechazando tanto la permanencia de '
            'la sustancia del pan como su aniquilación: se convierte. '
            'La q. 76 explica el modo: Cristo está presente por '
            'concomitancia todo en cada especie y todo en cada parte de '
            'la especie, no como un cuerpo en un lugar, medido por las '
            'dimensiones del pan. La q. 77 trata de los accidentes que '
            'permanecen sin su sujeto natural, sostenidos por el poder '
            'divino, y que pueden nutrir y corromperse como antes.',
      ),
      SecaoEstudo(
        'Forma, ministro, efeitos e rito (qq. 78–83)',
        'Forma, ministro, efectos y rito (qq. 78–83)',
        'A q. 78 trata das palavras da consagração, ditas pelo '
            'sacerdote na pessoa de Cristo. A q. 79, dos efeitos: '
            'aumento da graça e da caridade, perdão dos pecados veniais, '
            'preservação dos mortais, penhor da glória futura. A q. 80, '
            'do uso: quem pode comungar e com que disposições — aqui '
            'mora a doutrina do exame e do estado de graça. A q. 81 '
            'pergunta como Cristo comungou na Ceia; a q. 82, quem é o '
            'ministro e o que acontece com sacerdote em pecado ou '
            'herege; a q. 83, o rito da celebração e o seu sentido. '
            'Lê nesta ordem: 73, 75, 79, 80 — e o resto conforme a '
            'pergunta que te surgir.',
        'La q. 78 trata de las palabras de la consagración, dichas por '
            'el sacerdote en la persona de Cristo. La q. 79, de los '
            'efectos: aumento de la gracia y de la caridad, perdón de '
            'los pecados veniales, preservación de los mortales, prenda '
            'de la gloria futura. La q. 80, del uso: quién puede '
            'comulgar y con qué disposiciones; aquí vive la doctrina '
            'del examen y del estado de gracia. La q. 81 pregunta cómo '
            'comulgó Cristo en la Cena; la q. 82, quién es el ministro y '
            'qué pasa con el sacerdote en pecado o hereje; la q. 83, el '
            'rito de la celebración y su sentido. Lee en este orden: 73, '
            '75, 79, 80, y el resto según la pregunta que te surja.',
      ),
    ],
    repararPt: [
      'Conversão, não aniquilação nem coexistência: a substância do pão converte-se no corpo de Cristo.',
      'Cristo todo em cada espécie e em cada parte: partir a hóstia não parte Cristo.',
      'Efeito próprio do sacramento é a caridade: comungar sem amar contradiz o fruto.',
    ],
    repararEs: [
      'Conversión, no aniquilación ni coexistencia: la sustancia del pan se convierte en el cuerpo de Cristo.',
      'Cristo todo en cada especie y en cada parte: partir la hostia no parte a Cristo.',
      'El efecto propio del sacramento es la caridad: comulgar sin amar contradice el fruto.',
    ],
    citacaoPt:
        '«A fé supre o que os sentidos não alcançam.» — do hino Tantum '
        'ergo, de Santo Tomás',
    citacaoEs:
        '«La fe suple lo que los sentidos no alcanzan.» — del himno '
        'Tantum ergo, de santo Tomás',
    citacaoFonte: 'Hino «Tantum ergo» (ofício de Corpus Christi)',
    perguntaPt:
        'Diante do sacramento, os teus sentidos dizem «pão» e a fé diz '
        '«Cristo»: em qual dos dois tens posto a última palavra?',
    perguntaEs:
        'Ante el sacramento, tus sentidos dicen «pan» y la fe dice '
        '«Cristo»: ¿en cuál de los dos has puesto la última palabra?',
    fontes: [
      'Santo Tomás, Suma Teológica III, qq. 73–83',
      'Hinos «Adoro te devote», «Lauda Sion», «Tantum ergo»',
      'Catecismo §§1373–1381',
    ],
  ),
  EtapaEstudo(
    id: 'trento',
    tituloPt: 'Trento: a fé definida',
    tituloEs: 'Trento: la fe definida',
    referencia: 'Trento, sessões XIII · XXI · XXII',
    referenciaEs: 'Trento, sesiones XIII · XXI · XXII',
    minutos: 25,
    aberturaPt:
        'A Reforma protestante contestou a presença real, o sacrifício '
        'da Missa e a comunhão sob uma só espécie. O Concílio de '
        'Trento respondeu em três sessões, com doutrina e cânones: a '
        'XIII (1551) sobre a Eucaristia, a XXI (1562) sobre a comunhão '
        'sob as duas espécies e das crianças, e a XXII (1562) sobre o '
        'sacrifício da Missa. É a definição dogmática que a Igreja '
        'continua a confessar.',
    aberturaEs:
        'La Reforma protestante contestó la presencia real, el '
        'sacrificio de la Misa y la comunión bajo una sola especie. El '
        'Concilio de Trento respondió en tres sesiones, con doctrina y '
        'cánones: la XIII (1551) sobre la Eucaristía, la XXI (1562) '
        'sobre la comunión bajo las dos especies y de los niños, y la '
        'XXII (1562) sobre el sacrificio de la Misa. Es la definición '
        'dogmática que la Iglesia sigue confesando.',
    secoes: [
      SecaoEstudo(
        'Sessão XIII: presença e transubstanciação',
        'Sesión XIII: presencia y transubstanciación',
        'Trento ensina que, depois da consagração, Cristo está '
            'presente «verdadeira, real e substancialmente» sob as '
            'aparências do pão e do vinho, e que essa presença é '
            'permanente, não só no momento do uso: por isso o '
            'sacramento se reserva, se leva aos enfermos e se adora '
            'com culto de latria. O capítulo 4 aprova a palavra '
            'transubstanciação como «muito apta» para dizer a conversão '
            'de toda a substância. E distingue os modos de comungar: '
            'sacramentalmente só, espiritualmente só, e sacramental e '
            'espiritualmente — este último é o fruto pleno, com fé viva '
            'e caridade.',
        'Trento enseña que, después de la consagración, Cristo está '
            'presente «verdadera, real y sustancialmente» bajo las '
            'apariencias del pan y del vino, y que esa presencia es '
            'permanente, no solo en el momento del uso: por eso el '
            'sacramento se reserva, se lleva a los enfermos y se adora '
            'con culto de latría. El capítulo 4 aprueba la palabra '
            'transubstanciación como «muy apta» para decir la conversión '
            'de toda la sustancia. Y distingue los modos de comulgar: '
            'solo sacramentalmente, solo espiritualmente, y sacramental '
            'y espiritualmente; este último es el fruto pleno, con fe '
            'viva y caridad.',
      ),
      SecaoEstudo(
        'Sessão XXI: as duas espécies e as crianças',
        'Sesión XXI: las dos especies y los niños',
        'Contra a exigência de comungar sempre sob as duas espécies, '
            'Trento define que Cristo inteiro se recebe sob cada '
            'espécie — corpo, sangue, alma e divindade por '
            'concomitância — e que a Igreja tem poder de ordenar a '
            'disciplina da comunhão conforme os tempos, guardada a '
            'substância do sacramento. Quem comunga só sob a espécie do '
            'pão não recebe menos Cristo. A mesma sessão ensina que as '
            'crianças antes do uso da razão não estão obrigadas à '
            'comunhão sacramental para a salvação, sem condenar o '
            'costume antigo de a dar aos pequenos.',
        'Contra la exigencia de comulgar siempre bajo las dos '
            'especies, Trento define que Cristo entero se recibe bajo '
            'cada especie —cuerpo, sangre, alma y divinidad por '
            'concomitancia— y que la Iglesia tiene poder de ordenar la '
            'disciplina de la comunión según los tiempos, guardada la '
            'sustancia del sacramento. Quien comulga solo bajo la '
            'especie del pan no recibe menos Cristo. La misma sesión '
            'enseña que los niños antes del uso de razón no están '
            'obligados a la comunión sacramental para la salvación, sin '
            'condenar la costumbre antigua de dársela a los pequeños.',
      ),
      SecaoEstudo(
        'Sessão XXII: o sacrifício da Missa',
        'Sesión XXII: el sacrificio de la Misa',
        'A sessão XXII define que a Missa é verdadeiro e próprio '
            'sacrifício, não só louvor, ação de graças ou simples '
            'memorial: é o mesmo sacrifício da cruz, oferecido de modo '
            'incruento, com o mesmo sacerdote e a mesma vítima, '
            'mudando só o modo de oferecer. Por isso se oferece pelos '
            'vivos e pelos defuntos, e as missas em honra dos santos '
            'não são sacrifício aos santos, mas ação de graças a Deus '
            'por eles e pedido da sua intercessão. Memorial e '
            'sacrifício não competem: o memorial bíblico, como viste na '
            'primeira etapa, torna presente o sacrifício celebrado.',
        'La sesión XXII define que la Misa es verdadero y propio '
            'sacrificio, no solo alabanza, acción de gracias o simple '
            'memorial: es el mismo sacrificio de la cruz, ofrecido de '
            'modo incruento, con el mismo sacerdote y la misma víctima, '
            'cambiando solo el modo de ofrecer. Por eso se ofrece por '
            'los vivos y por los difuntos, y las misas en honor de los '
            'santos no son sacrificio a los santos, sino acción de '
            'gracias a Dios por ellos y petición de su intercesión. '
            'Memorial y sacrificio no compiten: el memorial bíblico, '
            'como viste en la primera etapa, hace presente el sacrificio '
            'celebrado.',
      ),
    ],
    repararPt: [
      'Presença permanente: reserva, viático e adoração nascem da fé de Trento.',
      'Sob uma só espécie recebe-se Cristo inteiro; a disciplina pode mudar, a substância não.',
      'A Missa é o mesmo sacrifício da cruz, oferecido de modo incruento.',
    ],
    repararEs: [
      'Presencia permanente: reserva, viático y adoración nacen de la fe de Trento.',
      'Bajo una sola especie se recibe a Cristo entero; la disciplina puede cambiar, la sustancia no.',
      'La Misa es el mismo sacrificio de la cruz, ofrecido de modo incruento.',
    ],
    citacaoPt: '«Verdadeira, real e substancialmente.»',
    citacaoEs: '«Verdadera, real y sustancialmente.»',
    citacaoFonte: 'Concílio de Trento, sessão XIII, cap. 1',
    perguntaPt:
        'A tua adoração e a tua comunhão nascem da mesma fé na presença '
        'permanente, ou uma delas ficou para trás?',
    perguntaEs:
        '¿Tu adoración y tu comunión nacen de la misma fe en la '
        'presencia permanente, o una de ellas quedó atrás?',
    fontes: [
      'Concílio de Trento, sessão XIII (1551), doutrina e cânones',
      'Concílio de Trento, sessão XXI (1562)',
      'Concílio de Trento, sessão XXII (1562), doutrina e cânones',
      'Catecismo §§1362–1372 e 1373–1381',
    ],
  ),
  EtapaEstudo(
    id: 'reforma-liturgica',
    tituloPt: 'O século XX: participação e presença',
    tituloEs: 'El siglo XX: participación y presencia',
    referencia: 'Mediator Dei · Sacrosanctum Concilium',
    referenciaEs: 'Mediator Dei · Sacrosanctum Concilium',
    minutos: 25,
    aberturaPt:
        'O século XX não mudou a fé eucarística; mudou a maneira de '
        'celebrar e de participar. Pio XII, o Concílio Vaticano II e '
        'Paulo VI pedem o mesmo por caminhos diferentes: participação '
        'ativa e consciente dos fiéis, sem perder a doutrina da '
        'presença real e do sacrifício definida em Trento.',
    aberturaEs:
        'El siglo XX no cambió la fe eucarística; cambió la manera de '
        'celebrar y de participar. Pío XII, el Concilio Vaticano II y '
        'Pablo VI piden lo mismo por caminos diferentes: participación '
        'activa y consciente de los fieles, sin perder la doctrina de '
        'la presencia real y del sacrificio definida en Trento.',
    secoes: [
      SecaoEstudo(
        'Mediator Dei: o povo oferece com o sacerdote',
        'Mediator Dei: el pueblo ofrece con el sacerdote',
        'A encíclica Mediator Dei (1947), de Pio XII, é a carta magna '
            'do movimento litúrgico: a liturgia é o culto público do '
            'Corpo místico inteiro, cabeça e membros, e os fiéis não '
            'são espectadores mudos — oferecem a vítima com o sacerdote '
            'e a si mesmos com ela, cada um segundo a sua condição. Ao '
            'mesmo tempo, corrige desvios: nem arqueologismo que só '
            'quer o antigo, nem novidade que rompe a tradição, nem '
            'reduzir a missa a banquete fraterno esquecendo o '
            'sacrifício. Participação e doutrina crescem juntas.',
        'La encíclica Mediator Dei (1947), de Pío XII, es la carta '
            'magna del movimiento litúrgico: la liturgia es el culto '
            'público del Cuerpo místico entero, cabeza y miembros, y los '
            'fieles no son espectadores mudos: ofrecen la víctima con el '
            'sacerdote y a sí mismos con ella, cada uno según su '
            'condición. Al mismo tiempo corrige desvíos: ni arqueologismo '
            'que solo quiere lo antiguo, ni novedad que rompe la '
            'tradición, ni reducir la misa a banquete fraterno olvidando '
            'el sacrificio. Participación y doctrina crecen juntas.',
      ),
      SecaoEstudo(
        'Sacrosanctum Concilium: duas mesas',
        'Sacrosanctum Concilium: dos mesas',
        'A constituição Sacrosanctum Concilium (1963), nos §§47–58, '
            'descreve a Eucaristia como memorial da morte e ressurreição '
            'do Senhor, sacramento de piedade, sinal de unidade e '
            'vínculo de caridade, e manda que os fiéis não assistam '
            'como estranhos ou espectadores mudos, mas participem '
            'consciente, ativa e frutuosamente. A liturgia da Palavra e '
            'a liturgia eucarística formam um só ato de culto: duas '
            'mesas, a da Palavra e a do Corpo do Senhor. Daqui nascem a '
            'reforma dos ritos, a língua do povo, a comunhão sob as '
            'duas espécies em casos determinados e a concelebração.',
        'La constitución Sacrosanctum Concilium (1963), en los §§47–58, '
            'describe la Eucaristía como memorial de la muerte y '
            'resurrección del Señor, sacramento de piedad, signo de '
            'unidad y vínculo de caridad, y manda que los fieles no '
            'asistan como extraños o espectadores mudos, sino que '
            'participen consciente, activa y fructuosamente. La liturgia '
            'de la Palabra y la liturgia eucarística forman un solo acto '
            'de culto: dos mesas, la de la Palabra y la del Cuerpo del '
            'Señor. De aquí nacen la reforma de los ritos, la lengua del '
            'pueblo, la comunión bajo las dos especies en casos '
            'determinados y la concelebración.',
      ),
      SecaoEstudo(
        'Mysterium Fidei: presença substancial',
        'Mysterium Fidei: presencia sustancial',
        'Paulo VI, na encíclica Mysterium Fidei (1965), defende a '
            'doutrina da presença real contra interpretações que a '
            'reduziam a significado novo dado ao pão — a chamada '
            'transignificação ou transfinalização. Cristo está presente '
            'de vários modos na Igreja — na assembleia, na Palavra, no '
            'ministro — mas no sacramento está presente substancial e '
            'permanentemente, de modo único, que com razão se chama '
            'real por excelência. A instrução Eucharisticum Mysterium '
            '(1967) aplica isso à prática: culto eucarístico fora da '
            'missa, exposição, procissões e reverência às espécies '
            'reservadas.',
        'Pablo VI, en la encíclica Mysterium Fidei (1965), defiende la '
            'doctrina de la presencia real contra interpretaciones que '
            'la reducían a un significado nuevo dado al pan: la llamada '
            'transignificación o transfinalización. Cristo está presente '
            'de varios modos en la Iglesia —en la asamblea, en la '
            'Palabra, en el ministro—, pero en el sacramento está '
            'presente sustancial y permanentemente, de modo único, que '
            'con razón se llama real por excelencia. La instrucción '
            'Eucharisticum Mysterium (1967) aplica esto a la práctica: '
            'culto eucarístico fuera de la misa, exposición, procesiones '
            'y reverencia a las especies reservadas.',
      ),
    ],
    repararPt: [
      'Participação ativa não é fazer coisas: é oferecer-se com Cristo, consciente e frutuosamente.',
      'Duas mesas, um só culto: Palavra e Corpo não se separam.',
      'Presença na assembleia e na Palavra é real, mas a sacramental é substancial e permanente.',
    ],
    repararEs: [
      'Participación activa no es hacer cosas: es ofrecerse con Cristo, consciente y fructuosamente.',
      'Dos mesas, un solo culto: Palabra y Cuerpo no se separan.',
      'La presencia en la asamblea y en la Palabra es real, pero la sacramental es sustancial y permanente.',
    ],
    citacaoPt:
        '«Sacramento de piedade, sinal de unidade, vínculo de '
        'caridade.»',
    citacaoEs: '«Sacramento de piedad, signo de unidad, vínculo de caridad.»',
    citacaoFonte: 'Sacrosanctum Concilium §47, citando Santo Agostinho',
    perguntaPt:
        'Na missa, participas oferecendo-te com Cristo ou assistes como '
        'espectador?',
    perguntaEs:
        'En la misa, ¿participas ofreciéndote con Cristo o asistes como '
        'espectador?',
    fontes: [
      'Pio XII, encíclica Mediator Dei (1947)',
      'Sacrosanctum Concilium §§47–58 (1963)',
      'Paulo VI, encíclica Mysterium Fidei (1965)',
      'Instrução Eucharisticum Mysterium (1967)',
    ],
  ),
  EtapaEstudo(
    id: 'magisterio-recente',
    tituloPt: 'A Igreja vive da Eucaristia',
    tituloEs: 'La Iglesia vive de la Eucaristía',
    referencia: 'Ecclesia de Eucharistia · Sacramentum Caritatis',
    referenciaEs: 'Ecclesia de Eucharistia · Sacramentum Caritatis',
    minutos: 25,
    aberturaPt:
        'Dois documentos recentes recolhem todo o caminho: a encíclica '
        'Ecclesia de Eucharistia (2003), de São João Paulo II, e a '
        'exortação Sacramentum Caritatis (2007), de Bento XVI, fruto '
        'do Sínodo dos Bispos sobre a Eucaristia. Um olha para a '
        'Igreja que nasce do sacramento; o outro, para a Eucaristia '
        'crida, celebrada e vivida.',
    aberturaEs:
        'Dos documentos recientes recogen todo el camino: la encíclica '
        'Ecclesia de Eucharistia (2003), de san Juan Pablo II, y la '
        'exhortación Sacramentum Caritatis (2007), de Benedicto XVI, '
        'fruto del Sínodo de los Obispos sobre la Eucaristía. Uno mira '
        'a la Iglesia que nace del sacramento; el otro, a la Eucaristía '
        'creída, celebrada y vivida.',
    secoes: [
      SecaoEstudo(
        'Ecclesia de Eucharistia: a Igreja nasce do altar',
        'Ecclesia de Eucharistia: la Iglesia nace del altar',
        '«A Igreja vive da Eucaristia»: a frase de abertura resume a '
            'encíclica. O sacramento edifica a Igreja, faz a comunhão '
            'eclesial e exige coerência: não se pode comungar em '
            'contradição grave e pública com a comunhão da Igreja, e '
            'quem está em pecado grave deve confessar-se antes de '
            'comungar. João Paulo II pede também o decoro da celebração '
            '— a arte de celebrar bem não é luxo, é linguagem da fé — e '
            'termina na escola de Maria, «mulher eucarística», que '
            'acolheu o Verbo e o ofereceu. A encíclica é curta e '
            'densa: lê-se inteira numa tarde.',
        '«La Iglesia vive de la Eucaristía»: la frase de apertura '
            'resume la encíclica. El sacramento edifica la Iglesia, hace '
            'la comunión eclesial y exige coherencia: no se puede '
            'comulgar en contradicción grave y pública con la comunión '
            'de la Iglesia, y quien está en pecado grave debe confesarse '
            'antes de comulgar. Juan Pablo II pide también el decoro de '
            'la celebración —el arte de celebrar bien no es lujo, es '
            'lenguaje de la fe— y termina en la escuela de María, «mujer '
            'eucarística», que acogió al Verbo y lo ofreció. La '
            'encíclica es breve y densa: se lee entera en una tarde.',
      ),
      SecaoEstudo(
        'Sacramentum Caritatis: crida, celebrada, vivida',
        'Sacramentum Caritatis: creída, celebrada, vivida',
        'Bento XVI organiza a exortação em três partes. Eucaristia '
            'mistério crido: dom da Trindade, nova e eterna aliança, '
            'relação com os outros sacramentos e com as realidades '
            'últimas. Mistério celebrado: a «ars celebrandi», a beleza '
            'que não é decoração mas esplendor da verdade, a estrutura '
            'da celebração, a homilia, a oração dos fiéis, a paz, a '
            'adoração. Mistério vivido: a forma eucarística da vida '
            'cristã, que se traduz em caridade, compromisso social e '
            'missão — quem comunga o corpo de Cristo não pode ficar '
            'indiferente ao corpo sofredor dos pobres.',
        'Benedicto XVI organiza la exhortación en tres partes. '
            'Eucaristía misterio creído: don de la Trinidad, nueva y '
            'eterna alianza, relación con los demás sacramentos y con '
            'las realidades últimas. Misterio celebrado: el «ars '
            'celebrandi», la belleza que no es decoración sino esplendor '
            'de la verdad, la estructura de la celebración, la homilía, '
            'la oración de los fieles, la paz, la adoración. Misterio '
            'vivido: la forma eucarística de la vida cristiana, que se '
            'traduce en caridad, compromiso social y misión: quien '
            'comulga el cuerpo de Cristo no puede quedar indiferente '
            'ante el cuerpo sufriente de los pobres.',
      ),
      SecaoEstudo(
        'Beleza, adoração e coerência',
        'Belleza, adoración y coherencia',
        'Os dois documentos convergem em três exigências práticas. '
            'Beleza: celebrar bem, com arte, música e silêncio, porque a '
            'forma diz a fé. Adoração: a comunhão pede prolongamento na '
            'adoração fora da missa, e a adoração prepara a comunhão — '
            'não são rivais. Coerência: a comunhão sacramental supõe a '
            'comunhão eclesial e a vida em graça; por isso a Igreja '
            'continua a ensinar o exame de consciência, a confissão dos '
            'pecados graves e a impossibilidade de comungar em situação '
            'objetiva de contradição com o Evangelho sem conversão. A '
            'próxima etapa desce ao concreto da celebração de hoje.',
        'Los dos documentos convergen en tres exigencias prácticas. '
            'Belleza: celebrar bien, con arte, música y silencio, porque '
            'la forma dice la fe. Adoración: la comunión pide '
            'prolongación en la adoración fuera de la misa, y la '
            'adoración prepara la comunión; no son rivales. Coherencia: '
            'la comunión sacramental supone la comunión eclesial y la '
            'vida en gracia; por eso la Iglesia sigue enseñando el '
            'examen de conciencia, la confesión de los pecados graves y '
            'la imposibilidad de comulgar en situación objetiva de '
            'contradicción con el Evangelio sin conversión. La próxima '
            'etapa baja a lo concreto de la celebración de hoy.',
      ),
    ],
    repararPt: [
      'A Eucaristia faz a Igreja: comungar é entrar mais fundo na comunhão eclesial.',
      'Beleza na liturgia é esplendor da verdade, não enfeite.',
      'Comunhão e adoração alimentam-se mutuamente; nenhuma substitui a outra.',
    ],
    repararEs: [
      'La Eucaristía hace la Iglesia: comulgar es entrar más hondo en la comunión eclesial.',
      'La belleza en la liturgia es esplendor de la verdad, no adorno.',
      'Comunión y adoración se alimentan mutuamente; ninguna sustituye a la otra.',
    ],
    citacaoPt: '«A Igreja vive da Eucaristia.»',
    citacaoEs: '«La Iglesia vive de la Eucaristía.»',
    citacaoFonte: 'São João Paulo II, Ecclesia de Eucharistia, 1',
    perguntaPt:
        'A tua vida tem forma eucarística — ação de graças, entrega e '
        'caridade — fora da missa?',
    perguntaEs:
        '¿Tu vida tiene forma eucarística —acción de gracias, entrega y '
        'caridad— fuera de la misa?',
    fontes: [
      'São João Paulo II, encíclica Ecclesia de Eucharistia (2003)',
      'Bento XVI, exortação Sacramentum Caritatis (2007)',
      'Catecismo §§1382–1401',
    ],
  ),
  EtapaEstudo(
    id: 'celebrar-hoje',
    tituloPt: 'Celebrar hoje, sem abusos',
    tituloEs: 'Celebrar hoy, sin abusos',
    referencia: 'Instrução Geral do Missal Romano',
    referenciaEs: 'Instrucción General del Misal Romano',
    minutos: 25,
    aberturaPt:
        'Como se celebra hoje, concretamente? A Instrução Geral do '
        'Missal Romano (IGMR) descreve a estrutura da Missa e as '
        'funções de cada um; a instrução Redemptionis Sacramentum '
        '(2004) corrige abusos que deformam o sacramento. Conhecer as '
        'duas ajuda a participar melhor e a distinguir reforma '
        'legítima de invenção pessoal.',
    aberturaEs:
        '¿Cómo se celebra hoy, concretamente? La Instrucción General '
        'del Misal Romano (IGMR) describe la estructura de la Misa y '
        'las funciones de cada uno; la instrucción Redemptionis '
        'Sacramentum (2004) corrige abusos que deforman el sacramento. '
        'Conocer las dos ayuda a participar mejor y a distinguir '
        'reforma legítima de invención personal.',
    secoes: [
      SecaoEstudo(
        'A estrutura da Missa',
        'La estructura de la Misa',
        'A Missa tem duas grandes partes que formam um só ato de '
            'culto: a liturgia da Palavra — leituras, salmo, Evangelho, '
            'homilia, profissão de fé e oração dos fiéis — e a liturgia '
            'eucarística — apresentação das oferendas, oração '
            'eucarística com a consagração, rito da comunhão e ritos '
            'finais de envio. Antes, os ritos iniciais reúnem a '
            'assembleia; depois, a bênção e o «ide em paz» enviam em '
            'missão. Cada gesto tem sentido: a procissão das oferendas, '
            'a mistura da água no vinho, a fração do pão, o Cordeiro de '
            'Deus, a comunhão do sacerdote e depois a dos fiéis.',
        'La Misa tiene dos grandes partes que forman un solo acto de '
            'culto: la liturgia de la Palabra —lecturas, salmo, '
            'Evangelio, homilía, profesión de fe y oración de los '
            'fieles— y la liturgia eucarística —presentación de las '
            'ofrendas, oración eucarística con la consagración, rito de '
            'la comunión y ritos finales de envío. Antes, los ritos '
            'iniciales reúnen a la asamblea; después, la bendición y el '
            '«id en paz» envían en misión. Cada gesto tiene sentido: la '
            'procesión de las ofrendas, la mezcla del agua en el vino, '
            'la fracción del pan, el Cordero de Dios, la comunión del '
            'sacerdote y después la de los fieles.',
      ),
      SecaoEstudo(
        'Quem faz o quê',
        'Quién hace qué',
        'A celebração é de Cristo e da Igreja inteira, com funções '
            'distintas. O sacerdote preside na pessoa de Cristo cabeça: '
            'só ele pronuncia a oração eucarística e consagra. O diácono '
            'serve o altar e proclama o Evangelho. Leitores, salmista, '
            'acólitos, cantores e ministros extraordinários da comunhão '
            'exercem serviços próprios, sem clericalizar os leigos nem '
            'laicizar o sacerdote. A IGMR insiste: cada um faça tudo e '
            'só o que lhe compete, pela natureza da coisa e pelas normas '
            'litúrgicas. Confundir funções não é participação; é '
            'desordem que obscurece o sinal.',
        'La celebración es de Cristo y de la Iglesia entera, con '
            'funciones distintas. El sacerdote preside en la persona de '
            'Cristo cabeza: solo él pronuncia la oración eucarística y '
            'consagra. El diácono sirve el altar y proclama el '
            'Evangelio. Lectores, salmista, acólitos, cantores y '
            'ministros extraordinarios de la comunión ejercen servicios '
            'propios, sin clericalizar a los laicos ni laicizar al '
            'sacerdote. La IGMR insiste: cada uno haga todo y solo lo '
            'que le compete, por la naturaleza de la cosa y por las '
            'normas litúrgicas. Confundir funciones no es participación; '
            'es desorden que oscurece el signo.',
      ),
      SecaoEstudo(
        'Abusos que a Igreja corrige',
        'Abusos que la Iglesia corrige',
        'A Redemptionis Sacramentum enumera abusos a evitar: matéria '
            'inválida ou duvidosa, palavras da consagração alteradas, '
            'orações eucarísticas inventadas, concelebração simulada por '
            'leigos, comunhão dada a quem não pode recebê-la, espécies '
            'tratadas sem reverência, fragmentos descuidados. O '
            'critério é simples e severo: o sacramento é dom de Cristo à '
            'Igreja, não propriedade do celebrante nem da assembleia. '
            'Quem ama a Eucaristia guarda as normas que a protegem, '
            'como se guarda com cuidado aquilo que se sabe precioso.',
        'La Redemptionis Sacramentum enumera abusos que evitar: materia '
            'inválida o dudosa, palabras de la consagración alteradas, '
            'oraciones eucarísticas inventadas, concelebración simulada '
            'por laicos, comunión dada a quien no puede recibirla, '
            'especies tratadas sin reverencia, fragmentos descuidados. '
            'El criterio es simple y severo: el sacramento es don de '
            'Cristo a la Iglesia, no propiedad del celebrante ni de la '
            'asamblea. Quien ama la Eucaristía guarda las normas que la '
            'protegen, como se guarda con cuidado lo que se sabe '
            'precioso.',
      ),
    ],
    repararPt: [
      'Duas mesas, um só ato de culto: não chegar só para a segunda metade.',
      'Cada um faz tudo e só o que lhe compete: ordem também é linguagem da fé.',
      'Ninguém é dono do sacramento: nem celebrante, nem assembleia.',
    ],
    repararEs: [
      'Dos mesas, un solo acto de culto: no llegar solo para la segunda mitad.',
      'Cada uno hace todo y solo lo que le compete: el orden también es lenguaje de la fe.',
      'Nadie es dueño del sacramento: ni el celebrante ni la asamblea.',
    ],
    citacaoPt:
        '«Cada um, ministro ou fiel, ao desempenhar a sua função, faça '
        'tudo e só o que lhe compete.»',
    citacaoEs:
        '«Cada uno, ministro o fiel, al desempeñar su función, haga '
        'todo y solo lo que le compete.»',
    citacaoFonte: 'Sacrosanctum Concilium §28',
    perguntaPt:
        'Na próxima missa, em que momento costumas dispersar-te — e o '
        'que esse momento significa?',
    perguntaEs:
        'En la próxima misa, ¿en qué momento sueles dispersarte, y qué '
        'significa ese momento?',
    fontes: [
      'Instrução Geral do Missal Romano, capítulos I–IV',
      'Instrução Redemptionis Sacramentum (2004)',
      'Sacrosanctum Concilium §§26–32 e 47–58',
    ],
  ),
  EtapaEstudo(
    id: 'comungar-bem',
    tituloPt: 'Comungar bem: forma e requisitos',
    tituloEs: 'Comulgar bien: forma y requisitos',
    referencia: 'Catecismo §§1384–1401 · cân. 912–923',
    referenciaEs: 'Catecismo §§1384–1401 · cáns. 912–923',
    minutos: 20,
    aberturaPt:
        'Chegamos ao mais prático: quem pode comungar, com que '
        'disposições, de que forma e com que preparação e ação de '
        'graças. A Igreja não põe obstáculos por gosto: guarda o '
        'sacramento e guarda quem comunga, porque comungar mal faz mal '
        'a quem comunga, como já ensinava São Paulo.',
    aberturaEs:
        'Llegamos a lo más práctico: quién puede comulgar, con qué '
        'disposiciones, de qué forma y con qué preparación y acción de '
        'gracias. La Iglesia no pone obstáculos por gusto: guarda el '
        'sacramento y guarda a quien comulga, porque comulgar mal hace '
        'mal a quien comulga, como ya enseñaba san Pablo.',
    secoes: [
      SecaoEstudo(
        'Requisitos: graça, jejum, exame',
        'Requisitos: gracia, ayuno, examen',
        'Pode comungar todo o batizado que não esteja proibido pelo '
            'direito (cân. 912), mas com disposições. Quem tem '
            'consciência de pecado grave deve confessar-se antes de '
            'comungar, salvo motivo grave sem possibilidade de '
            'confissão, com contrição perfeita e propósito de confessar '
            'quanto antes (cân. 916; Catecismo §1385). O jejum '
            'eucarístico é de uma hora antes da comunhão, exceto água e '
            'remédios (cân. 919). Não se comunga duas vezes no mesmo dia '
            'senão participando de outra missa completa (cân. 917). E '
            'quem persiste obstinadamente em pecado grave manifesto não '
            'deve ser admitido (cân. 915) — norma de proteção do '
            'sacramento e da pessoa, não de exclusão por prazer.',
        'Puede comulgar todo bautizado que no esté prohibido por el '
            'derecho (can. 912), pero con disposiciones. Quien tiene '
            'conciencia de pecado grave debe confesarse antes de '
            'comulgar, salvo motivo grave sin posibilidad de confesión, '
            'con contrición perfecta y propósito de confesarse cuanto '
            'antes (can. 916; Catecismo §1385). El ayuno eucarístico es '
            'de una hora antes de la comunión, excepto agua y medicinas '
            '(can. 919). No se comulga dos veces el mismo día sino '
            'participando en otra misa completa (can. 917). Y quien '
            'persiste obstinadamente en pecado grave manifiesto no debe '
            'ser admitido (can. 915): norma de protección del sacramento '
            'y de la persona, no de exclusión por gusto.',
      ),
      SecaoEstudo(
        'A forma de comungar',
        'La forma de comulgar',
        'Comunga-se sob a espécie do pão, e também do cálice onde a '
            'Igreja o concede, sabendo que Cristo inteiro se recebe sob '
            'cada espécie. A comunhão pode receber-se na boca ou na mão, '
            'onde a conferência episcopal o permite, sempre com '
            'reverência: quem recebe na mão consome imediatamente diante '
            'do ministro e cuida de qualquer fragmento. De pé é a norma '
            'geral do rito romano atual, com inclinação antes de '
            'receber; de joelhos continua legítimo onde é costume ou '
            'escolha piedosa, sem que ninguém seja recusado por isso. O '
            'essencial não é a postura em si, mas a fé e a reverência '
            'que ela expressa: responder «Amém» ao «Corpo de Cristo» é '
            'profissão de fé, não fórmula de cortesia.',
        'Se comulga bajo la especie del pan, y también del cáliz donde '
            'la Iglesia lo concede, sabiendo que Cristo entero se recibe '
            'bajo cada especie. La comunión puede recibirse en la boca o '
            'en la mano, donde la conferencia episcopal lo permite, '
            'siempre con reverencia: quien recibe en la mano consume '
            'inmediatamente ante el ministro y cuida cualquier '
            'fragmento. De pie es la norma general del rito romano '
            'actual, con inclinación antes de recibir; de rodillas sigue '
            'siendo legítimo donde es costumbre o elección piadosa, sin '
            'que nadie sea rechazado por ello. Lo esencial no es la '
            'postura en sí, sino la fe y la reverencia que expresa: '
            'responder «Amén» al «Cuerpo de Cristo» es profesión de fe, '
            'no fórmula de cortesía.',
      ),
      SecaoEstudo(
        'Preparação e ação de graças',
        'Preparación y acción de gracias',
        'A comunhão prepara-se: exame de consciência, reconciliação '
            'com os irmãos — «deixa a tua oferta e vai primeiro '
            'reconciliar-te» (Mt 5,23-24) —, jejum, recolhimento e '
            'desejo. E prolonga-se em ação de graças: o silêncio depois '
            'da comunhão, o cântico, a oração pessoal e o propósito de '
            'vida não são apêndices, são o fruto a colher. Quem comunga '
            'e sai a correr sem agradecer assemelha-se a quem recebe um '
            'tesouro e não o abre. A Igreja recomenda ainda a comunhão '
            'espiritual quando não se pode comungar sacramentalmente, e '
            'a comunhão frequente, até diária, de quem vive em graça '
            '(Catecismo §§1388–1389).',
        'La comunión se prepara: examen de conciencia, reconciliación '
            'con los hermanos —«deja tu ofrenda y ve primero a '
            'reconciliarte» (Mt 5,23-24)—, ayuno, recogimiento y deseo. '
            'Y se prolonga en acción de gracias: el silencio después de '
            'la comunión, el canto, la oración personal y el propósito '
            'de vida no son apéndices, son el fruto que recoger. Quien '
            'comulga y sale corriendo sin agradecer se parece a quien '
            'recibe un tesoro y no lo abre. La Iglesia recomienda '
            'también la comunión espiritual cuando no se puede comulgar '
            'sacramentalmente, y la comunión frecuente, hasta diaria, de '
            'quien vive en gracia (Catecismo §§1388–1389).',
      ),
    ],
    repararPt: [
      'Pecado grave pede confissão antes da comunhão: é proteção, não castigo.',
      'Jejum de uma hora, exame e reconciliação preparam; ação de graças colhe o fruto.',
      'O «Amém» ao comungar é profissão de fé na presença real.',
    ],
    repararEs: [
      'El pecado grave pide confesión antes de la comunión: es protección, no castigo.',
      'Ayuno de una hora, examen y reconciliación preparan; la acción de gracias recoge el fruto.',
      'El «Amén» al comulgar es profesión de fe en la presencia real.',
    ],
    citacaoPt:
        '«Examine-se cada um a si mesmo, e assim coma do pão e beba do '
        'cálice.»',
    citacaoEs:
        '«Examínese cada uno a sí mismo, y así coma del pan y beba del '
        'cáliz.»',
    citacaoFonte: '1 Coríntios 11,28',
    perguntaPt:
        'Como tens preparado e agradecido as tuas comunhões — e o que '
        'vais mudar já na próxima?',
    perguntaEs:
        '¿Cómo has preparado y agradecido tus comuniones, y qué vas a '
        'cambiar ya en la próxima?',
    fontes: [
      'Catecismo §§1384–1401',
      'Código de Direito Canônico, cân. 912–923',
      '1 Coríntios 11,27-29',
    ],
  ),
  EtapaEstudo(
    id: 'canones-sintese',
    tituloPt: 'Os cânones e a síntese',
    tituloEs: 'Los cánones y la síntesis',
    referencia: 'Cânones 897–958',
    referenciaEs: 'Cánones 897–958',
    minutos: 20,
    aberturaPt:
        'Última etapa: o direito da Igreja sobre a Eucaristia e a '
        'síntese de todo o caminho. Os cânones 897–958 do Código de '
        'Direito Canônico ordenam celebração, ministro, participação, '
        'reserva e adoração. Lidos depois da teologia, deixam de '
        'parecer burocracia: são a fé feita norma para guardar o dom.',
    aberturaEs:
        'Última etapa: el derecho de la Iglesia sobre la Eucaristía y '
        'la síntesis de todo el camino. Los cánones 897–958 del Código '
        'de Derecho Canónico ordenan celebración, ministro, '
        'participación, reserva y adoración. Leídos después de la '
        'teología, dejan de parecer burocracia: son la fe hecha norma '
        'para guardar el don.',
    secoes: [
      SecaoEstudo(
        'O mapa dos cânones 897–958',
        'El mapa de los cánones 897–958',
        'O cân. 897 abre com a teologia: a Eucaristia é o sacramento '
            'em que Cristo se contém, oferece e recebe, e a Igreja vive '
            'e cresce continuamente por ele. Seguem-se: a celebração '
            '(cân. 898–902), o ministro — só o sacerdote validamente '
            'ordenado consagra (cân. 900) —, a participação dos fiéis '
            '(cân. 912–923, que viste na etapa anterior), os ritos e '
            'cerimônias (cân. 924–930: pão de trigo, vinho natural de '
            'uva, palavras da consagração), o tempo e o lugar da '
            'celebração (cân. 931–933), e a reserva e veneração do '
            'Santíssimo (cân. 934–944). Os cân. 945–958 tratam das '
            'ofertas para a celebração das missas, com a regra de ouro: '
            'nenhuma aparência de comércio com o sagrado.',
        'El can. 897 abre con la teología: la Eucaristía es el '
            'sacramento en el que Cristo se contiene, se ofrece y se '
            'recibe, y la Iglesia vive y crece continuamente por él. '
            'Siguen: la celebración (cáns. 898–902), el ministro —solo '
            'el sacerdote válidamente ordenado consagra (can. 900)—, la '
            'participación de los fieles (cáns. 912–923, que viste en la '
            'etapa anterior), los ritos y ceremonias (cáns. 924–930: pan '
            'de trigo, vino natural de uva, palabras de la consagración), '
            'el tiempo y el lugar de la celebración (cáns. 931–933), y '
            'la reserva y veneración del Santísimo (cáns. 934–944). Los '
            'cáns. 945–958 tratan de las ofrendas para la celebración de '
            'las misas, con la regla de oro: ninguna apariencia de '
            'comercio con lo sagrado.',
      ),
      SecaoEstudo(
        'Reserva, adoração e viático',
        'Reserva, adoración y viático',
        'Porque a presença é permanente, o sacramento reserva-se no '
            'sacrário para a comunhão dos enfermos e para a adoração '
            'dos fiéis (cân. 934–944): lâmpada acesa, visitas ao '
            'Santíssimo, exposição e bênção, procissão de Corpus '
            'Christi. E no fim da vida, a Igreja leva o viático: a '
            'comunhão como alimento para a passagem, com obrigação grave '
            'de o receber em perigo de morte (cân. 921). Do primeiro '
            '«Amém» da criança ao viático do moribundo, a Eucaristia '
            'acompanha a vida inteira — como o maná acompanhou Israel '
            'no deserto, mas sendo já o pão do céu.',
        'Porque la presencia es permanente, el sacramento se reserva en '
            'el sagrario para la comunión de los enfermos y para la '
            'adoración de los fieles (cáns. 934–944): lámpara encendida, '
            'visitas al Santísimo, exposición y bendición, procesión de '
            'Corpus Christi. Y al final de la vida, la Iglesia lleva el '
            'viático: la comunión como alimento para el paso, con '
            'obligación grave de recibirlo en peligro de muerte (can. '
            '921). Del primer «Amén» del niño al viático del moribundo, '
            'la Eucaristía acompaña la vida entera, como el maná '
            'acompañó a Israel en el desierto, pero siendo ya el pan del '
            'cielo.',
      ),
      SecaoEstudo(
        'Síntese: origem, desenvolvimento, vida',
        'Síntesis: origen, desarrollo, vida',
        'Recolhe o caminho inteiro. Origem: a Ceia do Senhor, '
            'antecipando a cruz, com as palavras que constituem o '
            'sacramento. Desenvolvimento: a Igreja primitiva celebra e '
            'confessa a presença real; os Padres aprofundam sacrifício e '
            'unidade; a Idade Média precisa a conversão substancial; '
            'Tomás ordena a teologia; Trento define a fé contra a '
            'negação; o século XX renova a participação sem tocar a '
            'doutrina; o magistério recente pede beleza, adoração e '
            'coerência. Vida: comungar em graça, com exame, jejum e '
            'ação de graças, e deixar que o sacramento faça a forma da '
            'vida — ação de graças, entrega e caridade. Quem entendeu '
            'isto não esgotou o mistério: aprendeu onde ele mora e como '
            'se aproxima dele.',
        'Recoge el camino entero. Origen: la Cena del Señor, '
            'anticipando la cruz, con las palabras que constituyen el '
            'sacramento. Desarrollo: la Iglesia primitiva celebra y '
            'confiesa la presencia real; los Padres profundizan '
            'sacrificio y unidad; la Edad Media precisa la conversión '
            'sustancial; Tomás ordena la teología; Trento define la fe '
            'contra la negación; el siglo XX renueva la participación '
            'sin tocar la doctrina; el magisterio reciente pide belleza, '
            'adoración y coherencia. Vida: comulgar en gracia, con '
            'examen, ayuno y acción de gracias, y dejar que el '
            'sacramento haga la forma de la vida: acción de gracias, '
            'entrega y caridad. Quien entendió esto no agotó el misterio: '
            'aprendió dónde vive y cómo acercarse a él.',
      ),
    ],
    repararPt: [
      'Os cânones são a fé feita norma: guardam o dom e quem o recebe.',
      'Reserva e adoração nascem da presença permanente confessada em Trento.',
      'Do primeiro Amém ao viático, a Eucaristia acompanha a vida inteira.',
    ],
    repararEs: [
      'Los cánones son la fe hecha norma: guardan el don y a quien lo recibe.',
      'Reserva y adoración nacen de la presencia permanente confesada en Trento.',
      'Del primer Amén al viático, la Eucaristía acompaña la vida entera.',
    ],
    citacaoPt:
        '«Quem come a minha carne e bebe o meu sangue tem a vida '
        'eterna, e eu o ressuscitarei no último dia.»',
    citacaoEs:
        '«Quien come mi carne y bebe mi sangre tiene vida eterna, y yo '
        'lo resucitaré en el último día.»',
    citacaoFonte: 'João 6,54',
    perguntaPt:
        'Terminada a trilha, qual etapa precisas reler com calma — e '
        'qual documento vais ler integral primeiro?',
    perguntaEs:
        'Terminada la ruta, ¿qué etapa necesitas releer con calma, y qué '
        'documento vas a leer íntegro primero?',
    fontes: [
      'Código de Direito Canônico, cân. 897–958',
      'Catecismo §§1322–1419 (releitura de síntese)',
      'Ecclesia de Eucharistia e Sacramentum Caritatis (integrais)',
    ],
  ),
];
