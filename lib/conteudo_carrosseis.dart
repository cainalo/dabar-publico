/// Conteúdo do app Verbum Logos Dabar (Cainã, 2026-12-27):
/// espelho dos carrosséis REAIS publicados no @dabar.catolico.
///
/// Regra da casa: só entra publicação real, com link exato do
/// post e os cards reais publicados (assets/conteudo/ID/).
/// Nada de card antigo que não corresponda a publicação real,
/// nada de link inventado. No feed, cada carrossel inteiro
/// entra navegável para o lado (cards reais 4:5 na ordem) e
/// cada reel entra com o vídeo real 9:16 embutido offline,
/// na ordem do Instagram (mais recente primeiro, xadrez
/// claro/escuro como publicado); ao abrir, a página
/// interna mantém o desenho já definido (imagem gerada
/// própria de cada conteúdo, pintura fundindo na textura)
/// e aprofunda o tema (texto longo, fontes conferidas).
/// As imagens do post ficam só no card do feed; na interna,
/// um botão abre a publicação real em modal por cima.
///
/// Como cresce: a cada pacote publicado em
/// ~/workspace/dabar-instagram/fila/AAAA-MM-DD/, os cards
/// reais entram em assets/conteudo/ID/ (+ espelho em
/// assets/conteudo_b64/ID/ e linhas no materializador e no
/// pubspec; vídeo de reel com b64 acima de 16 MiB vai partido
/// em video.mp4.b64.parteNN) e a publicação nova entra no
/// TOPO desta lista,
/// com legenda, aprofundamento PT/ES e o link exato do post.
library;

import 'idioma.dart';

// Reexportação indispensável (2026-12-28): screens_conteudo.dart é
// `part of 'screens.dart'` e arquivo part não pode importar; sem
// isto os módulos novos ficariam inacessíveis à tela de Conteúdo
// sem editar screens.dart. Quem importa este arquivo (screens.dart)
// enxerga os quatro módulos.
export 'audio_leitura.dart';
export 'colecao_pessoal.dart';
export 'palavra_dia.dart';
export 'santos_seguidos.dart';

class PublicacaoInstagram {
  const PublicacaoInstagram({
    required this.id,
    required this.data,
    required this.titulo,
    required this.tituloEs,
    required this.secao,
    required this.secaoEs,
    required this.tags,
    required this.clara,
    required this.cards,
    this.video,
    required this.legenda,
    required this.legendaEs,
    required this.linkInstagram,
    required this.citacao,
    required this.citacaoEs,
    required this.referencia,
    required this.referenciaEs,
    required this.aprofundamento,
    required this.aprofundamentoEs,
    required this.fontes,
    required this.fontesEs,
    this.santoId,
  });

  final String id;

  /// Data da publicação, AAAA-MM-DD.
  final String data;
  final String titulo;
  final String tituloEs;

  /// Seção do filtro (interna: nunca aparece no card do feed).
  final String secao;
  final String secaoEs;

  /// Tags internas de filtro/pesquisa: nunca nos cards.
  final List<String> tags;

  /// Capa clara ou escura, como publicada (xadrez do feed).
  final bool clara;

  /// Cards reais do carrossel publicado, na ordem (01 é a capa).
  /// No reel, é só a capa real 9:16 (poster do vídeo).
  final List<String> cards;

  /// Vídeo real do reel, embutido offline. Null nos
  /// carrosséis; quando existe, a publicação é um reel
  /// (9:16, reproduzível dentro do app).
  final String? video;

  bool get ehReel => video != null;
  final String legenda;
  final String legendaEs;

  /// Link exato do post publicado. Só entra no feed com
  /// link real; pacote ainda não publicado fica fora
  /// desta lista até o link existir.
  final String? linkInstagram;
  final String citacao;
  final String citacaoEs;
  final String referencia;
  final String referenciaEs;

  /// Página interna aprofundada: bem mais completa que o
  /// carrossel, a partir dos cards/legenda aprovados, sem
  /// inventar fato nem citação.
  final List<String> aprofundamento;
  final List<String> aprofundamentoEs;
  final String fontes;
  final String fontesEs;

  /// Santo desta publicação, quando ela é de um santo do
  /// catálogo: o nome tradicional exato, que é o id usado em
  /// SantosSeguidos e em HistoriaSantoScreen. Null nas demais
  /// (inclusive santo ainda sem ficha no catálogo: sem perfil
  /// para abrir, não se inventa ligação).
  final String? santoId;

  String get capa => cards.first;

  /// Pintura interna própria deste conteúdo (Cainã,
  /// 2026-12-28): gerada individualmente em 720×900, cena no
  /// topo dissolvendo na própria textura impasto. Não é a
  /// capa do post: as imagens da publicação ficam só no
  /// card do feed e no modal "Ver a publicação".
  String get imagemInterna => 'assets/conteudo_interna/$id.webp';
  String get tituloAtual => emEspanhol ? tituloEs : titulo;
  String get secaoAtual => emEspanhol ? secaoEs : secao;
  String get legendaAtual => emEspanhol ? legendaEs : legenda;
  String get citacaoAtual => emEspanhol ? citacaoEs : citacao;
  String get referenciaAtual => emEspanhol ? referenciaEs : referencia;
  List<String> get aprofundamentoAtual =>
      emEspanhol ? aprofundamentoEs : aprofundamento;
  String get fontesAtual => emEspanhol ? fontesEs : fontes;

  /// 27/12/2026 a partir de 2026-12-27.
  String get dataFormatada {
    final p = data.split('-');
    return '${p[2]}/${p[1]}/${p[0]}';
  }
}

/// Feed do Conteúdo: publicações reais, mais recente primeiro.
const publicacoesInstagram = <PublicacaoInstagram>[
  // Pacote de 28/12/2026, publicado no @dabar.catolico
  // (links reais conferidos em 28/12): mais recente
  // primeiro — Angelus (clara), Palavra (escura),
  // Santos Inocentes (clara), Liturgia (escura).
  PublicacaoInstagram(
    id: "2026-12-28-noticia-angelus",
    data: "2026-12-28",
    titulo: "Angelus: “Jesus renasce em nossas casas”",
    tituloEs: "Ángelus: «Jesús renace en nuestras casas»",
    secao: "Notícias",
    secaoEs: "Noticias",
    tags: ["Notícias", "Papa", "Angelus", "Família"],
    clara: true,
    cards: [
      "assets/conteudo/2026-12-28-noticia-angelus/01.webp",
      "assets/conteudo/2026-12-28-noticia-angelus/02.webp",
      "assets/conteudo/2026-12-28-noticia-angelus/03.webp",
      "assets/conteudo/2026-12-28-noticia-angelus/04.webp",
      "assets/conteudo/2026-12-28-noticia-angelus/05.webp",
    ],
    legenda: "“Os nossos lares são um lugar privilegiado da presença de Deus, onde Jesus renasce todos os dias.”\n\nNo Angelus de ontem (27/12), festa da Sagrada Família, Leão XIV convidou a viver a fé dentro de casa: rezar juntos, celebrar os sacramentos e cuidar uns dos outros. Pediu que as crianças sejam protegidas na sua inocência, que os jovens tenham espaço e que pais e idosos sejam respeitados e ouvidos — e orações pelos jovens do encontro de Taizé, em Łódź.\n\nFoto: Praça de São Pedro no Angelus de 27/12/2026, Vatican Media. Fonte: Angelus de Leão XIV, 27/12/2026, Santa Sé / Vatican News.\n\n#PapaLeãoXIV #Angelus #SagradaFamília #Família #IgrejaCatólica #Dabar",
    legendaEs: "«Nuestros hogares son un lugar privilegiado de la presencia de Dios, donde Jesús renace cada día».\n\nEn el Ángelus de ayer (27/12), fiesta de la Sagrada Familia, León XIV invitó a vivir la fe dentro de casa: rezar juntos, celebrar los sacramentos y cuidar unos de otros. Pidió que los niños sean protegidos en su inocencia, que los jóvenes tengan espacio y que padres y ancianos sean respetados y escuchados, y oraciones por los jóvenes del encuentro de Taizé, en Łódź.\n\nFoto: Plaza de San Pedro, 27/12/2026, Vatican Media. Fuente: Ángelus de León XIV, 27/12/2026, Santa Sede (vatican.va).\n\n#PapaLeãoXIV #Angelus #SagradaFamília #Família #IgrejaCatólica #Dabar",
    linkInstagram: "https://www.instagram.com/p/DhfYD3MG-41/",
    citacao: "Os nossos lares são um lugar privilegiado da presença de Deus, onde Jesus renasce todos os dias.",
    citacaoEs: "Nuestros hogares son un lugar privilegiado de la presencia de Dios, donde Jesús renace cada día.",
    referencia: "Leão XIV, Angelus de 27/12/2026, festa da Sagrada Família",
    referenciaEs:
        "León XIV, Ángelus del 27/12/2026, fiesta de la Sagrada Familia",
    aprofundamento: [
      "No Angelus de ontem, 27 de dezembro de 2026, festa da Sagrada Família, Leão XIV convidou a viver a fé dentro de casa: rezar juntos, celebrar os sacramentos e cuidar uns dos outros. “Os nossos lares são um lugar privilegiado da presença de Deus, onde Jesus renasce todos os dias.”",
      "O Papa pediu que as crianças sejam protegidas na sua inocência, que os jovens tenham espaço e que pais e idosos sejam respeitados e ouvidos — e orações pelos jovens do encontro de Taizé, em Łódź. A casa, na palavra do Papa, não é só onde se dorme: é onde Cristo renasce, ou onde ele é impedido de nascer.",
      "Jesus renasce em nossas casas quando a mesa vira lugar de perdão, quando a oração entra na rotina e quando ninguém em casa é tratado como peso. A Sagrada Família de Nazaré não tinha palácio: tinha uma casa pobre e um coração aberto. É esse o modelo.",
    ],
    aprofundamentoEs: [
      "En el Ángelus de ayer, 27 de diciembre de 2026, fiesta de la Sagrada Familia, León XIV invitó a vivir la fe dentro de casa: rezar juntos, celebrar los sacramentos y cuidar unos de otros. «Nuestros hogares son un lugar privilegiado de la presencia de Dios, donde Jesús renace cada día».",
      "El Papa pidió que los niños sean protegidos en su inocencia, que los jóvenes tengan espacio y que padres y ancianos sean respetados y escuchados, y oraciones por los jóvenes del encuentro de Taizé, en Łódź. La casa, en la palabra del Papa, no es solo donde se duerme: es donde Cristo renace, o donde se le impide nacer.",
      "Jesús renace en nuestras casas cuando la mesa se convierte en lugar de perdón, cuando la oración entra en la rutina y cuando nadie en casa es tratado como un peso. La Sagrada Familia de Nazaret no tenía palacio: tenía una casa pobre y un corazón abierto. Ese es el modelo.",
    ],
    fontes: "Angelus de Leão XIV de 27/12/2026 (Santa Sé, vatican.va); foto do Angelus de 27/12/2026, Vatican Media.",
    fontesEs: "Ángelus de León XIV del 27/12/2026 (Santa Sede, vatican.va); foto del Ángelus del 27/12/2026, Vatican Media.",
  ),
  PublicacaoInstagram(
    id: "2026-12-28-palavra-raquel",
    data: "2026-12-28",
    titulo: "A Palavra da semana: “Raquel chora pelos seus filhos”",
    tituloEs: "La Palabra de la semana: «Raquel llora por sus hijos»",
    secao: "Palavra da semana",
    secaoEs: "Palabra de la semana",
    tags: ["Palavra da semana", "Santos Inocentes", "Defesa da vida"],
    clara: false,
    cards: [
      "assets/conteudo/2026-12-28-palavra-raquel/01.webp",
      "assets/conteudo/2026-12-28-palavra-raquel/02.webp",
      "assets/conteudo/2026-12-28-palavra-raquel/03.webp",
      "assets/conteudo/2026-12-28-palavra-raquel/04.webp",
      "assets/conteudo/2026-12-28-palavra-raquel/05.webp",
    ],
    legenda: "“Raquel chora pelos seus filhos e não quer ser consolada” (Mt 2,18).\n\nMateus cita Jeremias no coração do Natal. Mas Jeremias continua: “Há esperança para o teu futuro… eles voltarão da terra do inimigo” (Jr 31,17). O choro de Raquel não é a última palavra.\n\nHerodes tinha medo de uma criança. Hoje o medo continua a matar inocentes: na guerra, na fome, no ventre materno. Cada criança é um dom, nunca uma ameaça. Por que criança vais rezar hoje? Conta nos comentários.\n\n#PalavraDaSemana #SantosInocentes #DefesaDaVida #PalavraDeDeus #IgrejaCatólica #Dabar",
    legendaEs: "«Raquel llora por sus hijos y no quiere ser consolada» (Mt 2,18).\n\nMateo cita a Jeremías en el corazón de la Navidad. Pero Jeremías continúa: «Hay esperanza para tu futuro… volverán de la tierra del enemigo» (Jr 31,17). El llanto de Raquel no es la última palabra.\n\nHerodes tenía miedo de un niño. Hoy el miedo sigue matando inocentes: en la guerra, en el hambre, en el vientre materno. Cada niño es un don, nunca una amenaza. ¿Por qué niño vas a rezar hoy? Cuéntanos en los comentarios.\n\n#PalavraDaSemana #SantosInocentes #DefesaDaVida #PalavraDeDeus #IgrejaCatólica #Dabar",
    linkInstagram: "https://www.instagram.com/p/DhfXpzKG93h/",
    citacao: "Raquel chora pelos seus filhos e não quer ser consolada.",
    citacaoEs: "Raquel llora por sus hijos y no quiere ser consolada.",
    referencia: "Mateus 2,18",
    referenciaEs: "Mateo 2,18",
    aprofundamento: [
      "Mateus cita Jeremias no coração do Natal: “Raquel chora pelos seus filhos e não quer ser consolada, porque já não existem” (Mt 2,18). O choro das mães de Belém entra na festa do nascimento — a Igreja não esconde a dor dentro da alegria.",
      "Mas Jeremias continua: “Há esperança para o teu futuro… eles voltarão da terra do inimigo” (Jr 31,17). O choro de Raquel não é a última palavra. A mesma profecia que nomeia a perda anuncia o regresso: Deus não abandona os filhos que o mundo descarta.",
      "Herodes tinha medo de uma criança. Hoje o medo continua a matar inocentes: na guerra, na fome, no ventre materno. Cada criança é um dom, nunca uma ameaça. Por que criança vais rezar hoje — e que gesto concreto vais fazer por ela?",
    ],
    aprofundamentoEs: [
      "Mateo cita a Jeremías en el corazón de la Navidad: «Raquel llora por sus hijos y no quiere ser consolada, porque ya no existen» (Mt 2,18). El llanto de las madres de Belén entra en la fiesta del nacimiento: la Iglesia no esconde el dolor dentro de la alegría.",
      "Pero Jeremías continúa: «Hay esperanza para tu futuro… volverán de la tierra del enemigo» (Jr 31,17). El llanto de Raquel no es la última palabra. La misma profecía que nombra la pérdida anuncia el regreso: Dios no abandona a los hijos que el mundo descarta.",
      "Herodes tenía miedo de un niño. Hoy el miedo sigue matando inocentes: en la guerra, en el hambre, en el vientre materno. Cada niño es un don, nunca una amenaza. ¿Por qué niño vas a rezar hoy, y qué gesto concreto vas a hacer por él?",
    ],
    fontes: "Mateus 2,13-18; Jeremias 31,15-17.",
    fontesEs: "Mateo 2,13-18; Jeremías 31,15-17.",
  ),
  PublicacaoInstagram(
    id: "2026-12-28-santos-inocentes",
    data: "2026-12-28",
    titulo: "Santos Inocentes, mártires: louvor sem palavras",
    tituloEs: "Santos Inocentes, mártires: alabanza sin palabras",
    secao: "Santo do dia",
    secaoEs: "Santo del día",
    tags: ["Santo do dia", "Santos Inocentes", "Mártires"],
    clara: true,
    cards: [
      "assets/conteudo/2026-12-28-santos-inocentes/01.webp",
      "assets/conteudo/2026-12-28-santos-inocentes/02.webp",
      "assets/conteudo/2026-12-28-santos-inocentes/03.webp",
      "assets/conteudo/2026-12-28-santos-inocentes/04.webp",
      "assets/conteudo/2026-12-28-santos-inocentes/05.webp",
    ],
    legenda: "Santos Inocentes, mártires: louvor sem palavras.\n\nSão os meninos de Belém mortos por ordem de Herodes, que procurava matar o Menino Jesus (Mt 2,16). Não falaram, não escolheram — e a Igreja os venera como mártires. A coleta de hoje: “proclamaram o vosso louvor, não por palavras, mas pela morte; concedei que também a nossa vida testemunhe a fé que os nossos lábios professam”.\n\nSantos Inocentes, rogai por nós e guardai as crianças de hoje.\n\n#SantoDoDia #SantosInocentes #SantosInocentesMártires #IgrejaCatólica #Dabar",
    legendaEs: "Santos Inocentes, mártires: alabanza sin palabras.\n\nSon los niños de Belén muertos por orden de Herodes, que buscaba matar al Niño Jesús (Mt 2,16). No hablaron, no eligieron, y la Iglesia los venera como mártires. La oración colecta de hoy: «proclamaron vuestra alabanza, no con palabras, sino con la muerte; conceded que también nuestra vida testimonie la fe que nuestros labios profesan».\n\nSantos Inocentes, rogad por nosotros y guardad a los niños de hoy.\n\n#SantoDoDia #SantosInocentes #SantosInocentesMártires #IgrejaCatólica #Dabar",
    linkInstagram: "https://www.instagram.com/p/DhfXNccGxBA/",
    citacao: "Proclamaram o vosso louvor, não por palavras, mas pela morte.",
    citacaoEs:
        "Proclamaron vuestra alabanza, no con palabras, sino con la muerte.",
    referencia: "Coleta da festa dos Santos Inocentes",
    referenciaEs: "Oración colecta de la fiesta de los Santos Inocentes",
    aprofundamento: [
      "São os meninos de Belém mortos por ordem de Herodes, que procurava matar o Menino Jesus (Mt 2,16). Não falaram, não escolheram — e a Igreja os venera como mártires, porque morreram por Cristo antes de poder conhecê-lo com palavras.",
      "A coleta de hoje resume o mistério: “proclamaram o vosso louvor, não por palavras, mas pela morte; concedei que também a nossa vida testemunhe a fé que os nossos lábios professam”. Há testemunhos que não cabem em discurso: cabem numa vida entregue.",
      "Santos Inocentes, rogai por nós e guardai as crianças de hoje — as que sofrem guerra, fome e violência, e as que ainda estão no ventre materno. Que a nossa fé seja mais do que palavras bonitas: seja vida que protege a vida.",
    ],
    aprofundamentoEs: [
      "Son los niños de Belén muertos por orden de Herodes, que buscaba matar al Niño Jesús (Mt 2,16). No hablaron, no eligieron, y la Iglesia los venera como mártires, porque murieron por Cristo antes de poder conocerlo con palabras.",
      "La oración colecta de hoy resume el misterio: «proclamaron vuestra alabanza, no con palabras, sino con la muerte; conceded que también nuestra vida testimonie la fe que nuestros labios profesan». Hay testimonios que no caben en un discurso: caben en una vida entregada.",
      "Santos Inocentes, rogad por nosotros y guardad a los niños de hoy: los que sufren guerra, hambre y violencia, y los que aún están en el vientre materno. Que nuestra fe sea más que palabras bonitas: sea vida que protege la vida.",
    ],
    fontes: "Mateus 2,16-18; coleta da festa dos Santos Inocentes; Martirológio Romano, 28 de dezembro.",
    fontesEs: "Mateo 2,16-18; oración colecta de la fiesta de los Santos Inocentes; Martirologio Romano, 28 de diciembre.",
  ),
  PublicacaoInstagram(
    id: "2026-12-28-liturgia",
    data: "2026-12-28",
    titulo: "Liturgia diária: “Deus é luz”",
    tituloEs: "Liturgia diaria: «Dios es luz»",
    secao: "Liturgia diária",
    secaoEs: "Liturgia diaria",
    tags: ["Liturgia diária", "Santos Inocentes", "Natal"],
    clara: false,
    cards: [
      "assets/conteudo/2026-12-28-liturgia/01.webp",
      "assets/conteudo/2026-12-28-liturgia/02.webp",
      "assets/conteudo/2026-12-28-liturgia/03.webp",
      "assets/conteudo/2026-12-28-liturgia/04.webp",
      "assets/conteudo/2026-12-28-liturgia/05.webp",
    ],
    legenda: "“Deus é luz, e nele não há treva alguma” (1Jo 1,5).\n\nSegunda-feira, 28 de dezembro, festa dos Santos Inocentes, mártires, no 4º dia da Oitava de Natal. Um anjo avisa José em sonho e a Sagrada Família foge de noite para o Egito (Mt 2,13-14); Herodes manda matar os meninos de Belém. O Salmo canta a libertação: “A nossa alma escapou como um pássaro do laço do passarinheiro” (Sl 123(124),7).\n\nLeituras de hoje: 1Jo 1,5–2,2 · Sl 123(124) · Mt 2,13-18. As leituras completas estão nos stories.\n\n#LiturgiaDiária #SantosInocentes #OitavaDeNatal #PalavraDeDeus #IgrejaCatólica #Dabar",
    legendaEs: "«Dios es luz, y en él no hay tiniebla alguna» (1 Jn 1,5).\n\nLunes, 28 de diciembre, fiesta de los Santos Inocentes, mártires, en el cuarto día de la Octava de Navidad. Un ángel avisa a José en sueños y la Sagrada Familia huye de noche a Egipto (Mt 2,13-14); Herodes manda matar a los niños de Belén. El Salmo canta la liberación: «Nuestra alma escapó como un pájaro del lazo del cazador» (Sal 123(124),7).\n\nLecturas de hoy: 1 Jn 1,5–2,2 · Sal 123(124) · Mt 2,13-18. Las lecturas completas están en las historias.\n\n#LiturgiaDiária #SantosInocentes #OitavaDeNatal #PalavraDeDeus #IgrejaCatólica #Dabar",
    linkInstagram: "https://www.instagram.com/p/DhfW2LRG-SC/",
    citacao: "Deus é luz, e nele não há treva alguma.",
    citacaoEs: "Dios es luz, y en él no hay tiniebla alguna.",
    referencia: "1 João 1,5",
    referenciaEs: "1 Juan 1,5",
    aprofundamento: [
      "Segunda-feira, 28 de dezembro de 2026, festa dos Santos Inocentes, mártires, no 4º dia da Oitava de Natal. Um anjo avisa José em sonho e a Sagrada Família foge de noite para o Egito (Mt 2,13-14); Herodes manda matar os meninos de Belém. O Natal também tem fuga, medo e choro — Deus não poupou a própria família da violência do mundo.",
      "A primeira leitura (1Jo 1,5–2,2) anuncia: “Deus é luz, e nele não há treva alguma.” Quem diz que está em comunhão com ele e anda nas trevas mente; quem anda na luz tem comunhão com os irmãos, e o sangue de Jesus purifica de todo pecado. A luz do Natal não é decoração: é um modo de andar.",
      "O Salmo 123(124) canta a libertação: “A nossa alma escapou como um pássaro do laço do passarinheiro.” José escapou com o Menino; os Inocentes não escaparam. A Igreja guarda os dois fatos juntos, sem explicar o mistério até ao fim: confia que a luz vence, mesmo quando passa pela noite.",
    ],
    aprofundamentoEs: [
      "Lunes, 28 de diciembre de 2026, fiesta de los Santos Inocentes, mártires, en el cuarto día de la Octava de Navidad. Un ángel avisa a José en sueños y la Sagrada Familia huye de noche a Egipto (Mt 2,13-14); Herodes manda matar a los niños de Belén. La Navidad también tiene huida, miedo y llanto: Dios no ahorró a su propia familia la violencia del mundo.",
      "La primera lectura (1 Jn 1,5–2,2) anuncia: «Dios es luz, y en él no hay tiniebla alguna». Quien dice que está en comunión con él y anda en tinieblas miente; quien anda en la luz tiene comunión con los hermanos, y la sangre de Jesús purifica de todo pecado. La luz de la Navidad no es decoración: es un modo de andar.",
      "El Salmo 123(124) canta la liberación: «Nuestra alma escapó como un pájaro del lazo del cazador». José escapó con el Niño; los Inocentes no escaparon. La Iglesia guarda ambos hechos juntos, sin explicar el misterio hasta el fin: confía en que la luz vence, incluso cuando pasa por la noche.",
    ],
    fontes: "Liturgia de 28/12/2026: 1Jo 1,5–2,2; Sl 123(124); Mt 2,13-18.",
    fontesEs:
        "Liturgia del 28/12/2026: 1 Jn 1,5–2,2; Sal 123(124); Mt 2,13-18.",
  ),
  PublicacaoInstagram(
    id: "2026-12-27-noticia-angelus",
    data: "2026-12-27",
    titulo: "Angelus: “Quantas vezes se pede a paz, mas se quer a guerra!”",
    tituloEs: "Ángelus: «¡Cuántas veces se pide la paz, pero en realidad se quiere la guerra!»",
    secao: "Notícias",
    secaoEs: "Noticias",
    tags: ["Notícias", "Papa", "Angelus", "Paz"],
    clara: true,
    cards: [
      "assets/conteudo/2026-12-27-noticia-angelus/01.webp",
      "assets/conteudo/2026-12-27-noticia-angelus/02.webp",
      "assets/conteudo/2026-12-27-noticia-angelus/03.webp",
      "assets/conteudo/2026-12-27-noticia-angelus/04.webp",
      "assets/conteudo/2026-12-27-noticia-angelus/05.webp",
    ],
    legenda: "“Quantas vezes se pede a paz, mas, na verdade, se quer a guerra!”\n\nNo Angelus de ontem (26/12), festa de Santo Estêvão, Leão XIV lembrou que a Igreja celebra o Natal durante oito dias e denunciou a hipocrisia de quem invoca a paz preferindo a guerra. “A santidade dos mártires resplandece como luz de esperança e de conversão”, disse, pedindo coragem e perseverança para os cristãos perseguidos.\n\nHoje, domingo da Sagrada Família, reza pelos cristãos perseguidos e pelas famílias que sofrem a guerra.\n\nFoto: Praça de São Pedro no Angelus de 26/12/2026, Vatican Media. Fonte: Angelus de Leão XIV, 26/12/2026, Santa Sé (vatican.va).\n\n#PapaLeãoXIV #Angelus #Paz #SantoEstêvão #IgrejaCatólica #Dabar",
    legendaEs: "«¡Cuántas veces se pide la paz, pero en realidad se quiere la guerra!»\n\nEn el Ángelus de ayer (26/12), fiesta de San Esteban, León XIV recordó que la Iglesia celebra la Navidad durante ocho días y denunció la hipocresía de quienes invocan la paz prefiriendo la guerra. «La santidad de los mártires resplandece como luz de esperanza y de conversión», dijo, pidiendo valentía y perseverancia para los cristianos perseguidos.\n\nHoy, domingo de la Sagrada Familia, reza por los cristianos perseguidos y por las familias que sufren la guerra.\n\nFoto: Plaza de San Pedro, 26/12/2026, Vatican Media. Fuente: Ángelus de León XIV, 26/12/2026, Santa Sede (vatican.va).\n\n#PapaLeãoXIV #Angelus #Paz #SantoEstêvão #IgrejaCatólica #Dabar",
    linkInstagram: "https://www.instagram.com/p/DhcyXboG924/",
    citacao: "Quantas vezes se pede a paz, mas, na verdade, se quer a guerra!",
    citacaoEs:
        "¡Cuántas veces se pide la paz, pero en realidad se quiere la guerra!",
    referencia: "Leão XIV, Angelus de 26/12/2026, festa de Santo Estêvão",
    referenciaEs: "León XIV, Ángelus del 26/12/2026, fiesta de San Esteban",
    aprofundamento: [
      "No Angelus de sábado, 26 de dezembro de 2026, festa de Santo Estêvão, o Papa Leão XIV lembrou que a Igreja celebra o Natal durante oito dias — a Oitava — e que o Menino da manjedoura e o primeiro mártir pertencem ao mesmo mistério: quem acolhe Cristo nasce para uma vida nova, e essa vida nova, mais cedo ou mais tarde, pede coragem.",
      "Foi nesse contexto que o Papa denunciou a hipocrisia de quem invoca a paz preferindo a guerra: “Quantas vezes se pede a paz, mas, na verdade, se quer a guerra!” A frase não fala só de governos. Ela alcança também as nossas casas e comunidades, onde tantas vezes pedimos paz com a boca e alimentamos a discórdia com atitudes, silêncios e palavras que ferem.",
      "Leão XIV afirmou ainda que “a santidade dos mártires resplandece como luz de esperança e de conversão” e pediu coragem e perseverança para os cristãos perseguidos. Estêvão, apedrejado rezando pelos seus algozes, é o rosto dessa luz: a paz verdadeira não nasce da força, mas de um coração convertido que perdoa.",
      "Hoje, domingo da Sagrada Família, a publicação convida a rezar pelos cristãos perseguidos e pelas famílias que sofrem a guerra — e a começar a paz onde ela depende de nós: perdoando uma mágoa antiga, pedindo perdão e escolhendo, de verdade, a paz que pedimos a Deus.",
    ],
    aprofundamentoEs: [
      "En el Ángelus del sábado 26 de diciembre de 2026, fiesta de San Esteban, el Papa León XIV recordó que la Iglesia celebra la Navidad durante ocho días —la Octava— y que el Niño del pesebre y el primer mártir pertenecen al mismo misterio: quien acoge a Cristo nace a una vida nueva, y esa vida nueva, tarde o temprano, pide valentía.",
      "En ese contexto, el Papa denunció la hipocresía de quienes invocan la paz prefiriendo la guerra: «¡Cuántas veces se pide la paz, pero en realidad se quiere la guerra!». La frase no habla solo de los gobiernos. Alcanza también nuestras casas y comunidades, donde tantas veces pedimos paz con la boca y alimentamos la discordia con actitudes, silencios y palabras que hieren.",
      "León XIV afirmó además que «la santidad de los mártires resplandece como luz de esperanza y de conversión» y pidió valentía y perseverancia para los cristianos perseguidos. Esteban, apedreado mientras oraba por sus verdugos, es el rostro de esa luz: la paz verdadera no nace de la fuerza, sino de un corazón convertido que perdona.",
      "Hoy, domingo de la Sagrada Familia, la publicación invita a rezar por los cristianos perseguidos y por las familias que sufren la guerra, y a comenzar la paz donde depende de nosotros: perdonando una vieja herida, pidiendo perdón y eligiendo de verdad la paz que pedimos a Dios.",
    ],
    fontes: "Angelus de Leão XIV de 26/12/2026 (Santa Sé, vatican.va); foto da Praça de São Pedro no Angelus de 26/12/2026, Vatican Media.",
    fontesEs: "Ángelus de León XIV del 26/12/2026 (Santa Sede, vatican.va); foto de la Plaza de San Pedro en el Ángelus del 26/12/2026, Vatican Media.",
  ),
  PublicacaoInstagram(
    id: "2026-12-27-domingo-sagrada-familia",
    data: "2026-12-27",
    titulo: "Sagrada Família: a família, primeira Igreja",
    tituloEs: "Sagrada Familia: la familia, primera Iglesia",
    secao: "Domingo",
    secaoEs: "Domingo",
    tags: ["Sagrada Família", "Família", "Natal"],
    clara: false,
    cards: [
      "assets/conteudo/2026-12-27-domingo-sagrada-familia/01.webp",
      "assets/conteudo/2026-12-27-domingo-sagrada-familia/02.webp",
      "assets/conteudo/2026-12-27-domingo-sagrada-familia/03.webp",
      "assets/conteudo/2026-12-27-domingo-sagrada-familia/04.webp",
      "assets/conteudo/2026-12-27-domingo-sagrada-familia/05.webp",
    ],
    legenda: "A família, primeira Igreja.\n\nAntes de pregar às multidões, Jesus viveu trinta anos numa casa em Nazaré: rezou com Maria, trabalhou com José, aprendeu a obedecer e a esperar. O Salmo de hoje chama os filhos de “brotos de oliveira ao redor da tua mesa” (Sl 127(128),3): não peso, mas bênção.\n\nHoje: reza com os teus, perdoa uma mágoa antiga (Cl 3,13) e abençoa os teus com uma palavra boa. Como está a tua família neste Natal? Conta nos comentários.\n\n#SagradaFamília #SagradaFamilia #Família #AberturaÀVida #IgrejaCatólica #Dabar",
    legendaEs: "La familia, primera Iglesia.\n\nAntes de predicar a las multitudes, Jesús vivió treinta años en una casa en Nazaret: rezó con María, trabajó con José, aprendió a obedecer y a esperar. El Salmo de hoy llama a los hijos «brotes de olivo alrededor de tu mesa» (Sal 127(128),3): no un peso, sino una bendición.\n\nHoy: reza con los tuyos, perdona una vieja herida (Col 3,13) y bendice a los tuyos con una palabra buena. ¿Cómo está tu familia en esta Navidad? Cuéntanos en los comentarios.\n\n#SagradaFamília #SagradaFamilia #Família #AberturaÀVida #IgrejaCatólica #Dabar",
    linkInstagram: "https://www.instagram.com/p/DhcyKzSm5UG/",
    citacao: "Teus filhos serão como brotos de oliveira ao redor da tua mesa.",
    citacaoEs: "Tus hijos serán como brotes de olivo alrededor de tu mesa.",
    referencia: "Salmo 127(128),3",
    referenciaEs: "Salmo 127(128),3",
    aprofundamento: [
      "Antes de pregar às multidões, Jesus viveu trinta anos numa casa em Nazaré. Rezou com Maria, trabalhou com José, aprendeu a obedecer e a esperar. A maior parte da vida do Filho de Deus não foi passada em praças nem em templos, mas dentro de uma família comum, com trabalho, refeições, cansaço e oração.",
      "Por isso a Igreja chama a família de “Igreja doméstica”: é em casa que a fé se aprende primeiro, não como teoria, mas como vida partilhada. É à mesa que se aprende a agradecer; é no perdão de cada dia que se aprende a misericórdia; é cuidando dos mais fracos — crianças, idosos, doentes — que se aprende a caridade.",
      "O Salmo 127(128), cantado na Liturgia deste domingo, chama os filhos de “brotos de oliveira ao redor da tua mesa”: não um peso, mas uma bênção. A oliveira demora a crescer e vive muito tempo; assim é a família que Deus abençoa — raízes fundas, frutos que atravessam gerações.",
      "A Palavra de hoje também desce ao concreto: São Paulo pede “suportai-vos uns aos outros e perdoai-vos mutuamente” (Cl 3,13). Nenhuma família é santa porque nunca se fere; é santa porque aprende a perdoar e a recomeçar. Hoje: reza com os teus, perdoa uma mágoa antiga e abençoa os teus com uma palavra boa.",
    ],
    aprofundamentoEs: [
      "Antes de predicar a las multitudes, Jesús vivió treinta años en una casa en Nazaret. Rezó con María, trabajó con José, aprendió a obedecer y a esperar. La mayor parte de la vida del Hijo de Dios no transcurrió en plazas ni en templos, sino dentro de una familia común, con trabajo, comidas, cansancio y oración.",
      "Por eso la Iglesia llama a la familia «Iglesia doméstica»: es en casa donde la fe se aprende primero, no como teoría, sino como vida compartida. En la mesa se aprende a dar gracias; en el perdón de cada día se aprende la misericordia; cuidando a los más débiles —niños, ancianos, enfermos— se aprende la caridad.",
      "El Salmo 127(128), cantado en la Liturgia de este domingo, llama a los hijos «brotes de olivo alrededor de tu mesa»: no un peso, sino una bendición. El olivo tarda en crecer y vive mucho tiempo; así es la familia que Dios bendice: raíces profundas y frutos que atraviesan generaciones.",
      "La Palabra de hoy también baja a lo concreto: San Pablo pide «soportaos unos a otros y perdonaos mutuamente» (Col 3,13). Ninguna familia es santa porque nunca se hiere; es santa porque aprende a perdonar y a recomenzar. Hoy: reza con los tuyos, perdona una vieja herida y bendice a los tuyos con una palabra buena.",
    ],
    fontes: "Liturgia do domingo da Sagrada Família, 27/12/2026: Eclo 3,3-7.14-17a; Sl 127(128); Cl 3,12-21; Lc 2,22-40.",
    fontesEs: "Liturgia del domingo de la Sagrada Familia, 27/12/2026: Eclo 3,3-7.14-17a; Sal 127(128); Col 3,12-21; Lc 2,22-40.",
  ),
  PublicacaoInstagram(
    id: "2026-12-27-sao-joao-evangelista",
    santoId: "São João, evangelista",
    data: "2026-12-27",
    titulo: "São João Evangelista, o discípulo que Jesus amava",
    tituloEs: "San Juan Evangelista, el discípulo que Jesús amaba",
    secao: "Santo do dia",
    secaoEs: "Santo del día",
    tags: ["Santo do dia", "São João", "Evangelho"],
    clara: true,
    cards: [
      "assets/conteudo/2026-12-27-sao-joao-evangelista/01.webp",
      "assets/conteudo/2026-12-27-sao-joao-evangelista/02.webp",
      "assets/conteudo/2026-12-27-sao-joao-evangelista/03.webp",
      "assets/conteudo/2026-12-27-sao-joao-evangelista/04.webp",
      "assets/conteudo/2026-12-27-sao-joao-evangelista/05.webp",
    ],
    legenda: "São João Evangelista, o discípulo que Jesus amava.\n\nPescador da Galileia, esteve na Transfiguração, reclinou-se sobre o peito do Senhor na Última Ceia e, ao pé da cruz, recebeu Maria como mãe (Jo 19,27). É dele o Evangelho que começa: “No princípio era a Palavra” (Jo 1,1), três cartas e o Apocalipse. A águia é o seu símbolo.\n\nSão João, rogai por nós: que saibamos guardar Maria em nossa casa e anunciar a Palavra que se fez carne.\n\n#SantoDoDia #SãoJoãoEvangelista #SanJuanEvangelista #IgrejaCatólica #Dabar",
    legendaEs: "San Juan Evangelista, el discípulo que Jesús amaba.\n\nPescador de Galilea, estuvo en la Transfiguración, se reclinó sobre el pecho del Señor en la Última Cena y, al pie de la cruz, recibió a María como madre (Jn 19,27). Suyo es el Evangelio que comienza: «En el principio era la Palabra» (Jn 1,1), tres cartas y el Apocalipsis. El águila es su símbolo.\n\nSan Juan, ruega por nosotros: que sepamos guardar a María en nuestra casa y anunciar la Palabra que se hizo carne.\n\n#SantoDoDia #SãoJoãoEvangelista #SanJuanEvangelista #IgrejaCatólica #Dabar",
    linkInstagram: "https://www.instagram.com/p/Dhcx-kiG2IO/",
    citacao: "No princípio era a Palavra.",
    citacaoEs: "En el principio era la Palabra.",
    referencia: "João 1,1",
    referenciaEs: "Juan 1,1",
    aprofundamento: [
      "João era pescador da Galileia, filho de Zebedeu e irmão de Tiago. Jesus chamou-o junto ao mar, e ele deixou as redes para seguir o Mestre. Com Pedro e Tiago, formou o grupo mais próximo: esteve na Transfiguração, na agonia do Getsêmani e, na Última Ceia, reclinou-se sobre o peito do Senhor — a imagem mais terna da amizade com Cristo.",
      "Ao pé da cruz, quando quase todos fugiram, João permaneceu. E ali recebeu de Jesus a maior herança: “Eis a tua mãe” (Jo 19,27). Desde aquela hora, o discípulo acolheu Maria em sua casa. Quem fica junto à cruz recebe Maria; quem recebe Maria aprende a guardar a Palavra no coração, como ela.",
      "É de João o Evangelho que começa “No princípio era a Palavra” (Jo 1,1) — o Dabar que cria e cumpre —, três cartas sobre o amor e o Apocalipse, escrito no exílio de Patmos. O símbolo dele é a águia, porque o seu olhar voa alto: do Menino da manjedoura ele enxerga o Verbo eterno.",
      "São João, rogai por nós: que saibamos guardar Maria em nossa casa, permanecer junto à cruz sem fugir e anunciar a Palavra que se fez carne.",
    ],
    aprofundamentoEs: [
      "Juan era pescador de Galilea, hijo de Zebedeo y hermano de Santiago. Jesús lo llamó junto al mar, y él dejó las redes para seguir al Maestro. Con Pedro y Santiago formó el grupo más cercano: estuvo en la Transfiguración, en la agonía de Getsemaní y, en la Última Cena, se reclinó sobre el pecho del Señor, la imagen más tierna de la amistad con Cristo.",
      "Al pie de la cruz, cuando casi todos huyeron, Juan permaneció. Y allí recibió de Jesús la mayor herencia: «He ahí a tu madre» (Jn 19,27). Desde aquella hora, el discípulo acogió a María en su casa. Quien permanece junto a la cruz recibe a María; quien recibe a María aprende a guardar la Palabra en el corazón, como ella.",
      "De Juan es el Evangelio que comienza «En el principio era la Palabra» (Jn 1,1) —el Dabar que crea y cumple—, tres cartas sobre el amor y el Apocalipsis, escrito en el exilio de Patmos. Su símbolo es el águila, porque su mirada vuela alto: en el Niño del pesebre contempla al Verbo eterno.",
      "San Juan, ruega por nosotros: que sepamos guardar a María en nuestra casa, permanecer junto a la cruz sin huir y anunciar la Palabra que se hizo carne.",
    ],
    fontes: "Evangelho segundo São João (Jo 1,1; 13,23; 19,27); Martirológio Romano, 27 de dezembro.",
    fontesEs: "Evangelio según San Juan (Jn 1,1; 13,23; 19,27); Martirologio Romano, 27 de diciembre.",
  ),
  PublicacaoInstagram(
    id: "2026-12-27-liturgia",
    data: "2026-12-27",
    titulo: "Liturgia diária: “Os meus olhos já viram a tua salvação”",
    tituloEs: "Liturgia diaria: «Mis ojos han visto tu salvación»",
    secao: "Liturgia diária",
    secaoEs: "Liturgia diaria",
    tags: ["Liturgia diária", "Sagrada Família", "Natal"],
    clara: false,
    cards: [
      "assets/conteudo/2026-12-27-liturgia/01.webp",
      "assets/conteudo/2026-12-27-liturgia/02.webp",
      "assets/conteudo/2026-12-27-liturgia/03.webp",
      "assets/conteudo/2026-12-27-liturgia/04.webp",
      "assets/conteudo/2026-12-27-liturgia/05.webp",
    ],
    legenda: "“Os meus olhos já viram a tua salvação” (Lc 2,30).\n\nDomingo, 27 de dezembro, festa da Sagrada Família de Jesus, Maria e José, no 3º dia da Oitava de Natal. Maria e José levam o Menino ao Templo; Simeão toma-o nos braços e Ana anuncia-o a todos. E o Menino volta para Nazaré, onde “crescia e se fortalecia… e a graça de Deus estava sobre ele” (Lc 2,40).\n\nLeituras de hoje: Eclo 3,3-7.14-17a · Sl 127(128) · Cl 3,12-21 · Lc 2,22-40. As leituras completas estão nos stories.\n\n#LiturgiaDiária #SagradaFamília #OitavaDeNatal #PalavraDeDeus #IgrejaCatólica #Dabar",
    legendaEs: "«Mis ojos han visto tu salvación» (Lc 2,30).\n\nDomingo, 27 de diciembre, fiesta de la Sagrada Familia de Jesús, María y José, en el tercer día de la Octava de Navidad. María y José llevan al Niño al Templo; Simeón lo toma en brazos y Ana lo anuncia a todos. Y el Niño vuelve a Nazaret, donde «crecía y se fortalecía… y la gracia de Dios estaba sobre él» (Lc 2,40).\n\nLecturas de hoy: Eclo 3,3-7.14-17a · Sal 127(128) · Col 3,12-21 · Lc 2,22-40. Las lecturas completas están en las historias.\n\n#LiturgiaDiária #SagradaFamília #OitavaDeNatal #PalavraDeDeus #IgrejaCatólica #Dabar",
    linkInstagram: "https://www.instagram.com/p/DhcxxtcG47F/",
    citacao: "Os meus olhos já viram a tua salvação.",
    citacaoEs: "Mis ojos han visto tu salvación.",
    referencia: "Lucas 2,30",
    referenciaEs: "Lucas 2,30",
    aprofundamento: [
      "Domingo, 27 de dezembro de 2026, festa da Sagrada Família de Jesus, Maria e José, no 3º dia da Oitava de Natal. Maria e José levam o Menino ao Templo para apresentá-lo ao Senhor, como mandava a Lei. Quem os espera é um velho justo, Simeão, a quem o Espírito Santo tinha prometido que não morreria sem ver o Cristo.",
      "Simeão toma o Menino nos braços e canta: “Agora, Senhor, podes deixar o teu servo ir em paz, porque os meus olhos já viram a tua salvação” (Lc 2,29-30). É o cântico de quem esperou a vida inteira e reconhece Deus numa criança pobre, nos braços de uma mãe jovem. A profetisa Ana, viúva de oitenta e quatro anos que não saía do Templo, anuncia o Menino a todos os que esperavam a libertação de Jerusalém.",
      "As leituras do dia costuram a família inteira: o Eclesiástico pede honra ao pai e à mãe (Eclo 3,3-7.14-17a); o Salmo 127(128) canta os filhos como brotos de oliveira ao redor da mesa; São Paulo veste a família de misericórdia, bondade e perdão (Cl 3,12-21); e o Evangelho (Lc 2,22-40) termina em Nazaré, onde o Menino “crescia e se fortalecia… e a graça de Deus estava sobre ele”.",
      "A salvação que Simeão viu não ficou no Templo: voltou para uma casa. É em casa, na vida comum de Nazaré, que Deus quis crescer. Quem hoje abre a porta de casa à Palavra, como Maria e José, também pode dizer com Simeão: os meus olhos já viram a tua salvação.",
    ],
    aprofundamentoEs: [
      "Domingo, 27 de diciembre de 2026, fiesta de la Sagrada Familia de Jesús, María y José, en el tercer día de la Octava de Navidad. María y José llevan al Niño al Templo para presentarlo al Señor, como mandaba la Ley. Quien los espera es un anciano justo, Simeón, a quien el Espíritu Santo había prometido que no moriría sin ver al Cristo.",
      "Simeón toma al Niño en brazos y canta: «Ahora, Señor, puedes dejar a tu siervo ir en paz, porque mis ojos han visto tu salvación» (Lc 2,29-30). Es el cántico de quien esperó toda la vida y reconoce a Dios en un niño pobre, en brazos de una madre joven. La profetisa Ana, viuda de ochenta y cuatro años que no salía del Templo, anuncia al Niño a todos los que esperaban la liberación de Jerusalén.",
      "Las lecturas del día tejen a toda la familia: el Eclesiástico pide honrar al padre y a la madre (Eclo 3,3-7.14-17a); el Salmo 127(128) canta a los hijos como brotes de olivo alrededor de la mesa; San Pablo viste a la familia de misericordia, bondad y perdón (Col 3,12-21); y el Evangelio (Lc 2,22-40) termina en Nazaret, donde el Niño «crecía y se fortalecía… y la gracia de Dios estaba sobre él».",
      "La salvación que Simeón vio no se quedó en el Templo: volvió a una casa. Es en casa, en la vida común de Nazaret, donde Dios quiso crecer. Quien hoy abre la puerta de su casa a la Palabra, como María y José, también puede decir con Simeón: mis ojos han visto tu salvación.",
    ],
    fontes: "Liturgia de 27/12/2026: Eclo 3,3-7.14-17a; Sl 127(128); Cl 3,12-21; Lc 2,22-40.",
    fontesEs: "Liturgia del 27/12/2026: Eclo 3,3-7.14-17a; Sal 127(128); Col 3,12-21; Lc 2,22-40.",
  ),
  // Reels publicados em 26/12/2026, depois dos carrosséis do
  // dia (links DhZ5…/DhZ6…, posteriores aos DhZ4… dos
  // carrosséis) e antes do pacote de 27/12: no feed, do mais
  // recente para o mais antigo — Palavra do dia (capa
  // escura), Santo Estêvão (capa clara), O que é o Caminho
  // (capa escura). Vídeos reais embutidos offline (arquivos
  // *-v10.mp4, os finais do roteiros.md) e capa real 9:16.
  PublicacaoInstagram(
    id: "2026-12-26-reel-palavra-do-dia",
    data: "2026-12-26",
    titulo: "Palavra do dia: lâmpada para os meus pés",
    tituloEs: "Palabra del día: lámpara para mis pies",
    secao: "Palavra do dia",
    secaoEs: "Palabra del día",
    tags: ["Reel", "Palavra do dia", "Bíblia", "Salmo"],
    clara: false,
    cards: ["assets/conteudo/2026-12-26-reel-palavra-do-dia/capa.webp"],
    video: "assets/conteudo/2026-12-26-reel-palavra-do-dia/video.mp4",
    legenda: "Palavra do dia. «Tua palavra é lâmpada para os meus pés e luz para o meu caminho» (Sl 118,105). Deus não ilumina a estrada inteira de uma vez: ilumina o próximo passo. Quem escuta a Palavra todos os dias não anda no escuro, mesmo quando não enxerga o fim. Hoje, antes de decidir, escuta. Abre a Bíblia, lê devagar, e deixa a Palavra dizer onde pôr o pé.",
    legendaEs: "Palabra del día. «Tu palabra es lámpara para mis pies y luz para mi camino» (Sal 118,105). Dios no ilumina todo el camino de una vez: ilumina el próximo paso. Quien escucha la Palabra todos los días no camina en la oscuridad, aunque no vea el final. Hoy, antes de decidir, escucha. Abre la Biblia, lee despacio y deja que la Palabra diga dónde poner el pie.",
    linkInstagram: "https://www.instagram.com/dabar.catolico/reel/DhZ62kQjB3k/",
    citacao: "Tua palavra é lâmpada para os meus pés e luz para o meu caminho.",
    citacaoEs: "Tu palabra es lámpara para mis pies y luz para mi camino.",
    referencia: "Salmo 118(119),105",
    referenciaEs: "Salmo 118(119),105",
    aprofundamento: [
      "O reel parte de um versículo do Salmo 118(119), o grande salmo da Lei: «Tua palavra é lâmpada para os meus pés e luz para o meu caminho» (Sl 118,105). A imagem é precisa: a lâmpada antiga não iluminava a estrada inteira, só o chão logo à frente dos pés. É assim que Deus conduz: não mostra o mapa todo de uma vez, mostra o próximo passo.",
      "Isso muda o modo de decidir. Muitas vezes queremos enxergar o fim — a vocação inteira, o resultado, a garantia — antes de obedecer. A Palavra pede o contrário: escutar hoje e dar o passo de hoje. Quem escuta a Palavra todos os dias não anda no escuro, mesmo quando não enxerga o fim, porque a luz acompanha o caminho passo a passo.",
      "Por isso o reel termina com um convite concreto: hoje, antes de decidir, escuta. Abre a Bíblia, lê devagar, e deixa a Palavra dizer onde pôr o pé. Não é leitura rápida para cumprir uma tarefa: é deixar que uma frase da Escritura julgue e ilumine a decisão concreta que está diante de ti.",
      "A escuta diária da Palavra é um dos pilares da vida cristã — e do tripé do Caminho Neocatecumenal, junto com a Liturgia e a Comunidade. Uma lâmpada acesa cada manhã, um passo de cada vez: é assim que se atravessa a noite sem tropeçar.",
    ],
    aprofundamentoEs: [
      "El reel parte de un versículo del Salmo 118(119), el gran salmo de la Ley: «Tu palabra es lámpara para mis pies y luz para mi camino» (Sal 118,105). La imagen es precisa: la lámpara antigua no iluminaba todo el camino, solo el suelo justo delante de los pies. Así conduce Dios: no muestra todo el mapa de una vez, muestra el próximo paso.",
      "Esto cambia el modo de decidir. Muchas veces queremos ver el final —toda la vocación, el resultado, la garantía— antes de obedecer. La Palabra pide lo contrario: escuchar hoy y dar el paso de hoy. Quien escucha la Palabra todos los días no camina en la oscuridad, aunque no vea el final, porque la luz acompaña el camino paso a paso.",
      "Por eso el reel termina con una invitación concreta: hoy, antes de decidir, escucha. Abre la Biblia, lee despacio y deja que la Palabra diga dónde poner el pie. No es una lectura rápida para cumplir una tarea: es dejar que una frase de la Escritura juzgue e ilumine la decisión concreta que tienes delante.",
      "La escucha diaria de la Palabra es uno de los pilares de la vida cristiana, y del trípode del Camino Neocatecumenal, junto con la Liturgia y la Comunidad. Una lámpara encendida cada mañana, un paso cada vez: así se atraviesa la noche sin tropezar.",
    ],
    fontes: "Roteiro do reel publicado em 26/12/2026; Salmo 118(119),105.",
    fontesEs: "Guion del reel publicado el 26/12/2026; Salmo 118(119),105.",
  ),
  PublicacaoInstagram(
    id: "2026-12-26-reel-santo-estevao",
    santoId: "Santo Estêvão, primeiro mártir",
    data: "2026-12-26",
    titulo: "Santo Estêvão, o primeiro mártir",
    tituloEs: "San Esteban, el primer mártir",
    secao: "Santo do dia",
    secaoEs: "Santo del día",
    tags: ["Reel", "Santo do dia", "Santo Estêvão", "Mártir"],
    clara: true,
    cards: ["assets/conteudo/2026-12-26-reel-santo-estevao/capa.webp"],
    video: "assets/conteudo/2026-12-26-reel-santo-estevao/video.mp4",
    legenda: "Um dia depois do Natal, a Igreja celebra Santo Estêvão, o primeiro mártir. Ainda com o Menino na manjedoura, já aparece a cruz. Estêvão, cheio do Espírito Santo, viu o céu aberto e o Filho do Homem de pé, à direita de Deus (At 7,56). E, enquanto era apedrejado, rezava pelos que o matavam: «Senhor, não lhes imputes este pecado» (At 7,60). O Natal não é só ternura: é o começo de uma vida entregue. Quem nasce com Cristo, aprende a amar até o fim.",
    legendaEs: "Un día después de la Navidad, la Iglesia celebra a San Esteban, el primer mártir. Todavía con el Niño en el pesebre, ya aparece la cruz. Esteban, lleno del Espíritu Santo, vio el cielo abierto y al Hijo del Hombre de pie, a la derecha de Dios (Hch 7,56). Y, mientras era apedreado, oraba por los que lo mataban: «Señor, no les imputes este pecado» (Hch 7,60). La Navidad no es solo ternura: es el comienzo de una vida entregada. Quien nace con Cristo aprende a amar hasta el fin.",
    linkInstagram: "https://www.instagram.com/dabar.catolico/reel/DhZ5vIYTJnC/",
    citacao: "Senhor, não lhes imputes este pecado.",
    citacaoEs: "Señor, no les imputes este pecado.",
    referencia: "Atos dos Apóstolos 7,60",
    referenciaEs: "Hechos de los Apóstoles 7,60",
    aprofundamento: [
      "Um dia depois do Natal, a Igreja celebra Santo Estêvão, o primeiro mártir. A liturgia coloca lado a lado o Menino na manjedoura e o diácono apedrejado: ainda com o presépio montado, já aparece a cruz. O Natal não é só ternura — é o começo de uma vida entregue, e a Igreja faz questão de dizê-lo logo no dia seguinte.",
      "Estêvão era um dos sete diáconos escolhidos pelos apóstolos, «homem cheio de fé e do Espírito Santo» (At 6,5). Levado diante do Sinédrio, releu toda a história de Israel até Cristo; e, cheio do Espírito Santo, viu o céu aberto e «o Filho do Homem de pé, à direita de Deus» (At 7,56). De pé, como quem se levanta para acolher a sua testemunha.",
      "E, enquanto era apedrejado fora dos muros de Jerusalém, rezava pelos que o matavam: «Senhor, não lhes imputes este pecado» (At 7,60) — as mesmas palavras de Jesus na cruz. Aos pés dele estavam as vestes guardadas por um jovem chamado Saulo (At 7,58), o perseguidor que se tornaria São Paulo: a oração do mártir já estava gerando o apóstolo.",
      "Quem nasce com Cristo aprende a amar até o fim. Estêvão significa «coroa»: o primeiro a recebê-la depois de Cristo. Santo Estêvão, rogai por nós — para servir como ele serviu, falar com a sabedoria do Espírito e perdoar quem nos fere.",
    ],
    aprofundamentoEs: [
      "Un día después de la Navidad, la Iglesia celebra a San Esteban, el primer mártir. La liturgia pone lado a lado al Niño en el pesebre y al diácono apedreado: todavía con el belén montado, ya aparece la cruz. La Navidad no es solo ternura: es el comienzo de una vida entregada, y la Iglesia se encarga de decirlo al día siguiente.",
      "Esteban era uno de los siete diáconos elegidos por los apóstoles, «hombre lleno de fe y del Espíritu Santo» (Hch 6,5). Llevado ante el Sanedrín, releyó toda la historia de Israel hasta Cristo; y, lleno del Espíritu Santo, vio el cielo abierto y «al Hijo del Hombre de pie, a la derecha de Dios» (Hch 7,56). De pie, como quien se levanta para acoger a su testigo.",
      "Y, mientras era apedreado fuera de los muros de Jerusalén, oraba por los que lo mataban: «Señor, no les imputes este pecado» (Hch 7,60), las mismas palabras de Jesús en la cruz. A sus pies estaban los mantos guardados por un joven llamado Saulo (Hch 7,58), el perseguidor que se convertiría en San Pablo: la oración del mártir ya estaba engendrando al apóstol.",
      "Quien nace con Cristo aprende a amar hasta el fin. Esteban significa «corona»: el primero en recibirla después de Cristo. San Esteban, ruega por nosotros, para servir como él sirvió, hablar con la sabiduría del Espíritu y perdonar a quien nos hiere.",
    ],
    fontes: "Roteiro do reel publicado em 26/12/2026; Atos dos Apóstolos 6–7.",
    fontesEs:
        "Guion del reel publicado el 26/12/2026; Hechos de los Apóstoles 6–7.",
  ),
  PublicacaoInstagram(
    id: "2026-12-26-reel-o-que-e-o-caminho",
    data: "2026-12-26",
    titulo: "O que é o Caminho Neocatecumenal?",
    tituloEs: "¿Qué es el Camino Neocatecumenal?",
    secao: "Caminho Neocatecumenal",
    secaoEs: "Camino Neocatecumenal",
    tags: [
      "Reel",
      "Caminho Neocatecumenal",
      "Kiko Argüello",
      "Carmen Hernández",
    ],
    clara: false,
    cards: ["assets/conteudo/2026-12-26-reel-o-que-e-o-caminho/capa.webp"],
    video: "assets/conteudo/2026-12-26-reel-o-que-e-o-caminho/video.mp4",
    legenda: "O que é o Caminho Neocatecumenal? É uma iniciação cristã dentro da Igreja Católica. Nasceu em 1964, nas barracas de Palomeras Altas, em Madri, com Kiko Argüello e Carmen Hernández. Não é um movimento à parte: é um caminho de redescoberta do Batismo, vivido em pequenas comunidades. Sustenta-se num tripé: a Palavra de Deus, a Liturgia e a Comunidade. Escutando a Palavra, celebrando a Eucaristia e caminhando juntos, o cristão aprende, passo a passo, a viver a fé na vida concreta.",
    legendaEs: "¿Qué es el Camino Neocatecumenal? Es una iniciación cristiana dentro de la Iglesia Católica. Nació en 1964, en las barracas de Palomeras Altas, en Madrid, con Kiko Argüello y Carmen Hernández. No es un movimiento aparte: es un camino de redescubrimiento del Bautismo, vivido en pequeñas comunidades. Se sostiene en un trípode: la Palabra de Dios, la Liturgia y la Comunidad. Escuchando la Palabra, celebrando la Eucaristía y caminando juntos, el cristiano aprende, paso a paso, a vivir la fe en la vida concreta.",
    linkInstagram: "https://www.instagram.com/dabar.catolico/reel/DhZ5NAGT4be/",
    citacao: "Escutando a Palavra, celebrando a Eucaristia e caminhando juntos, o cristão aprende a viver a fé na vida concreta.",
    citacaoEs: "Escuchando la Palabra, celebrando la Eucaristía y caminando juntos, el cristiano aprende a vivir la fe en la vida concreta.",
    referencia: "Roteiro do reel, 26/12/2026",
    referenciaEs: "Guion del reel, 26/12/2026",
    aprofundamento: [
      "O Caminho Neocatecumenal é uma iniciação cristã dentro da Igreja Católica — não um movimento à parte, nem uma igreja paralela, mas um itinerário de formação na fé, ao serviço das paróquias e das dioceses. O nome diz o essencial: «neocatecumenal» é um novo catecumenato, como o dos primeiros séculos, para quem já foi batizado mas nunca viveu a fé de forma adulta.",
      "Nasceu em 1964, nas barracas de Palomeras Altas, em Madri, com Kiko Argüello e Carmen Hernández, no meio dos mais pobres. Ali, escutando a Palavra com os últimos, nasceu uma comunidade — e a experiência de que a fé se redescobre voltando às fontes: a escuta, a celebração e a vida partilhada.",
      "É, portanto, um caminho de redescoberta do Batismo, vivido em pequenas comunidades. Sustenta-se num tripé: a Palavra de Deus, a Liturgia e a Comunidade. Sem um dos pés, o tripé cai: Palavra sem liturgia vira ideia; liturgia sem comunidade vira rito vazio; comunidade sem Palavra vira apenas grupo de amigos.",
      "Escutando a Palavra, celebrando a Eucaristia e caminhando juntos, o cristão aprende, passo a passo, a viver a fé na vida concreta — no trabalho, na família, no sofrimento e na festa. É essa a proposta que o reel apresenta em menos de um minuto: não uma teoria sobre Deus, mas um caminho para O encontrar.",
    ],
    aprofundamentoEs: [
      "El Camino Neocatecumenal es una iniciación cristiana dentro de la Iglesia Católica: no un movimiento aparte ni una iglesia paralela, sino un itinerario de formación en la fe, al servicio de las parroquias y las diócesis. El nombre dice lo esencial: «neocatecumenal» es un nuevo catecumenado, como el de los primeros siglos, para quien ya fue bautizado pero nunca vivió la fe de forma adulta.",
      "Nació en 1964, en las barracas de Palomeras Altas, en Madrid, con Kiko Argüello y Carmen Hernández, en medio de los más pobres. Allí, escuchando la Palabra con los últimos, nació una comunidad, y la experiencia de que la fe se redescubre volviendo a las fuentes: la escucha, la celebración y la vida compartida.",
      "Es, por tanto, un camino de redescubrimiento del Bautismo, vivido en pequeñas comunidades. Se sostiene en un trípode: la Palabra de Dios, la Liturgia y la Comunidad. Sin una de las patas, el trípode se cae: Palabra sin liturgia se vuelve idea; liturgia sin comunidad, rito vacío; comunidad sin Palabra, solo un grupo de amigos.",
      "Escuchando la Palabra, celebrando la Eucaristía y caminando juntos, el cristiano aprende, paso a paso, a vivir la fe en la vida concreta: en el trabajo, en la familia, en el sufrimiento y en la fiesta. Es la propuesta que el reel presenta en menos de un minuto: no una teoría sobre Dios, sino un camino para encontrarlo.",
    ],
    fontes: "Roteiro do reel publicado em 26/12/2026.",
    fontesEs: "Guion del reel publicado el 26/12/2026.",
  ),
  PublicacaoInstagram(
    id: "2026-12-26-noticia-urbi-et-orbi",
    data: "2026-12-26",
    titulo: "Urbi et Orbi: “Somos todos preciosos aos olhos de Deus!”",
    tituloEs: "Urbi et Orbi: «¡Todos somos preciosos a los ojos de Dios!»",
    secao: "Notícias",
    secaoEs: "Noticias",
    tags: ["Notícias", "Papa", "Natal", "Paz"],
    clara: true,
    cards: [
      "assets/conteudo/2026-12-26-noticia-urbi-et-orbi/01.webp",
      "assets/conteudo/2026-12-26-noticia-urbi-et-orbi/02.webp",
      "assets/conteudo/2026-12-26-noticia-urbi-et-orbi/03.webp",
      "assets/conteudo/2026-12-26-noticia-urbi-et-orbi/04.webp",
      "assets/conteudo/2026-12-26-noticia-urbi-et-orbi/05.webp",
    ],
    legenda: "“Somos todos preciosos aos olhos de Deus!”\n\nNa mensagem de Natal e bênção Urbi et Orbi de ontem (25/12), Leão XIV pediu: “Deus fez-se homem por nós; despertemos, levantemo-nos, retomemos a consciência do que significa ser humano e agir com humanidade!”\n\nO Papa nomeou a escuridão e o frio das crianças da Ucrânia, de Gaza e do Sudão, denunciou “graves violações do direito humanitário” e alertou, na Missa do Dia, para os desafios da inteligência artificial e dos interesses econômicos que procuram controlar a humanidade.\n\nConcluiu suplicando ao Menino, Príncipe da Paz: “Pedimos-Te que concedas a Tua paz aos nossos corações, às nossas famílias, aos nossos países e ao mundo inteiro”.\n\nHoje, festa de Santo Estêvão, reza com ele pelas crianças da Ucrânia, de Gaza e do Sudão.\n\nFoto: Leão XIV no Urbi et Orbi de 25/12/2026, Vatican News. Fontes: mensagem de Natal de Leão XIV (25/12/2026), ACI Digital e Vatican News.\n\n#PapaLeãoXIV #UrbiEtOrbi #Natal #Paz #IgrejaCatólica #Dabar",
    legendaEs: "«¡Todos somos preciosos a los ojos de Dios!»\n\nEn el mensaje de Navidad y bendición Urbi et Orbi de ayer (25/12), León XIV pidió: «Dios se hizo hombre por nosotros; despertemos, levantémonos, recuperemos la conciencia de lo que significa ser humano y actuar con humanidad».\n\nEl Papa nombró la oscuridad y el frío de los niños de Ucrania, de Gaza y de Sudán, denunció «graves violaciones del derecho humanitario» y alertó, en la Misa del Día, sobre los desafíos de la inteligencia artificial y de los intereses económicos que buscan controlar a la humanidad.\n\nConcluyó suplicando al Niño, Príncipe de la Paz: «Te pedimos que concedas tu paz a nuestros corazones, a nuestras familias, a nuestros países y al mundo entero».\n\nHoy, fiesta de San Esteban, reza con él por los niños de Ucrania, de Gaza y de Sudán.\n\nFoto: León XIV en el Urbi et Orbi del 25/12/2026, Vatican News. Fuentes: mensaje de Navidad de León XIV (25/12/2026), ACI Digital y Vatican News.\n\n#PapaLeãoXIV #UrbiEtOrbi #Natal #Paz #IgrejaCatólica #Dabar",
    linkInstagram: "https://www.instagram.com/dabar.catolico/p/DhZ44a7G_nu/",
    citacao: "Somos todos preciosos aos olhos de Deus!",
    citacaoEs: "¡Todos somos preciosos a los ojos de Dios!",
    referencia: "Leão XIV, mensagem de Natal e bênção Urbi et Orbi, 25/12/2026",
    referenciaEs:
        "León XIV, mensaje de Navidad y bendición Urbi et Orbi, 25/12/2026",
    aprofundamento: [
      "Na mensagem de Natal e bênção Urbi et Orbi de 25 de dezembro de 2026 — “à cidade e ao mundo”, da sacada central da Basílica de São Pedro —, Leão XIV pediu: “Deus fez-se homem por nós; despertemos, levantemo-nos, retomemos a consciência do que significa ser humano e agir com humanidade!”",
      "O Papa nomeou a escuridão e o frio das crianças da Ucrânia, de Gaza e do Sudão, denunciou “graves violações do direito humanitário” e alertou, na Missa do Dia, para os desafios da inteligência artificial e dos interesses econômicos que procuram controlar a humanidade. O Natal, na boca do Papa, não é fuga da realidade: é o critério para julgá-la.",
      "A frase que dá título a esta publicação resume a mensagem: “Somos todos preciosos aos olhos de Deus!” Se Deus se fez criança por nós, nenhuma vida é descartável — nem a da criança sob as bombas, nem a do idoso esquecido, nem a tua.",
      "Leão XIV concluiu suplicando ao Menino, Príncipe da Paz: “Pedimos-Te que concedas a Tua paz aos nossos corações, às nossas famílias, aos nossos países e ao mundo inteiro”. Hoje, festa de Santo Estêvão, reza com ele pelas crianças da Ucrânia, de Gaza e do Sudão.",
    ],
    aprofundamentoEs: [
      "En el mensaje de Navidad y bendición Urbi et Orbi del 25 de diciembre de 2026 —«a la ciudad y al mundo», desde el balcón central de la Basílica de San Pedro—, León XIV pidió: «Dios se hizo hombre por nosotros; despertemos, levantémonos, recuperemos la conciencia de lo que significa ser humano y actuar con humanidad».",
      "El Papa nombró la oscuridad y el frío de los niños de Ucrania, de Gaza y de Sudán, denunció «graves violaciones del derecho humanitario» y alertó, en la Misa del Día, sobre los desafíos de la inteligencia artificial y de los intereses económicos que buscan controlar a la humanidad. La Navidad, en boca del Papa, no es huida de la realidad: es el criterio para juzgarla.",
      "La frase que da título a esta publicación resume el mensaje: «¡Todos somos preciosos a los ojos de Dios!». Si Dios se hizo niño por nosotros, ninguna vida es descartable: ni la del niño bajo las bombas, ni la del anciano olvidado, ni la tuya.",
      "León XIV concluyó suplicando al Niño, Príncipe de la Paz: «Te pedimos que concedas tu paz a nuestros corazones, a nuestras familias, a nuestros países y al mundo entero». Hoy, fiesta de San Esteban, reza con él por los niños de Ucrania, de Gaza y de Sudán.",
    ],
    fontes: "Mensagem de Natal de Leão XIV e bênção Urbi et Orbi, 25/12/2026 (Vatican News); ACI Digital; foto do Urbi et Orbi de 25/12/2026, Vatican News.",
    fontesEs: "Mensaje de Navidad de León XIV y bendición Urbi et Orbi, 25/12/2026 (Vatican News); ACI Digital; foto del Urbi et Orbi del 25/12/2026, Vatican News.",
  ),
  PublicacaoInstagram(
    id: "2026-12-26-maria-guardava",
    data: "2026-12-26",
    titulo: "Maria guardava todas estas coisas no coração",
    tituloEs: "María guardaba todas estas cosas en su corazón",
    secao: "Maria e oração",
    secaoEs: "María y oración",
    tags: ["Maria", "Oração", "Terço", "Natal"],
    clara: false,
    cards: [
      "assets/conteudo/2026-12-26-maria-guardava/01.webp",
      "assets/conteudo/2026-12-26-maria-guardava/02.webp",
      "assets/conteudo/2026-12-26-maria-guardava/03.webp",
      "assets/conteudo/2026-12-26-maria-guardava/04.webp",
      "assets/conteudo/2026-12-26-maria-guardava/05.webp",
    ],
    legenda: "“Maria guardava todas estas coisas no coração” (Lc 2,19).\n\nOs pastores voltaram glorificando a Deus; Maria ficou, meditando. O sábado é o dia de Maria — e na Oitava de Natal ela ensina o que fazer depois da ceia, dos presentes e das visitas: guardar.\n\nGuarda três coisas deste Natal: uma palavra das leituras, um rosto que Deus te mostrou e um perdão, como o de Estêvão hoje. E reza o terço com os olhos na manjedoura: os mistérios gozosos são o Natal rezado.\n\nO que você vai guardar deste Natal? Conta nos comentários.\n\n#Maria #NossaSenhora #Terço #OitavaDeNatal #VidaDeOração #Dabar",
    legendaEs: "«María guardaba todas estas cosas en su corazón» (Lc 2,19).\n\nLos pastores volvieron glorificando a Dios; María se quedó, meditando. El sábado es el día de María, y en la Octava de Navidad ella enseña qué hacer después de la cena, los regalos y las visitas: guardar.\n\nGuarda tres cosas de esta Navidad: una palabra de las lecturas, un rostro que Dios te mostró y un perdón, como el de Esteban hoy. Y reza el rosario con los ojos en el pesebre: los misterios gozosos son la Navidad rezada.\n\n¿Qué vas a guardar de esta Navidad? Cuéntanos en los comentarios.\n\n#Maria #NossaSenhora #Terço #OitavaDeNatal #VidaDeOração #Dabar",
    linkInstagram: "https://www.instagram.com/dabar.catolico/p/DhZ4wJpG3aT/",
    citacao: "Maria guardava todas estas coisas no coração.",
    citacaoEs: "María guardaba todas estas cosas en su corazón.",
    referencia: "Lucas 2,19",
    referenciaEs: "Lucas 2,19",
    aprofundamento: [
      "Os pastores voltaram glorificando a Deus; Maria ficou, meditando. São Lucas resume a atitude dela numa frase que atravessa os séculos: “Maria guardava todas estas coisas, meditando-as no seu coração” (Lc 2,19). Ela não entendeu tudo de uma vez — nem a anunciação, nem o nascimento numa manjedoura, nem a visita dos pastores —, mas guardou cada fato sem descartar nada.",
      "Guardar não é esquecer, nem fugir. É conservar a Palavra e os acontecimentos no coração até que Deus os explique com o tempo. Num mundo de barulho e pressa, Maria ensina outra velocidade: a da escuta que amadurece. Quem guarda não fica refém da primeira impressão.",
      "O sábado é o dia de Maria — e na Oitava de Natal ela ensina o que fazer depois da ceia, dos presentes e das visitas: guardar. Guarda três coisas deste Natal: uma palavra das leituras, um rosto que Deus te mostrou e um perdão, como o de Estêvão, celebrado hoje.",
      "E reza o terço com os olhos na manjedoura: os mistérios gozosos são o Natal rezado — a Anunciação, a Visitação, o Nascimento, a Apresentação e o Menino encontrado no Templo. Com Maria, cada mistério guardado no coração vira vida nova.",
    ],
    aprofundamentoEs: [
      "Los pastores volvieron glorificando a Dios; María se quedó, meditando. San Lucas resume su actitud en una frase que atraviesa los siglos: «María guardaba todas estas cosas, meditándolas en su corazón» (Lc 2,19). Ella no lo entendió todo de una vez —ni la anunciación, ni el nacimiento en un pesebre, ni la visita de los pastores—, pero guardó cada hecho sin descartar nada.",
      "Guardar no es olvidar ni huir. Es conservar la Palabra y los acontecimientos en el corazón hasta que Dios los explique con el tiempo. En un mundo de ruido y prisa, María enseña otra velocidad: la de la escucha que madura. Quien guarda no queda rehén de la primera impresión.",
      "El sábado es el día de María, y en la Octava de Navidad ella enseña qué hacer después de la cena, los regalos y las visitas: guardar. Guarda tres cosas de esta Navidad: una palabra de las lecturas, un rostro que Dios te mostró y un perdón, como el de Esteban, celebrado hoy.",
      "Y reza el rosario con los ojos en el pesebre: los misterios gozosos son la Navidad rezada —la Anunciación, la Visitación, el Nacimiento, la Presentación y el Niño hallado en el Templo—. Con María, cada misterio guardado en el corazón se convierte en vida nueva.",
    ],
    fontes: "Lucas 2,19; Liturgia da Oitava de Natal, 26/12/2026.",
    fontesEs: "Lucas 2,19; Liturgia de la Octava de Navidad, 26/12/2026.",
  ),
  PublicacaoInstagram(
    id: "2026-12-26-santo-estevao",
    santoId: "Santo Estêvão, primeiro mártir",
    data: "2026-12-26",
    titulo: "Santo Estêvão, o primeiro mártir",
    tituloEs: "San Esteban, el primer mártir",
    secao: "Santo do dia",
    secaoEs: "Santo del día",
    tags: ["Santo do dia", "Santo Estêvão", "Mártir"],
    clara: true,
    cards: [
      "assets/conteudo/2026-12-26-santo-estevao/01.webp",
      "assets/conteudo/2026-12-26-santo-estevao/02.webp",
      "assets/conteudo/2026-12-26-santo-estevao/03.webp",
      "assets/conteudo/2026-12-26-santo-estevao/04.webp",
      "assets/conteudo/2026-12-26-santo-estevao/05.webp",
    ],
    legenda: "Santo Estêvão, o primeiro mártir.\n\nUm dos sete diáconos escolhidos pelos apóstolos, “homem cheio de fé e do Espírito Santo” (At 6,5), Estêvão foi apedrejado fora dos muros de Jerusalém por volta do ano 34, depois de ver “o Filho do Homem de pé, à direita de Deus” (At 7,56).\n\nAs testemunhas depuseram as vestes aos pés de um jovem chamado Saulo (At 7,58) — o perseguidor que, tocado também pela oração de Estêvão pelos algozes, se tornaria São Paulo. Estêvão significa “coroa”: o primeiro a recebê-la depois de Cristo.\n\nSanto Estêvão, rogai por nós: que saibamos servir, falar com a sabedoria do Espírito e perdoar quem nos fere.\n\nImagens: painel clássico de Santo Estêvão com as pedras e a palma; O martírio de Santo Estêvão, Fra Angelico (séc. XV).\n\n#SantoDoDia #SantoEstêvão #Protomártir #IgrejaCatólica #Dabar",
    legendaEs: "San Esteban, el primer mártir.\n\nUno de los siete diáconos elegidos por los apóstoles, «hombre lleno de fe y del Espíritu Santo» (Hch 6,5), Esteban fue apedreado fuera de los muros de Jerusalén hacia el año 34, después de ver «al Hijo del Hombre de pie, a la derecha de Dios» (Hch 7,56).\n\nLos testigos depositaron sus mantos a los pies de un joven llamado Saulo (Hch 7,58), el perseguidor que, tocado también por la oración de Esteban por sus verdugos, se convertiría en San Pablo. Esteban significa «corona»: el primero en recibirla después de Cristo.\n\nSan Esteban, ruega por nosotros: que sepamos servir, hablar con la sabiduría del Espíritu y perdonar a quien nos hiere.\n\nImágenes: panel clásico de San Esteban con las piedras y la palma; El martirio de San Esteban, Fra Angelico (s. XV).\n\n#SantoDoDia #SantoEstêvão #Protomártir #IgrejaCatólica #Dabar",
    linkInstagram: "https://www.instagram.com/dabar.catolico/p/DhZ4pJuGyev/",
    citacao: "Senhor Jesus, recebe o meu espírito.",
    citacaoEs: "Señor Jesús, recibe mi espíritu.",
    referencia: "Atos dos Apóstolos 7,59",
    referenciaEs: "Hechos de los Apóstoles 7,59",
    aprofundamento: [
      "Estêvão foi um dos sete diáconos escolhidos pelos apóstolos para servir às mesas e cuidar das viúvas: “homem cheio de fé e do Espírito Santo” (At 6,5). Cheio de graça e de poder, fazia prodígios entre o povo, e ninguém conseguia resistir “à sabedoria e ao Espírito com que ele falava” (At 6,10).",
      "Levado diante do Sinédrio, fez a defesa mais longa dos Atos dos Apóstolos, relendo toda a história de Israel até Cristo. No fim, cheio do Espírito Santo, viu o céu aberto e “o Filho do Homem de pé, à direita de Deus” (At 7,56). Foi arrastado para fora da cidade e apedrejado, por volta do ano 34 — o primeiro mártir da Igreja, celebrado no dia seguinte ao Natal.",
      "As testemunhas depuseram as vestes aos pés de um jovem chamado Saulo (At 7,58) — o perseguidor que, tocado também pela oração de Estêvão pelos algozes (“Senhor, não lhes imputes este pecado”, At 7,60), se tornaria São Paulo. A Igreja nasce do sangue de um diácono que perdoa.",
      "Estêvão significa “coroa”: o primeiro a recebê-la depois de Cristo. Santo Estêvão, rogai por nós: que saibamos servir, falar com a sabedoria do Espírito e perdoar quem nos fere.",
    ],
    aprofundamentoEs: [
      "Esteban fue uno de los siete diáconos elegidos por los apóstoles para servir a las mesas y cuidar a las viudas: «hombre lleno de fe y del Espíritu Santo» (Hch 6,5). Lleno de gracia y de poder, hacía prodigios entre el pueblo, y nadie podía resistir «a la sabiduría y al Espíritu con que hablaba» (Hch 6,10).",
      "Llevado ante el Sanedrín, pronunció la defensa más larga de los Hechos de los Apóstoles, releyendo toda la historia de Israel hasta Cristo. Al final, lleno del Espíritu Santo, vio el cielo abierto y «al Hijo del Hombre de pie, a la derecha de Dios» (Hch 7,56). Fue arrastrado fuera de la ciudad y apedreado, hacia el año 34: el primer mártir de la Iglesia, celebrado al día siguiente de la Navidad.",
      "Los testigos depositaron sus mantos a los pies de un joven llamado Saulo (Hch 7,58), el perseguidor que, tocado también por la oración de Esteban por sus verdugos («Señor, no les imputes este pecado», Hch 7,60), se convertiría en San Pablo. La Iglesia nace de la sangre de un diácono que perdona.",
      "Esteban significa «corona»: el primero en recibirla después de Cristo. San Esteban, ruega por nosotros: que sepamos servir, hablar con la sabiduría del Espíritu y perdonar a quien nos hiere.",
    ],
    fontes: "Atos dos Apóstolos 6–7; Martirológio Romano, 26 de dezembro. Imagens da publicação: painel clássico de Santo Estêvão com as pedras e a palma; O martírio de Santo Estêvão, Fra Angelico (séc. XV).",
    fontesEs: "Hechos de los Apóstoles 6–7; Martirologio Romano, 26 de diciembre. Imágenes de la publicación: panel clásico de San Esteban con las piedras y la palma; El martirio de San Esteban, Fra Angelico (s. XV).",
  ),
  PublicacaoInstagram(
    id: "2026-12-26-liturgia",
    data: "2026-12-26",
    titulo: "Liturgia diária: “Estou vendo o céu aberto”",
    tituloEs: "Liturgia diaria: «Veo el cielo abierto»",
    secao: "Liturgia diária",
    secaoEs: "Liturgia diaria",
    tags: ["Liturgia diária", "Santo Estêvão", "Natal"],
    clara: false,
    cards: [
      "assets/conteudo/2026-12-26-liturgia/01.webp",
      "assets/conteudo/2026-12-26-liturgia/02.webp",
      "assets/conteudo/2026-12-26-liturgia/03.webp",
      "assets/conteudo/2026-12-26-liturgia/04.webp",
      "assets/conteudo/2026-12-26-liturgia/05.webp",
    ],
    legenda: "Ontem, o Menino na manjedoura. Hoje, o primeiro mártir.\n\nSábado, 26 de dezembro, festa de Santo Estêvão, protomártir, no 2º dia da Oitava de Natal. A Igreja não separa o Natal da cruz: Estêvão, cheio de graça e de poder, viu o céu aberto e entregou o espírito dizendo: “Senhor Jesus, recebe o meu espírito” (At 7,59) — e ainda rezou pelos que o apedrejavam.\n\nLeituras de hoje: At 6,8-10; 7,54-59 · Sl 30(31) · Mt 10,17-22. No Evangelho, Jesus promete: “não sereis vós que havereis de falar, mas sim o Espírito do vosso Pai” (Mt 10,20), e “aquele que perseverar até o fim será salvo” (Mt 10,22).\n\nAs leituras completas estão nos stories. Reza hoje por quem é perseguido por causa da fé.\n\n#LiturgiaDiária #SantoEstêvão #OitavaDeNatal #PalavraDeDeus #IgrejaCatólica #Dabar",
    legendaEs: "Ayer, el Niño en el pesebre. Hoy, el primer mártir.\n\nSábado, 26 de diciembre, fiesta de San Esteban, protomártir, en el segundo día de la Octava de Navidad. La Iglesia no separa la Navidad de la cruz: Esteban, lleno de gracia y de poder, vio el cielo abierto y entregó su espíritu diciendo: «Señor Jesús, recibe mi espíritu» (Hch 7,59), y todavía oró por quienes lo apedreaban.\n\nLecturas de hoy: Hch 6,8-10; 7,54-59 · Sal 30(31) · Mt 10,17-22. En el Evangelio, Jesús promete: «no seréis vosotros los que habléis, sino el Espíritu de vuestro Padre» (Mt 10,20), y «el que persevere hasta el fin se salvará» (Mt 10,22).\n\nLas lecturas completas están en las historias. Reza hoy por quienes son perseguidos a causa de la fe.\n\n#LiturgiaDiária #SantoEstêvão #OitavaDeNatal #PalavraDeDeus #IgrejaCatólica #Dabar",
    linkInstagram: "https://www.instagram.com/dabar.catolico/p/DhZ4g9Cm4Ab/",
    citacao:
        "Estou vendo o céu aberto e o Filho do Homem de pé, à direita de Deus.",
    citacaoEs: "Veo el cielo abierto y al Hijo del Hombre de pie, a la derecha de Dios.",
    referencia: "Atos dos Apóstolos 7,56",
    referenciaEs: "Hechos de los Apóstoles 7,56",
    aprofundamento: [
      "Ontem, o Menino na manjedoura. Hoje, o primeiro mártir. Sábado, 26 de dezembro de 2026, festa de Santo Estêvão, protomártir, no 2º dia da Oitava de Natal. A Igreja não separa o Natal da cruz: o mesmo Cristo que nasce pobre em Belém é aquele por quem Estêvão entrega a vida em Jerusalém.",
      "A primeira leitura (At 6,8-10; 7,54-59) mostra Estêvão, cheio de graça e de poder, diante dos que o apedrejam. Ele vê o céu aberto e entrega o espírito dizendo: “Senhor Jesus, recebe o meu espírito” (At 7,59) — e ainda reza pelos que o matam. O Salmo 30(31) responde com a confiança de quem se entrega nas mãos de Deus: “Nas tuas mãos entrego o meu espírito”.",
      "No Evangelho (Mt 10,17-22), Jesus prepara os discípulos para a perseguição e promete: “não sereis vós que havereis de falar, mas sim o Espírito do vosso Pai” (Mt 10,20). E conclui: “aquele que perseverar até o fim será salvo” (Mt 10,22). Estêvão é a primeira prova viva dessa promessa.",
      "O céu que se abriu sobre Belém para os pastores abre-se hoje sobre Estêvão. Quem acolhe o Menino recebe também a força de testemunhar. Reza hoje por quem é perseguido por causa da fé — e pede a graça de perdoar, como Estêvão, quem te fere.",
    ],
    aprofundamentoEs: [
      "Ayer, el Niño en el pesebre. Hoy, el primer mártir. Sábado, 26 de diciembre de 2026, fiesta de San Esteban, protomártir, en el segundo día de la Octava de Navidad. La Iglesia no separa la Navidad de la cruz: el mismo Cristo que nace pobre en Belén es aquel por quien Esteban entrega la vida en Jerusalén.",
      "La primera lectura (Hch 6,8-10; 7,54-59) muestra a Esteban, lleno de gracia y de poder, ante quienes lo apedrean. Ve el cielo abierto y entrega su espíritu diciendo: «Señor Jesús, recibe mi espíritu» (Hch 7,59), y todavía ora por quienes lo matan. El Salmo 30(31) responde con la confianza de quien se entrega en manos de Dios: «En tus manos encomiendo mi espíritu».",
      "En el Evangelio (Mt 10,17-22), Jesús prepara a los discípulos para la persecución y promete: «no seréis vosotros los que habléis, sino el Espíritu de vuestro Padre» (Mt 10,20). Y concluye: «el que persevere hasta el fin se salvará» (Mt 10,22). Esteban es la primera prueba viva de esa promesa.",
      "El cielo que se abrió sobre Belén para los pastores se abre hoy sobre Esteban. Quien acoge al Niño recibe también la fuerza de testimoniar. Reza hoy por quienes son perseguidos a causa de la fe, y pide la gracia de perdonar, como Esteban, a quien te hiere.",
    ],
    fontes:
        "Liturgia de 26/12/2026: At 6,8-10; 7,54-59; Sl 30(31); Mt 10,17-22.",
    fontesEs: "Liturgia del 26/12/2026: Hch 6,8-10; 7,54-59; Sal 30(31); Mt 10,17-22.",
  ),
  PublicacaoInstagram(
    id: "2026-12-25-noticia-paz-do-natal",
    data: "2026-12-25",
    titulo: "“Que esta paz do Natal cresça e se espalhe por todo o mundo”",
    tituloEs:
        "«Que esta paz de la Navidad crezca y se extienda por todo el mundo»",
    secao: "Notícias",
    secaoEs: "Noticias",
    tags: ["Notícias", "Papa", "Natal", "Paz"],
    clara: true,
    cards: [
      "assets/conteudo/2026-12-25-noticia-paz-do-natal/01.webp",
      "assets/conteudo/2026-12-25-noticia-paz-do-natal/02.webp",
      "assets/conteudo/2026-12-25-noticia-paz-do-natal/03.webp",
      "assets/conteudo/2026-12-25-noticia-paz-do-natal/04.webp",
      "assets/conteudo/2026-12-25-noticia-paz-do-natal/05.webp",
    ],
    legenda: "“Que esta paz do Natal cresça e se espalhe, hoje, por todo o mundo.”\n\nFoi assim que Leão XIV terminou a homilia da Missa da Noite de Natal, na Basílica de São Pedro. O Papa disse que Deus respondeu “à busca de alegria, luz, liberdade, paz e vida” fazendo-se homem e companheiro de caminho, e que “o caminho da vida está na caridade, na humildade, no dom”.\n\nA frase chega num Natal concreto: Rússia e Ucrânia cumprem a primeira de três tréguas de 48 horas — Natal, Ano Novo e Natal ortodoxo. Antes da pausa, ataques russos tinham matado pelo menos 15 pessoas e ferido mais de 60. Na véspera, o Papa telefonou a Zelensky: segundo o Vaticano, reafirmou a solidariedade com o povo ucraniano e “a urgência de favorecer o diálogo para uma paz justa e duradoura”, com a esperança de que a trégua abra caminho para um cessar-fogo definitivo.\n\nHoje, às 6h de Brasília, o Papa preside à Missa do Dia; às 8h, profere a mensagem de Natal com a bênção Urbi et Orbi. Reza hoje pela Ucrânia, pela Rússia e por todas as terras onde o Natal se celebra debaixo de guerra.\n\nFontes: homilia da Missa da Noite (vatican.va, 24/12/2026); Sala de Imprensa da Santa Sé, celebrações do Tempo do Natal 2026–2027; imprensa internacional sobre a trégua de Natal. Foto: Leão XIV no Natal de 2025 (Vatican Media).\n\n#IgrejaCatólica #PapaLeãoXIV #Natal #UrbiEtOrbi #Paz #Ucrânia #Dabar",
    legendaEs: "«Que esta paz de la Navidad crezca y se extienda, hoy, por todo el mundo».\n\nAsí terminó León XIV la homilía de la Misa de la Noche de Navidad, en la Basílica de San Pedro. El Papa dijo que Dios respondió «a la búsqueda de alegría, luz, libertad, paz y vida» haciéndose hombre y compañero de camino, y que «el camino de la vida está en la caridad, en la humildad, en el don».\n\nLa frase llega en una Navidad concreta: Rusia y Ucrania cumplieron la primera de tres treguas de 48 horas —Navidad, Año Nuevo y Navidad ortodoxa— acordadas con mediación de Estados Unidos. La pausa de Navidad comenzó en la noche del 23 al 24 de diciembre y duró hasta el final del día 25. Antes de ella, ataques rusos habían matado al menos a 15 personas y herido a más de 60.\n\nEn la víspera de las fiestas, el Papa telefoneó a Zelenski: según el Vaticano, reafirmó la solidaridad con el pueblo ucraniano y «la urgencia de favorecer el diálogo para una paz justa y duradera», con la esperanza de que la tregua abra camino a un alto el fuego definitivo. Ambos hablaron también del intercambio de prisioneros.\n\nHoy, a las 6 h de Brasilia, el Papa preside la Misa del Día; a las 8 h, pronuncia el mensaje de Navidad con la bendición Urbi et Orbi. Reza hoy por Ucrania, por Rusia y por todas las tierras donde la Navidad se celebra bajo la guerra.\n\nFuentes: homilía de la Misa de la Noche (vatican.va, 24/12/2026); Oficina de Prensa de la Santa Sede, celebraciones del Tiempo de Navidad 2026–2027; prensa internacional sobre la tregua de Navidad. Foto: León XIV en la Navidad de 2025 (Vatican Media).\n\n#IgrejaCatólica #PapaLeãoXIV #Natal #UrbiEtOrbi #Paz #Ucrânia #Dabar",
    linkInstagram: "https://www.instagram.com/p/DhXoauQm5OP/",
    citacao:
        "Que esta paz do Natal cresça e se espalhe, hoje, por todo o mundo.",
    citacaoEs: "Que esta paz de la Navidad crezca y se extienda, hoy, por todo el mundo.",
    referencia: "Leão XIV, homilia da Missa da Noite de Natal, 24/12/2026",
    referenciaEs:
        "León XIV, homilía de la Misa de la Noche de Navidad, 24/12/2026",
    aprofundamento: [
      "Foi assim que Leão XIV terminou a homilia da Missa da Noite de Natal, na Basílica de São Pedro, a 24 de dezembro de 2026. O Papa disse que Deus respondeu “à busca de alegria, luz, liberdade, paz e vida” fazendo-se homem e companheiro de caminho, e que “o caminho da vida está na caridade, na humildade, no dom”.",
      "Na homilia, Leão XIV convidou ainda a imitar os pastores: deixar que o Sinal purifique olhos e coração, e servir Cristo “especialmente onde esta humanidade é ferida e humilhada”.",
      "A frase chegou num Natal concreto: Rússia e Ucrânia cumpriram a primeira de três tréguas de 48 horas — Natal, Ano Novo e Natal ortodoxo — acordadas com mediação dos Estados Unidos. A pausa do Natal começou na noite de 23 para 24 de dezembro e foi até ao fim do dia 25. Antes dela, ataques russos tinham matado pelo menos 15 pessoas e ferido mais de 60, com Kiev e Zaporíjia entre os alvos.",
      "Na véspera das festas, o Papa telefonou a Zelensky: segundo o Vaticano, reafirmou a solidariedade com o povo ucraniano e “a urgência de favorecer o diálogo para uma paz justa e duradoura”, com a esperança de que a trégua abra caminho para um cessar-fogo definitivo. Os dois falaram também da troca de prisioneiros.",
      "No dia 25 de dezembro de 2026, às 6h de Brasília, o Papa presidiu à Missa do Dia; às 8h, proferiu a mensagem de Natal com a bênção Urbi et Orbi. Reza hoje pela Ucrânia, pela Rússia e por todas as terras onde o Natal se celebra debaixo de guerra.",
    ],
    aprofundamentoEs: [
      "Así terminó León XIV la homilía de la Misa de la Noche de Navidad, en la Basílica de San Pedro, el 24 de diciembre de 2026. El Papa dijo que Dios respondió «a la búsqueda de alegría, luz, libertad, paz y vida» haciéndose hombre y compañero de camino, y que «el camino de la vida está en la caridad, en la humildad, en el don».",
      "En la homilía, León XIV invitó además a imitar a los pastores: dejar que el Signo purifique ojos y corazón, y servir a Cristo «especialmente donde esta humanidad es herida y humillada».",
      "La frase llegó en una Navidad concreta: Rusia y Ucrania cumplieron la primera de tres treguas de 48 horas —Navidad, Año Nuevo y Navidad ortodoxa— acordadas con mediación de Estados Unidos. La pausa de Navidad comenzó en la noche del 23 al 24 de diciembre y duró hasta el final del día 25. Antes de ella, ataques rusos habían matado al menos a 15 personas y herido a más de 60, con Kiev y Zaporiyia entre los objetivos.",
      "En la víspera de las fiestas, el Papa telefoneó a Zelenski: según el Vaticano, reafirmó la solidaridad con el pueblo ucraniano y «la urgencia de favorecer el diálogo para una paz justa y duradera», con la esperanza de que la tregua abra camino a un alto el fuego definitivo. Ambos hablaron también del intercambio de prisioneros.",
      "El 25 de diciembre de 2026, a las 6 h de Brasilia, el Papa presidió la Misa del Día; a las 8 h, pronunció el mensaje de Navidad con la bendición Urbi et Orbi. Reza hoy por Ucrania, por Rusia y por todas las tierras donde la Navidad se celebra bajo la guerra.",
    ],
    fontes: "Homilia da Missa da Noite (vatican.va, 24/12/2026); Sala de Imprensa da Santa Sé, celebrações do Tempo do Natal 2026–2027; imprensa internacional sobre a trégua de Natal. Foto: Leão XIV no Natal de 2025 (Vatican Media).",
    fontesEs: "Homilía de la Misa de la Noche (vatican.va, 24/12/2026); Oficina de Prensa de la Santa Sede, celebraciones del Tiempo de Navidad 2026–2027; prensa internacional sobre la tregua de Navidad. Foto: León XIV en la Navidad de 2025 (Vatican Media).",
  ),
  PublicacaoInstagram(
    id: "2026-12-25-combate-espiritual",
    data: "2026-12-25",
    titulo: "Combate espiritual: “A luz brilha nas trevas”",
    tituloEs: "Combate espiritual: «La luz brilla en las tinieblas»",
    secao: "Combate espiritual",
    secaoEs: "Combate espiritual",
    tags: ["Combate espiritual", "Natal", "Luz"],
    clara: false,
    cards: [
      "assets/conteudo/2026-12-25-combate-espiritual/01.webp",
      "assets/conteudo/2026-12-25-combate-espiritual/02.webp",
      "assets/conteudo/2026-12-25-combate-espiritual/03.webp",
      "assets/conteudo/2026-12-25-combate-espiritual/04.webp",
      "assets/conteudo/2026-12-25-combate-espiritual/05.webp",
      "assets/conteudo/2026-12-25-combate-espiritual/06.webp",
    ],
    legenda: "“A luz brilha nas trevas, e as trevas não a venceram.” (Jo 1,5)\n\nSexta-feira lembra a Paixão — e hoje é Natal. Não há contradição: o Menino da manjedoura nasceu para enfrentar as trevas, não para enfeitar dezembro.\n\nTrês trevas que o Natal vem vencer: o pecado escondido, que pede confissão e não maquiagem; o medo e a tristeza, aos quais o Menino na palha responde que Deus veio morar na nossa pobreza; e a guerra e o ódio, entre países e dentro de casa, que começam a cair quando alguém perdoa primeiro.\n\nAntes da ceia, três perguntas: onde fechei a porta a Cristo neste ano, como a hospedaria de Belém? Quem preciso de perdoar, ou a quem pedir perdão, antes de me sentar à mesa? Que luz concreta posso acender hoje?\n\nAs armas são simples: confissão, Eucaristia, caridade escondida e oração da noite diante do presépio. Feliz Natal — com a luz acesa. Qual é a treva que vais entregar ao Menino hoje? Conta nos comentários.\n\n#CombateEspiritual #Natal #ExameDeConsciência #VidaDeOração #Confissão #IgrejaCatólica #Dabar",
    legendaEs: "«La luz brilla en las tinieblas, y las tinieblas no la vencieron» (Jn 1,5).\n\nEl viernes recuerda la Pasión, y hoy es Navidad. No hay contradicción: el Niño del pesebre nació para enfrentar las tinieblas, no para adornar diciembre.\n\nTres tinieblas que la Navidad viene a vencer: el pecado escondido, que pide confesión y no maquillaje; el miedo y la tristeza, a los que el Niño en la paja responde que Dios vino a habitar nuestra pobreza; y la guerra y el odio, entre países y dentro de casa, que empiezan a caer cuando alguien perdona primero.\n\nAntes de la cena, tres preguntas: ¿dónde cerré la puerta a Cristo este año, como la posada de Belén? ¿A quién necesito perdonar, o a quién necesito pedir perdón, antes de sentarme a la mesa? ¿Qué luz concreta puedo encender hoy?\n\nLas armas son sencillas: confesión, Eucaristía, caridad escondida y oración de la noche ante el pesebre. Feliz Navidad, con la luz encendida. ¿Cuál es la tiniebla que vas a entregar al Niño hoy? Cuéntanos en los comentarios.\n\n#CombateEspiritual #Natal #ExameDeConsciência #VidaDeOração #Confissão #IgrejaCatólica #Dabar",
    linkInstagram: "https://www.instagram.com/p/DhXoRKlG1ES/",
    citacao: "A luz brilha nas trevas, e as trevas não a venceram.",
    citacaoEs:
        "La luz brilla en las tinieblas, y las tinieblas no la vencieron.",
    referencia: "João 1,5",
    referenciaEs: "Juan 1,5",
    aprofundamento: [
      "Sexta-feira lembra a Paixão — e o dia 25 de dezembro de 2026, uma sexta-feira, foi Natal. Não há contradição: o Menino da manjedoura nasceu para enfrentar as trevas, não para enfeitar dezembro.",
      "O Evangelho do Natal diz tudo numa frase: a luz brilha nas trevas, e as trevas não a venceram. Mas repara: a luz brilha nas trevas, não longe delas. O combate espiritual não é fugir do mundo; é deixar Cristo aceso dentro dele — e dentro de ti.",
      "Três trevas que o Natal vem vencer: o pecado escondido, aquilo que ninguém vê, mas que apaga a luz por dentro — o Natal pede confissão, não maquiagem; o medo e a tristeza, a sensação de que Deus se esqueceu de ti, à qual o Menino na palha responde que Deus veio morar na nossa pobreza; e a guerra e o ódio, entre países e dentro de casa, que começam a cair quando alguém perdoa primeiro.",
      "Antes da ceia, três perguntas para examinar a consciência, sem pressa: onde é que eu fechei a porta a Cristo neste ano, como a hospedaria de Belém, que não tinha lugar para ele? Quem é que eu preciso de perdoar, ou a quem preciso de pedir perdão, antes de me sentar à mesa de Natal? Que luz concreta posso acender hoje: uma visita, uma esmola escondida, uma reconciliação, uma oração por quem sofre? O exame de consciência é a faxina da gruta antes de o Menino entrar.",
      "As armas são simples: confissão, que deixa a luz entrar onde a treva se escondeu; Eucaristia, porque o Verbo que se fez carne continua a dar-se como alimento e quem comunga não luta sozinho; caridade escondida — visitar, dar, perdoar sem plateia, como Santa Anastácia socorria os cristãos presos sem ser vista; e oração da noite, um Pai Nosso diante do presépio, com nomes concretos de quem precisa de paz.",
      "Menino Jesus, acende a tua luz em mim. Que as trevas do pecado, do medo e do ódio não vençam na minha casa. Dá-me a coragem dos pastores, que se levantaram de noite e foram até Belém.",
    ],
    aprofundamentoEs: [
      "El viernes recuerda la Pasión, y el 25 de diciembre de 2026, un viernes, fue Navidad. No hay contradicción: el Niño del pesebre nació para enfrentar las tinieblas, no para adornar diciembre.",
      "El Evangelio de la Navidad lo dice todo en una frase: la luz brilla en las tinieblas, y las tinieblas no la vencieron. Pero fíjate: la luz brilla en las tinieblas, no lejos de ellas. El combate espiritual no es huir del mundo; es dejar a Cristo encendido dentro de él, y dentro de ti.",
      "Tres tinieblas que la Navidad viene a vencer: el pecado escondido, eso que nadie ve pero apaga la luz por dentro —la Navidad pide confesión, no maquillaje—; el miedo y la tristeza, la sensación de que Dios se olvidó de ti, a la que el Niño en la paja responde que Dios vino a habitar nuestra pobreza; y la guerra y el odio, entre países y dentro de casa, que empiezan a caer cuando alguien perdona primero.",
      "Antes de la cena, tres preguntas para examinar la conciencia, sin prisa: ¿dónde cerré la puerta a Cristo este año, como la posada de Belén, que no tenía lugar para él? ¿A quién necesito perdonar, o a quién necesito pedir perdón, antes de sentarme a la mesa de Navidad? ¿Qué luz concreta puedo encender hoy: una visita, una limosna escondida, una reconciliación, una oración por quien sufre? El examen de conciencia es la limpieza de la gruta antes de que entre el Niño.",
      "Las armas son sencillas: la confesión, que deja entrar la luz donde la tiniebla se escondió; la Eucaristía, porque el Verbo que se hizo carne sigue dándose como alimento y quien comulga no lucha solo; la caridad escondida —visitar, dar, perdonar sin público, como Santa Anastasia socorría a los cristianos presos sin ser vista—; y la oración de la noche, un Padrenuestro ante el pesebre, con nombres concretos de quienes necesitan paz.",
      "Niño Jesús, enciende tu luz en mí. Que las tinieblas del pecado, del miedo y del odio no venzan en mi casa. Dame la valentía de los pastores, que se levantaron de noche y fueron hasta Belén.",
    ],
    fontes: "João 1,5; Liturgia do Natal do Senhor, 25/12/2026.",
    fontesEs: "Juan 1,5; Liturgia de la Navidad del Señor, 25/12/2026.",
  ),
  PublicacaoInstagram(
    id: "2026-12-25-santa-anastacia",
    data: "2026-12-25",
    titulo: "Santa Anastácia de Sírmio, a mártir do dia de Natal",
    tituloEs: "Santa Anastasia de Sirmio, la mártir del día de Navidad",
    secao: "Santo do dia",
    secaoEs: "Santo del día",
    tags: ["Santo do dia", "Santa Anastácia", "Mártir", "Natal"],
    clara: true,
    cards: [
      "assets/conteudo/2026-12-25-santa-anastacia/01.webp",
      "assets/conteudo/2026-12-25-santa-anastacia/02.webp",
      "assets/conteudo/2026-12-25-santa-anastacia/03.webp",
      "assets/conteudo/2026-12-25-santa-anastacia/04.webp",
      "assets/conteudo/2026-12-25-santa-anastacia/05.webp",
    ],
    legenda: "Santa Anastácia de Sírmio, a mártir do dia de Natal.\n\nHoje, 25 de dezembro, a solenidade é toda do Menino que nasce. Mas a Igreja guarda também, neste dia, o nome de Santa Anastácia, mártir em Sírmio — hoje Sremska Mitrovica, na Sérvia — durante a perseguição de Diocleciano, no início do século IV, por volta do ano 304.\n\nSegundo a tradição posterior, era uma nobre romana que, disfarçada de pobre, visitava e socorria os cristãos presos. Por isso é representada com a cruz do martírio e o vaso de remédios, e no Oriente é chamada Pharmakolytria, “a que liberta dos venenos”.\n\nO nome Anastácia vem do grego anástasis: ressurreição. Uma mulher chamada Ressurreição morreu, segundo os martirológios antigos, num 25 de dezembro. A memória dela era tão forte em Roma que a Missa da Aurora do Natal era celebrada na basílica dela no Palatino, e o seu nome entrou no Cânon Romano, a Oração Eucarística I, onde é pronunciado até hoje.\n\nSanta Anastácia de Sírmio, rogai por nós: que o Natal que celebramos se torne, em nós, vida nova.\n\n#SantoDoDia #SantaAnastácia #Mártir #Natal #HistóriaDaIgreja #IgrejaCatólica #Dabar",
    legendaEs: "Santa Anastasia de Sirmio, la mártir del día de Navidad.\n\nHoy, 25 de diciembre, la solemnidad es toda del Niño que nace. Pero la Iglesia guarda también, en este día, el nombre de Santa Anastasia, mártir en Sirmio —hoy Sremska Mitrovica, en Serbia— durante la persecución de Diocleciano, a comienzos del siglo IV, hacia el año 304.\n\nSegún la tradición posterior, era una noble romana que, disfrazada de pobre, visitaba y socorría a los cristianos presos. Por eso se la representa con la cruz del martirio y el vaso de remedios, y en Oriente se la llama Pharmakolytria, «la que libera de los venenos».\n\nEl nombre Anastasia viene del griego anástasis: resurrección. Una mujer llamada Resurrección murió, según los martirologios antiguos, un 25 de diciembre. Su memoria era tan fuerte en Roma que la Misa de la Aurora de Navidad se celebraba en su basílica del Palatino, y su nombre entró en el Canon Romano, la Plegaria Eucarística I, donde se pronuncia hasta hoy.\n\nSanta Anastasia de Sirmio, ruega por nosotros: que la Navidad que celebramos se convierta, en nosotros, en vida nueva.\n\n#SantoDoDia #SantaAnastácia #Mártir #Natal #HistóriaDaIgreja #IgrejaCatólica #Dabar",
    linkInstagram: "https://www.instagram.com/p/DhXoGoFm5Wa/",
    citacao: "O nome Anastácia vem do grego anástasis: ressurreição.",
    citacaoEs: "El nombre Anastasia viene del griego anástasis: resurrección.",
    referencia: "@dabar.catolico, Santo do dia, 25/12/2026",
    referenciaEs: "@dabar.catolico, Santo del día, 25/12/2026",
    aprofundamento: [
      "Hoje, 25 de dezembro, a solenidade é toda do Menino que nasce. Mas a Igreja guarda também, neste dia, o nome de Santa Anastácia, mártir em Sírmio — hoje Sremska Mitrovica, na Sérvia — durante a perseguição de Diocleciano, no início do século IV, por volta do ano 304.",
      "Segundo a tradição posterior, era uma nobre romana que, disfarçada de pobre, visitava e socorria os cristãos presos. Por isso é representada com a cruz do martírio e o vaso de remédios, e no Oriente é chamada Pharmakolytria, “a que liberta dos venenos”. A caridade escondida dela é uma das “armas simples” do combate espiritual deste Natal.",
      "O nome Anastácia vem do grego anástasis: ressurreição. Uma mulher chamada Ressurreição morreu, segundo os martirológios antigos, num 25 de dezembro. A memória dela era tão forte em Roma que a Missa da Aurora do Natal era celebrada na basílica dela no Palatino, e o seu nome entrou no Cânon Romano, a Oração Eucarística I, onde é pronunciado até hoje.",
      "Santa Anastácia de Sírmio, rogai por nós: que o Natal que celebramos se torne, em nós, vida nova — e que aprendamos a socorrer quem sofre sem precisar de plateia.",
    ],
    aprofundamentoEs: [
      "Hoy, 25 de diciembre, la solemnidad es toda del Niño que nace. Pero la Iglesia guarda también, en este día, el nombre de Santa Anastasia, mártir en Sirmio —hoy Sremska Mitrovica, en Serbia— durante la persecución de Diocleciano, a comienzos del siglo IV, hacia el año 304.",
      "Según la tradición posterior, era una noble romana que, disfrazada de pobre, visitaba y socorría a los cristianos presos. Por eso se la representa con la cruz del martirio y el vaso de remedios, y en Oriente se la llama Pharmakolytria, «la que libera de los venenos». Su caridad escondida es una de las «armas sencillas» del combate espiritual de esta Navidad.",
      "El nombre Anastasia viene del griego anástasis: resurrección. Una mujer llamada Resurrección murió, según los martirologios antiguos, un 25 de diciembre. Su memoria era tan fuerte en Roma que la Misa de la Aurora de Navidad se celebraba en su basílica del Palatino, y su nombre entró en el Canon Romano, la Plegaria Eucarística I, donde se pronuncia hasta hoy.",
      "Santa Anastasia de Sirmio, ruega por nosotros: que la Navidad que celebramos se convierta, en nosotros, en vida nueva, y que aprendamos a socorrer a quien sufre sin necesitar público.",
    ],
    fontes: "Martirológio Romano, 25 de dezembro; Cânon Romano (Oração Eucarística I).",
    fontesEs: "Martirologio Romano, 25 de diciembre; Canon Romano (Plegaria Eucarística I).",
  ),
  PublicacaoInstagram(
    id: "2026-12-25-liturgia",
    data: "2026-12-25",
    titulo: "Liturgia diária: “O Verbo se fez carne”",
    tituloEs: "Liturgia diaria: «El Verbo se hizo carne»",
    secao: "Liturgia diária",
    secaoEs: "Liturgia diaria",
    tags: ["Liturgia diária", "Natal", "Verbo"],
    clara: false,
    cards: [
      "assets/conteudo/2026-12-25-liturgia/01.webp",
      "assets/conteudo/2026-12-25-liturgia/02.webp",
      "assets/conteudo/2026-12-25-liturgia/03.webp",
      "assets/conteudo/2026-12-25-liturgia/04.webp",
      "assets/conteudo/2026-12-25-liturgia/05.webp",
      "assets/conteudo/2026-12-25-liturgia/06.webp",
    ],
    legenda: "“O Verbo se fez carne e habitou entre nós.” (Jo 1,14)\n\nFeliz Natal! Hoje, sexta-feira, 25 de dezembro, celebramos a Solenidade do Natal do Senhor. Na Missa do Dia, a Igreja lê Isaías (Is 52,7-10), o Salmo 97(98), a Carta aos Hebreus (Hb 1,1-6) e o prólogo de São João (Jo 1,1-18).\n\nIsaías anuncia o mensageiro que atravessa os montes proclamando a paz: “O teu Deus reina!” O Salmo responde: “Os confins do universo contemplaram a salvação do nosso Deus.” Hebreus diz que Deus, que falou muitas vezes pelos profetas, “nestes últimos dias falou-nos pelo Filho”, resplendor da sua glória. E João vai à raiz de tudo: “No princípio era o Verbo… Nele estava a vida, e a vida era a luz dos homens. A luz brilha nas trevas, e as trevas não a venceram.”\n\nO Natal não é só uma história bonita de uma criança numa manjedoura: é o Deus eterno que se faz carne por nós. A todos os que o receberam, ele deu o poder de se tornarem filhos de Deus (Jo 1,12).\n\nHoje não fiques só na ceia e nos presentes: vai à Missa, adora o Menino e recebe graça sobre graça. As leituras completas estão nos stories. Como vais celebrar o Natal hoje?\n\n#LiturgiaDiária #Natal #NatalDoSenhor #VerboSeFezCarne #EvangelhoDoDia #PalavraDeDeus #IgrejaCatólica #Dabar",
    legendaEs: "«El Verbo se hizo carne y habitó entre nosotros» (Jn 1,14).\n\n¡Feliz Navidad! Hoy, viernes 25 de diciembre, celebramos la Solemnidad de la Navidad del Señor. En la Misa del Día, la Iglesia lee a Isaías (Is 52,7-10), el Salmo 97(98), la Carta a los Hebreos (Heb 1,1-6) y el prólogo de San Juan (Jn 1,1-18).\n\nIsaías anuncia al mensajero que atraviesa los montes proclamando la paz: «¡Tu Dios reina!». El Salmo responde: «Los confines del universo contemplaron la salvación de nuestro Dios». Hebreos dice que Dios, que habló muchas veces por los profetas, «en estos últimos días nos ha hablado por el Hijo», resplandor de su gloria. Y Juan va a la raíz de todo: «En el principio era el Verbo… En él estaba la vida, y la vida era la luz de los hombres. La luz brilla en las tinieblas, y las tinieblas no la vencieron».\n\nLa Navidad no es solo una historia bonita de un niño en un pesebre: es el Dios eterno que se hace carne por nosotros. A todos los que lo recibieron, les dio poder de llegar a ser hijos de Dios (Jn 1,12).\n\nHoy no te quedes solo en la cena y los regalos: ve a Misa, adora al Niño y recibe gracia sobre gracia. Las lecturas completas están en las historias. ¿Cómo vas a celebrar la Navidad hoy?\n\n#LiturgiaDiária #Natal #NatalDoSenhor #VerboSeFezCarne #EvangelhoDoDia #PalavraDeDeus #IgrejaCatólica #Dabar",
    linkInstagram: "https://www.instagram.com/p/DhXn2ZdG_19/",
    citacao: "O Verbo se fez carne e habitou entre nós.",
    citacaoEs: "El Verbo se hizo carne y habitó entre nosotros.",
    referencia: "João 1,14",
    referenciaEs: "Juan 1,14",
    aprofundamento: [
      "Feliz Natal! Sexta-feira, 25 de dezembro de 2026, Solenidade do Natal do Senhor. Na Missa do Dia, a Igreja lê Isaías (Is 52,7-10), o Salmo 97(98), a Carta aos Hebreus (Hb 1,1-6) e o prólogo de São João (Jo 1,1-18) — o Evangelho que não conta a manjedoura, mas vai à raiz de tudo.",
      "Isaías anuncia o mensageiro que atravessa os montes proclamando a paz: “O teu Deus reina!” O Salmo responde: “Os confins do universo contemplaram a salvação do nosso Deus.” Hebreus diz que Deus, que falou muitas vezes pelos profetas, “nestes últimos dias falou-nos pelo Filho”, resplendor da sua glória.",
      "E João abre o mistério: “No princípio era o Verbo… Nele estava a vida, e a vida era a luz dos homens. A luz brilha nas trevas, e as trevas não a venceram.” O Dabar — a Palavra que cria e cumpre — fez-se carne: Deus não mandou um recado; veio ele mesmo, criança, pobre, para morar entre nós.",
      "O Natal não é só uma história bonita de uma criança numa manjedoura: é o Deus eterno que se faz carne por nós. “A todos os que o receberam, ele deu o poder de se tornarem filhos de Deus” (Jo 1,12). Hoje não fiques só na ceia e nos presentes: vai à Missa, adora o Menino e recebe graça sobre graça.",
    ],
    aprofundamentoEs: [
      "¡Feliz Navidad! Viernes, 25 de diciembre de 2026, Solemnidad de la Navidad del Señor. En la Misa del Día, la Iglesia lee a Isaías (Is 52,7-10), el Salmo 97(98), la Carta a los Hebreos (Heb 1,1-6) y el prólogo de San Juan (Jn 1,1-18), el Evangelio que no cuenta el pesebre, sino que va a la raíz de todo.",
      "Isaías anuncia al mensajero que atraviesa los montes proclamando la paz: «¡Tu Dios reina!». El Salmo responde: «Los confines del universo contemplaron la salvación de nuestro Dios». Hebreos dice que Dios, que habló muchas veces por los profetas, «en estos últimos días nos ha hablado por el Hijo», resplandor de su gloria.",
      "Y Juan abre el misterio: «En el principio era el Verbo… En él estaba la vida, y la vida era la luz de los hombres. La luz brilla en las tinieblas, y las tinieblas no la vencieron». El Dabar —la Palabra que crea y cumple— se hizo carne: Dios no envió un recado; vino él mismo, niño, pobre, a habitar entre nosotros.",
      "La Navidad no es solo una historia bonita de un niño en un pesebre: es el Dios eterno que se hace carne por nosotros. «A todos los que lo recibieron, les dio poder de llegar a ser hijos de Dios» (Jn 1,12). Hoy no te quedes solo en la cena y los regalos: ve a Misa, adora al Niño y recibe gracia sobre gracia.",
    ],
    fontes: "Liturgia do Natal do Senhor, Missa do Dia, 25/12/2026: Is 52,7-10; Sl 97(98); Hb 1,1-6; Jo 1,1-18.",
    fontesEs: "Liturgia de la Navidad del Señor, Misa del Día, 25/12/2026: Is 52,7-10; Sal 97(98); Heb 1,1-6; Jn 1,1-18.",
  ),
  PublicacaoInstagram(
    id: "2026-12-24-noticia-missa-natal",
    data: "2026-12-24",
    titulo: "Hoje, às 18h, a Missa do Natal com o Papa Leão XIV",
    tituloEs: "Hoy, a las 18 h, la Misa de Navidad con el Papa León XIV",
    secao: "Notícias",
    secaoEs: "Noticias",
    tags: ["Notícias", "Papa", "Natal", "Liturgia"],
    clara: true,
    cards: [
      "assets/conteudo/2026-12-24-noticia-missa-natal/01.webp",
      "assets/conteudo/2026-12-24-noticia-missa-natal/02.webp",
      "assets/conteudo/2026-12-24-noticia-missa-natal/03.webp",
      "assets/conteudo/2026-12-24-noticia-missa-natal/04.webp",
    ],
    legenda: "Hoje, às 18h, a Missa do Natal com o Papa Leão XIV.\n\nNesta quinta-feira, 24 de dezembro, o Papa Leão XIV preside à Missa da Noite de Natal na Basílica de São Pedro, às 22h de Roma — 18h no horário de Brasília. A celebração é precedida, às 17h40 de Brasília, pelo canto da Kalenda, o anúncio solene que percorre a história inteira, da criação do mundo até Belém.\n\nAmanhã, 25 de dezembro, o Papa preside à Missa do Dia às 6h (Brasília) e, às 8h, profere a mensagem de Natal com a bênção Urbi et Orbi — “à cidade e ao mundo” — da sacada central da Basílica de São Pedro.\n\nVais acompanhar a Missa do Natal com o Papa ou vais à Missa na tua paróquia? Conta nos comentários.\n\nFonte: Sala de Imprensa da Santa Sé, celebrações litúrgicas do Tempo do Natal 2026–2027 presididas pelo Papa Leão XIV. Foto: Missa do Natal de 2025, Basílica de São Pedro (via National Catholic Reporter).\n\n#IgrejaCatólica #PapaLeãoXIV #Natal #MissaDoGalo #UrbiEtOrbi #Vaticano #Dabar",
    legendaEs: "Hoy, a las 18 h, la Misa de Navidad con el Papa León XIV.\n\nEste jueves, 24 de diciembre, el Papa León XIV preside la Misa de la Noche de Navidad en la Basílica de San Pedro, a las 22 h de Roma, las 18 h en horario de Brasilia. La celebración va precedida, a las 17.40 h de Brasilia, por el canto de la Kalenda, el anuncio solemne que recorre la historia entera, desde la creación del mundo hasta Belén.\n\nMañana, 25 de diciembre, el Papa preside la Misa del Día a las 6 h (Brasilia) y, a las 8 h, pronuncia el mensaje de Navidad con la bendición Urbi et Orbi, «a la ciudad y al mundo», desde el balcón central de la Basílica de San Pedro.\n\n¿Vas a seguir la Misa de Navidad con el Papa o vas a Misa en tu parroquia? Cuéntanos en los comentarios.\n\nFuente: Oficina de Prensa de la Santa Sede, celebraciones del Tiempo de Navidad 2026–2027. Foto: Misa de Navidad de 2025, Basílica de San Pedro (vía National Catholic Reporter).\n\n#IgrejaCatólica #PapaLeãoXIV #Natal #MissaDoGalo #UrbiEtOrbi #Vaticano #Dabar",
    linkInstagram: "https://www.instagram.com/dabar.catolico/p/DhVhA_HG8E9/",
    citacao: "À cidade e ao mundo.",
    citacaoEs: "A la ciudad y al mundo.",
    referencia: "Urbi et Orbi, bênção de Natal de Leão XIV, 25/12/2026",
    referenciaEs: "Urbi et Orbi, bendición de Navidad de León XIV, 25/12/2026",
    aprofundamento: [
      "No Natal de 2026, o programa das celebrações presididas pelo Papa Leão XIV foi este, em horário de Brasília: a 24 de dezembro, às 18h, a Missa da Noite de Natal na Basílica de São Pedro (22h de Roma); a 25 de dezembro, às 6h, a Missa do Dia; e, às 8h, a mensagem de Natal com a bênção Urbi et Orbi, da sacada central da basílica.",
      "Antes da Missa da Noite, às 17h40 de Brasília (21h40 de Roma), o canto da Kalenda: o anúncio solene que percorre a história inteira — da criação do mundo, passando por Abraão, Moisés e Davi — até chegar a Belém. É a Igreja a dizer, cantando: o Natal não caiu do céu por acaso; é o cumprimento de uma promessa de séculos.",
      "Urbi et Orbi quer dizer “à cidade e ao mundo”: ao meio-dia de Roma do dia 25 de dezembro, o Papa fala da sacada central de São Pedro para Roma (Urbi) e para o mundo inteiro (et Orbi), com a mensagem de Natal e a bênção solene.",
      "Vais acompanhar a Missa do Natal com o Papa ou vais à Missa na tua paróquia? O essencial é o mesmo em Roma e na tua rua: hoje nasceu para nós o Salvador.",
    ],
    aprofundamentoEs: [
      "En la Navidad de 2026, el programa de las celebraciones presididas por el Papa León XIV fue este, en horario de Brasilia: el 24 de diciembre, a las 18 h, la Misa de la Noche de Navidad en la Basílica de San Pedro (22 h de Roma); el 25 de diciembre, a las 6 h, la Misa del Día; y, a las 8 h, el mensaje de Navidad con la bendición Urbi et Orbi, desde el balcón central de la basílica.",
      "Antes de la Misa de la Noche, a las 17.40 h de Brasilia (21.40 h de Roma), el canto de la Kalenda: el anuncio solemne que recorre la historia entera —desde la creación del mundo, pasando por Abraham, Moisés y David— hasta llegar a Belén. Es la Iglesia diciendo, cantando: la Navidad no cayó del cielo por casualidad; es el cumplimiento de una promesa de siglos.",
      "Urbi et Orbi significa «a la ciudad y al mundo»: al mediodía de Roma del 25 de diciembre, el Papa habla desde el balcón central de San Pedro para Roma (Urbi) y para el mundo entero (et Orbi), con el mensaje de Navidad y la bendición solemne.",
      "¿Vas a seguir la Misa de Navidad con el Papa o vas a Misa en tu parroquia? Lo esencial es lo mismo en Roma y en tu calle: hoy nos ha nacido el Salvador.",
    ],
    fontes: "Sala de Imprensa da Santa Sé, celebrações litúrgicas do Tempo do Natal 2026–2027 presididas pelo Papa Leão XIV. Foto da publicação: Missa do Natal de 2025, Basílica de São Pedro (via National Catholic Reporter).",
    fontesEs: "Oficina de Prensa de la Santa Sede, celebraciones litúrgicas del Tiempo de Navidad 2026–2027 presididas por el Papa León XIV. Foto de la publicación: Misa de Navidad de 2025, Basílica de San Pedro (vía National Catholic Reporter).",
  ),
  PublicacaoInstagram(
    id: "2026-12-24-historia-presepio",
    data: "2026-12-24",
    titulo: "O presépio nasceu numa gruta",
    tituloEs: "El pesebre nació en una gruta",
    secao: "História da Igreja",
    secaoEs: "Historia de la Iglesia",
    tags: ["História da Igreja", "Presépio", "Natal", "São Francisco"],
    clara: true,
    cards: [
      "assets/conteudo/2026-12-24-historia-presepio/01.webp",
      "assets/conteudo/2026-12-24-historia-presepio/02.webp",
      "assets/conteudo/2026-12-24-historia-presepio/03.webp",
      "assets/conteudo/2026-12-24-historia-presepio/04.webp",
      "assets/conteudo/2026-12-24-historia-presepio/05.webp",
      "assets/conteudo/2026-12-24-historia-presepio/06.webp",
    ],
    legenda: "O presépio nasceu numa gruta.\n\nGreccio, Itália, Natal de 1223. São Francisco de Assis chamou João, um homem daquela terra, e pediu-lhe que preparasse uma manjedoura com palha, um boi e um burro: “Quero representar o Menino nascido em Belém, para de algum modo ver com os olhos do corpo os incômodos que ele padeceu.”\n\nNa noite de Natal chegaram frades de vários lugares e o povo da região, com flores e tochas. Não havia estátuas: o sacerdote celebrou a Eucaristia sobre a manjedoura, e o presépio foi formado e vivido por quem estava presente. Como escreveu o Papa Francisco na carta Admirabile signum (2019): “todos à volta da gruta e repletos de alegria, sem qualquer distância entre o acontecimento que se realiza e as pessoas que participam no mistério”.\n\nO presépio não é enfeite de dezembro: é catequese. O Filho de Deus podia ter nascido num palácio; nasceu numa manjedoura, entre animais, filho de gente pobre. Deus não teve medo da nossa pobreza.\n\nHoje à noite, antes da ceia, para diante do presépio da tua casa. Olha o Menino na palha, como Francisco quis olhar, e reza um Pai Nosso em família. Já montaste o presépio aí? Mostra nos comentários.\n\nFonte: Papa Francisco, Admirabile signum (2019); Tomás de Celano, Vida Primeira de São Francisco. Afresco do presépio de Greccio, Basílica Superior de Assis, atribuído a Giotto.\n\n#HistóriaDaIgreja #Presépio #SãoFranciscoDeAssis #Natal #Greccio #IgrejaCatólica #Dabar",
    legendaEs: "El pesebre nació en una gruta.\n\nGreccio, Italia, Navidad de 1223. San Francisco de Asís llamó a Juan, un hombre de aquella tierra, y le pidió que preparara un pesebre con paja, un buey y un burro: «Quiero representar al Niño nacido en Belén, para ver de algún modo con los ojos del cuerpo las incomodidades que padeció».\n\nEn la noche de Navidad llegaron frailes de varios lugares y la gente de la región, con flores y antorchas. No había estatuas: el sacerdote celebró la Eucaristía sobre el pesebre, y el belén fue formado y vivido por quienes estaban presentes. Como escribió el Papa Francisco en la carta Admirabile signum (2019): «todos alrededor de la gruta y llenos de alegría, sin distancia alguna entre el acontecimiento que se realiza y las personas que participan en el misterio».\n\nEl pesebre no es un adorno de diciembre: es catequesis. El Hijo de Dios podía haber nacido en un palacio; nació en un pesebre, entre animales, hijo de gente pobre. Dios no tuvo miedo de nuestra pobreza.\n\nEsta noche, antes de la cena, detente ante el pesebre de tu casa. Mira al Niño en la paja, como Francisco quiso mirar, y reza un Padrenuestro en familia. ¿Ya montaste el pesebre en tu casa? Muéstralo en los comentarios.\n\nFuente: Papa Francisco, Admirabile signum (2019); Tomás de Celano, Vida Primera de San Francisco. Fresco del pesebre de Greccio, Basílica Superior de Asís, atribuido a Giotto.\n\n#HistóriaDaIgreja #Presépio #SãoFranciscoDeAssis #Natal #Greccio #IgrejaCatólica #Dabar",
    linkInstagram: "https://www.instagram.com/dabar.catolico/p/DhVg7naGziA/",
    citacao: "Quero representar o Menino nascido em Belém, para de algum modo ver com os olhos do corpo os incômodos que ele padeceu.",
    citacaoEs: "Quiero representar al Niño nacido en Belén, para ver de algún modo con los ojos del cuerpo las incomodidades que padeció.",
    referencia: "São Francisco de Assis, sobre o presépio de Greccio (1223)",
    referenciaEs: "San Francisco de Asís, sobre el pesebre de Greccio (1223)",
    aprofundamento: [
      "Greccio, Itália, Natal de 1223. São Francisco de Assis chamou João, um homem daquela terra, e pediu-lhe que preparasse uma manjedoura com palha, um boi e um burro: “Quero representar o Menino nascido em Belém, para de algum modo ver com os olhos do corpo os incômodos que ele padeceu.”",
      "Na noite de Natal chegaram frades de vários lugares e o povo da região, com flores e tochas para iluminar a gruta. Francisco encontrou a manjedoura com palha, o boi e o burro — e mais nada. Não havia estátuas: o sacerdote celebrou a Eucaristia sobre a manjedoura, e o presépio foi formado e vivido por quem estava presente.",
      "Como escreveu o Papa Francisco na carta Admirabile signum (2019): “todos à volta da gruta e repletos de alegria, sem qualquer distância entre o acontecimento que se realiza e as pessoas que participam no mistério”.",
      "De Greccio para o mundo: em 1291, Nicolau IV encomenda o presépio de mármore de Santa Maria Maior, em Roma; no século XVI, o presépio entra nas casas e igrejas de toda a Europa — e chega ao Brasil com os jesuítas; em 2019, o Papa Francisco assina Admirabile signum, a carta sobre o significado do presépio.",
      "O presépio não é enfeite de dezembro: é catequese. O Filho de Deus podia ter nascido num palácio; nasceu numa manjedoura, entre animais, filho de gente pobre. Deus não teve medo da nossa pobreza. Quem monta o presépio em casa aprende, sem palavras, que Deus se faz pequeno para caber na nossa vida.",
    ],
    aprofundamentoEs: [
      "Greccio, Italia, Navidad de 1223. San Francisco de Asís llamó a Juan, un hombre de aquella tierra, y le pidió que preparara un pesebre con paja, un buey y un burro: «Quiero representar al Niño nacido en Belén, para ver de algún modo con los ojos del cuerpo las incomodidades que padeció».",
      "En la noche de Navidad llegaron frailes de varios lugares y la gente de la región, con flores y antorchas para iluminar la gruta. Francisco encontró el pesebre con paja, el buey y el burro, y nada más. No había estatuas: el sacerdote celebró la Eucaristía sobre el pesebre, y el belén fue formado y vivido por quienes estaban presentes.",
      "Como escribió el Papa Francisco en la carta Admirabile signum (2019): «todos alrededor de la gruta y llenos de alegría, sin distancia alguna entre el acontecimiento que se realiza y las personas que participan en el misterio».",
      "De Greccio al mundo: en 1291, Nicolás IV encarga el pesebre de mármol de Santa María la Mayor, en Roma; en el siglo XVI, el pesebre entra en las casas e iglesias de toda Europa, y llega a Brasil con los jesuitas; en 2019, el Papa Francisco firma Admirabile signum, la carta sobre el significado del pesebre.",
      "El pesebre no es un adorno de diciembre: es catequesis. El Hijo de Dios podía haber nacido en un palacio; nació en un pesebre, entre animales, hijo de gente pobre. Dios no tuvo miedo de nuestra pobreza. Quien monta el pesebre en casa aprende, sin palabras, que Dios se hace pequeño para caber en nuestra vida.",
    ],
    fontes: "Papa Francisco, Admirabile signum (2019); Tomás de Celano, Vida Primeira de São Francisco. Afresco do presépio de Greccio, Basílica Superior de Assis, atribuído a Giotto.",
    fontesEs: "Papa Francisco, Admirabile signum (2019); Tomás de Celano, Vida Primera de San Francisco. Fresco del pesebre de Greccio, Basílica Superior de Asís, atribuido a Giotto.",
  ),
  PublicacaoInstagram(
    id: "2026-12-24-santa-paula-cerioli",
    santoId: "Santa Paula Isabel Cerioli",
    data: "2026-12-24",
    titulo: "Santa Paula Isabel Cerioli, a mãe dos órfãos",
    tituloEs: "Santa Paula Isabel Cerioli, la madre de los huérfanos",
    secao: "Santo do dia",
    secaoEs: "Santo del día",
    tags: ["Santo do dia", "Santa Paula Isabel Cerioli", "Sagrada Família"],
    clara: false,
    cards: [
      "assets/conteudo/2026-12-24-santa-paula-cerioli/01.webp",
      "assets/conteudo/2026-12-24-santa-paula-cerioli/02.webp",
      "assets/conteudo/2026-12-24-santa-paula-cerioli/03.webp",
      "assets/conteudo/2026-12-24-santa-paula-cerioli/04.webp",
      "assets/conteudo/2026-12-24-santa-paula-cerioli/05.webp",
    ],
    legenda: "Santa Paula Isabel Cerioli, a mãe dos órfãos.\n\nHoje, 24 de dezembro, a Igreja recorda Santa Paula Isabel Cerioli (1816–1865). Nascida Costanza Cerioli em Soncino, na Itália, casou-se aos 19 anos e teve quatro filhos. Três morreram ainda pequenos; o último, Carlos, morreu em 1854 — e, segundo a biografia do Vaticano, disse-lhe: “Mãe, não chores: Deus te dará outros filhos.” No dia de Natal do mesmo ano morreu também o marido.\n\nViúva, sem filhos e herdeira de uma grande fortuna, Paula abriu o seu palácio às meninas abandonadas do campo. Em 1857 fundou o Instituto das Irmãs da Sagrada Família e, em 1863, o dos Irmãos da Sagrada Família, para os meninos pobres — tendo como referência a Sagrada Família de Jesus, Maria e José.\n\nMorreu em 24 de dezembro de 1865, véspera do Natal, deixando as suas obras à Providência. Foi beatificada por Pio XII em 1950 e canonizada por São João Paulo II em 2004.\n\nHoje, enquanto preparamos a ceia, ela lembra-nos quem não tem mesa nem família. Santa Paula Isabel Cerioli, rogai por nós — e por todas as crianças abandonadas.\n\n#SantoDoDia #SantaPaulaIsabelCerioli #SagradaFamília #HistóriaDaIgreja #IgrejaCatólica #Dabar",
    legendaEs: "Santa Paula Isabel Cerioli, la madre de los huérfanos.\n\nHoy, 24 de diciembre, la Iglesia recuerda a Santa Paula Isabel Cerioli (1816–1865). Nacida Costanza Cerioli en Soncino, Italia, se casó a los 19 años y tuvo cuatro hijos. Tres murieron siendo pequeños; el último, Carlos, murió en 1854 y, según la biografía del Vaticano, le dijo: «Madre, no llores: Dios te dará otros hijos». El día de Navidad del mismo año murió también su marido.\n\nViuda, sin hijos y heredera de una gran fortuna, Paula abrió su palacio a las niñas abandonadas del campo. En 1857 fundó el Instituto de las Hermanas de la Sagrada Familia y, en 1863, el de los Hermanos de la Sagrada Familia, para los niños pobres, teniendo como referencia a la Sagrada Familia de Jesús, María y José.\n\nMurió el 24 de diciembre de 1865, víspera de Navidad, dejando sus obras a la Providencia. Fue beatificada por Pío XII en 1950 y canonizada por San Juan Pablo II en 2004.\n\nHoy, mientras preparamos la cena, ella nos recuerda a quienes no tienen mesa ni familia. Santa Paula Isabel Cerioli, ruega por nosotros, y por todos los niños abandonados.\n\n#SantoDoDia #SantaPaulaIsabelCerioli #SagradaFamília #HistóriaDaIgreja #IgrejaCatólica #Dabar",
    linkInstagram: "https://www.instagram.com/dabar.catolico/p/DhVg0YYG2Zw/",
    citacao: "Mãe, não chores: Deus te dará outros filhos.",
    citacaoEs: "Madre, no llores: Dios te dará otros hijos.",
    referencia: "Carlos, filho de Santa Paula Isabel Cerioli, segundo a biografia do Vaticano",
    referenciaEs: "Carlos, hijo de Santa Paula Isabel Cerioli, según la biografía del Vaticano",
    aprofundamento: [
      "Hoje, 24 de dezembro, a Igreja recorda Santa Paula Isabel Cerioli (1816–1865). Nascida Costanza Cerioli em Soncino, na Itália, casou-se aos 19 anos e teve quatro filhos. Três morreram ainda pequenos; o último, Carlos, morreu em 1854 — e, segundo a biografia do Vaticano, disse-lhe: “Mãe, não chores: Deus te dará outros filhos.” No dia de Natal do mesmo ano morreu também o marido.",
      "Viúva, sem filhos e herdeira de uma grande fortuna, Paula abriu o seu palácio às meninas abandonadas do campo. Em 1857 fundou o Instituto das Irmãs da Sagrada Família e, em 1863, o dos Irmãos da Sagrada Família, para os meninos pobres — tendo como referência a Sagrada Família de Jesus, Maria e José.",
      "A profecia do filho cumpriu-se: Deus deu-lhe outros filhos — centenas de órfãos que encontraram nela uma mãe. A dor dela não virou amargura; virou casa aberta. É o Natal vivido ao contrário do egoísmo: quem perdeu tudo aprende a dar tudo.",
      "Morreu em 24 de dezembro de 1865, véspera do Natal, deixando as suas obras à Providência. Foi beatificada por Pio XII em 1950 e canonizada por São João Paulo II em 2004. Hoje, enquanto preparamos a ceia, ela lembra-nos quem não tem mesa nem família. Santa Paula Isabel Cerioli, rogai por nós — e por todas as crianças abandonadas.",
    ],
    aprofundamentoEs: [
      "Hoy, 24 de diciembre, la Iglesia recuerda a Santa Paula Isabel Cerioli (1816–1865). Nacida Costanza Cerioli en Soncino, Italia, se casó a los 19 años y tuvo cuatro hijos. Tres murieron siendo pequeños; el último, Carlos, murió en 1854 y, según la biografía del Vaticano, le dijo: «Madre, no llores: Dios te dará otros hijos». El día de Navidad del mismo año murió también su marido.",
      "Viuda, sin hijos y heredera de una gran fortuna, Paula abrió su palacio a las niñas abandonadas del campo. En 1857 fundó el Instituto de las Hermanas de la Sagrada Familia y, en 1863, el de los Hermanos de la Sagrada Familia, para los niños pobres, teniendo como referencia a la Sagrada Familia de Jesús, María y José.",
      "La profecía del hijo se cumplió: Dios le dio otros hijos, cientos de huérfanos que encontraron en ella una madre. Su dolor no se convirtió en amargura; se convirtió en casa abierta. Es la Navidad vivida al contrario del egoísmo: quien lo perdió todo aprende a darlo todo.",
      "Murió el 24 de diciembre de 1865, víspera de Navidad, dejando sus obras a la Providencia. Fue beatificada por Pío XII en 1950 y canonizada por San Juan Pablo II en 2004. Hoy, mientras preparamos la cena, ella nos recuerda a quienes no tienen mesa ni familia. Santa Paula Isabel Cerioli, ruega por nosotros, y por todos los niños abandonados.",
    ],
    fontes: "Biografia do Vaticano (vatican.va); Martirológio Romano, 24 de dezembro.",
    fontesEs: "Biografía del Vaticano (vatican.va); Martirologio Romano, 24 de diciembre.",
  ),
  PublicacaoInstagram(
    id: "2026-12-24-liturgia",
    data: "2026-12-24",
    titulo: "Liturgia diária: “O amanhecer do alto nos visitará”",
    tituloEs: "Liturgia diaria: «La aurora de lo alto nos visitará»",
    secao: "Liturgia diária",
    secaoEs: "Liturgia diaria",
    tags: ["Liturgia diária", "Advento", "Natal"],
    clara: true,
    cards: [
      "assets/conteudo/2026-12-24-liturgia/01.webp",
      "assets/conteudo/2026-12-24-liturgia/02.webp",
      "assets/conteudo/2026-12-24-liturgia/03.webp",
      "assets/conteudo/2026-12-24-liturgia/04.webp",
      "assets/conteudo/2026-12-24-liturgia/05.webp",
    ],
    legenda: "“O amanhecer do alto nos visitará.”\n\nQuinta-feira da 4ª semana do Advento, 24 de dezembro. De manhã, a última Liturgia do Advento: primeira leitura do Segundo Livro de Samuel (2Sm 7,1-5.8b-12.14a.16), Salmo 88(89) e o Evangelho do Benedictus de Zacarias (Lc 1,67-79).\n\nDavi quis construir uma casa para Deus; Deus respondeu que faria uma casa para Davi: “Eu serei seu pai, e ele será meu filho. O teu trono será estabelecido para sempre.” É esta promessa que nasce hoje à noite em Belém: Jesus, filho de Davi.\n\nNo Evangelho, Zacarias, cheio do Espírito Santo, canta o Benedictus e termina com a imagem mais bonita do Advento: o amanhecer do alto que visita quem está sentado nas trevas, para guiar os nossos pés no caminho da paz.\n\nÀ noite começa o Natal: na Vigília, Isaías e a genealogia de Mateus; na Missa da Noite, o anúncio aos pastores — “Hoje nasceu para nós o Salvador, que é Cristo o Senhor.” As leituras completas da manhã estão nos stories. Não faltes à Missa do Natal.\n\n#LiturgiaDiária #LiturgiaDeHoje #Advento #VésperaDeNatal #EvangelhoDoDia #PalavraDeDeus #IgrejaCatólica #Dabar",
    legendaEs: "«La aurora de lo alto nos visitará».\n\nJueves de la cuarta semana de Adviento, 24 de diciembre. Por la mañana, la última Liturgia del Adviento: primera lectura del Segundo Libro de Samuel (2 Sam 7,1-5.8b-12.14a.16), Salmo 88(89) y el Evangelio del Benedictus de Zacarías (Lc 1,67-79).\n\nDavid quiso construir una casa para Dios; Dios respondió que haría una casa para David: «Yo seré su padre, y él será mi hijo. Tu trono se establecerá para siempre». Es esta promesa la que nace esta noche en Belén: Jesús, hijo de David.\n\nEn el Evangelio, Zacarías, lleno del Espíritu Santo, canta el Benedictus y termina con la imagen más hermosa del Adviento: la aurora de lo alto que visita a quienes están sentados en tinieblas, para guiar nuestros pies por el camino de la paz.\n\nPor la noche comienza la Navidad: en la Vigilia, Isaías y la genealogía de Mateo; en la Misa de la Noche, el anuncio a los pastores: «Hoy nos ha nacido el Salvador, que es Cristo el Señor». Las lecturas completas de la mañana están en las historias. No faltes a la Misa de Navidad.\n\n#LiturgiaDiária #LiturgiaDeHoje #Advento #VésperaDeNatal #EvangelhoDoDia #PalavraDeDeus #IgrejaCatólica #Dabar",
    linkInstagram: "https://www.instagram.com/dabar.catolico/p/DhVggToG9M0/",
    citacao: "O amanhecer do alto nos visitará.",
    citacaoEs: "La aurora de lo alto nos visitará.",
    referencia: "Lucas 1,78",
    referenciaEs: "Lucas 1,78",
    aprofundamento: [
      "Quinta-feira da 4ª semana do Advento, 24 de dezembro de 2026. De manhã, a última Liturgia do Advento: primeira leitura do Segundo Livro de Samuel (2Sm 7,1-5.8b-12.14a.16), Salmo 88(89) e o Benedictus de Zacarias no Evangelho (Lc 1,67-79).",
      "Davi quis construir uma casa para Deus; Deus respondeu que faria uma casa para Davi: “Eu serei seu pai, e ele será meu filho. O teu trono será estabelecido para sempre.” É esta promessa que nasce hoje à noite em Belém: Jesus, filho de Davi. Deus não aceita ser hospedado por nós; é ele quem nos prepara uma casa.",
      "No Evangelho, Zacarias, cheio do Espírito Santo, canta o Benedictus e termina com a imagem mais bonita do Advento: o amanhecer do alto que visita quem está sentado nas trevas, para guiar os nossos pés no caminho da paz. Depois de nove meses de silêncio, a primeira palavra do pai de João Batista é um cântico de louvor.",
      "À noite começa o Natal: na Vigília, Isaías e a genealogia de Mateus; na Missa da Noite, o anúncio aos pastores — “Hoje nasceu para nós o Salvador, que é Cristo o Senhor.” Não faltes à Missa do Natal: o amanhecer do alto visita quem se levanta para o receber.",
    ],
    aprofundamentoEs: [
      "Jueves de la cuarta semana de Adviento, 24 de diciembre de 2026. Por la mañana, la última Liturgia del Adviento: primera lectura del Segundo Libro de Samuel (2 Sam 7,1-5.8b-12.14a.16), Salmo 88(89) y el Benedictus de Zacarías en el Evangelio (Lc 1,67-79).",
      "David quiso construir una casa para Dios; Dios respondió que haría una casa para David: «Yo seré su padre, y él será mi hijo. Tu trono se establecerá para siempre». Es esta promesa la que nace esta noche en Belén: Jesús, hijo de David. Dios no acepta ser hospedado por nosotros; es él quien nos prepara una casa.",
      "En el Evangelio, Zacarías, lleno del Espíritu Santo, canta el Benedictus y termina con la imagen más hermosa del Adviento: la aurora de lo alto que visita a quienes están sentados en tinieblas, para guiar nuestros pies por el camino de la paz. Después de nueve meses de silencio, la primera palabra del padre de Juan Bautista es un cántico de alabanza.",
      "Por la noche comienza la Navidad: en la Vigilia, Isaías y la genealogía de Mateo; en la Misa de la Noche, el anuncio a los pastores: «Hoy nos ha nacido el Salvador, que es Cristo el Señor». No faltes a la Misa de Navidad: la aurora de lo alto visita a quien se levanta para recibirla.",
    ],
    fontes: "Liturgia de 24/12/2026 (manhã): 2Sm 7,1-5.8b-12.14a.16; Sl 88(89); Lc 1,67-79.",
    fontesEs: "Liturgia del 24/12/2026 (mañana): 2 Sam 7,1-5.8b-12.14a.16; Sal 88(89); Lc 1,67-79.",
  ),
  PublicacaoInstagram(
    id: "2026-12-22-santa-cabrini",
    data: "2026-12-22",
    titulo: "Santa Francisca Xavier Cabrini, a santa que cruzou o oceano pelos migrantes",
    tituloEs: "Santa Francisca Javier Cabrini, la santa que cruzó el océano por los migrantes",
    secao: "Santo do dia",
    secaoEs: "Santo del día",
    tags: ["Santo do dia", "Santa Cabrini", "Migrantes"],
    clara: true,
    cards: [
      "assets/conteudo/2026-12-22-santa-cabrini/01.webp",
      "assets/conteudo/2026-12-22-santa-cabrini/02.webp",
      "assets/conteudo/2026-12-22-santa-cabrini/03.webp",
      "assets/conteudo/2026-12-22-santa-cabrini/04.webp",
    ],
    legenda: "A santa que cruzou o oceano pelos migrantes.\n\nHoje, 22 de dezembro, a Igreja recorda no Martirológio Romano Santa Francisca Xavier Cabrini, no dia da sua morte em Chicago, em 1917. Nascida na Lombardia, em 1850, a caçula de treze filhos, ela fundou em 1880 as Missionárias do Sagrado Coração de Jesus e, a pedido do Papa Leão XIII, partiu para a América para cuidar dos imigrantes italianos, pobres e muitas vezes abandonados.\n\nCom saúde frágil e uma confiança enorme em Deus, Madre Cabrini atravessou o Atlântico dezenas de vezes e fundou escolas, hospitais e orfanatos em vários países. Para ela, nenhum migrante era um número: era um filho de Deus.\n\nCanonizada em 1946 por Pio XII, foi proclamada padroeira celestial dos migrantes em 1950. Num tempo em que tanta gente precisa deixar a sua terra, a vida dela continua a falar: acolher quem chega é acolher o próprio Cristo.\n\nSanta Francisca Xavier Cabrini, rogai por nós — e por todos os migrantes e refugiados.\n\nVocê conhece alguém que vive longe da sua terra? Marca essa pessoa aqui para rezarmos por ela.\n\n#SantoDoDia #SantaCabrini #Migrantes #HistóriaDaIgreja #IgrejaCatólica #Dabar",
    legendaEs: "La santa que cruzó el océano por los migrantes.\n\nHoy, 22 de diciembre, la Iglesia recuerda en el Martirologio Romano a Santa Francisca Javier Cabrini, en el día de su muerte en Chicago, en 1917. Nacida en Lombardía en 1850, la menor de trece hijos, fundó en 1880 las Misioneras del Sagrado Corazón de Jesús y, a petición del Papa León XIII, partió a América para cuidar a los inmigrantes italianos, pobres y muchas veces abandonados.\n\nCon salud frágil y una confianza enorme en Dios, la Madre Cabrini cruzó el Atlántico decenas de veces y fundó escuelas, hospitales y orfanatos en varios países. Para ella, ningún migrante era un número: era un hijo de Dios.\n\nCanonizada en 1946 por Pío XII, fue proclamada patrona celestial de los migrantes en 1950. En un tiempo en que tanta gente necesita dejar su tierra, su vida sigue hablando: acoger a quien llega es acoger al propio Cristo.\n\nSanta Francisca Javier Cabrini, ruega por nosotros, y por todos los migrantes y refugiados.\n\n¿Conoces a alguien que vive lejos de su tierra? Etiqueta a esa persona aquí para rezar por ella.\n\n#SantoDoDia #SantaCabrini #Migrantes #HistóriaDaIgreja #IgrejaCatólica #Dabar",
    linkInstagram: "https://www.instagram.com/p/DhRK-sECQBl/",
    citacao: "Para ela, nenhum migrante era um número: era um filho de Deus.",
    citacaoEs: "Para ella, ningún migrante era un número: era un hijo de Dios.",
    referencia: "@dabar.catolico, Santo do dia, 22/12/2026",
    referenciaEs: "@dabar.catolico, Santo del día, 22/12/2026",
    aprofundamento: [
      "Hoje, 22 de dezembro, a Igreja recorda no Martirológio Romano Santa Francisca Xavier Cabrini, no dia da sua morte em Chicago, em 1917. Nascida na Lombardia, em 1850, a caçula de treze filhos, ela fundou em 1880 as Missionárias do Sagrado Coração de Jesus e, a pedido do Papa Leão XIII, partiu para a América para cuidar dos imigrantes italianos, pobres e muitas vezes abandonados.",
      "Com saúde frágil e uma confiança enorme em Deus, Madre Cabrini atravessou o Atlântico dezenas de vezes e fundou escolas, hospitais e orfanatos em vários países. Para ela, nenhum migrante era um número: era um filho de Deus. A fé dela não era discurso sobre os pobres; era navio, obra, escola e hospital.",
      "Canonizada em 1946 por Pio XII, foi proclamada padroeira celestial dos migrantes em 1950. Num tempo em que tanta gente precisa deixar a sua terra, a vida dela continua a falar: acolher quem chega é acolher o próprio Cristo.",
      "Santa Francisca Xavier Cabrini, rogai por nós — e por todos os migrantes e refugiados. Você conhece alguém que vive longe da sua terra? Reza hoje por essa pessoa pelo nome.",
    ],
    aprofundamentoEs: [
      "Hoy, 22 de diciembre, la Iglesia recuerda en el Martirologio Romano a Santa Francisca Javier Cabrini, en el día de su muerte en Chicago, en 1917. Nacida en Lombardía en 1850, la menor de trece hijos, fundó en 1880 las Misioneras del Sagrado Corazón de Jesús y, a petición del Papa León XIII, partió a América para cuidar a los inmigrantes italianos, pobres y muchas veces abandonados.",
      "Con salud frágil y una confianza enorme en Dios, la Madre Cabrini cruzó el Atlántico decenas de veces y fundó escuelas, hospitales y orfanatos en varios países. Para ella, ningún migrante era un número: era un hijo de Dios. Su fe no era discurso sobre los pobres; era barco, obra, escuela y hospital.",
      "Canonizada en 1946 por Pío XII, fue proclamada patrona celestial de los migrantes en 1950. En un tiempo en que tanta gente necesita dejar su tierra, su vida sigue hablando: acoger a quien llega es acoger al propio Cristo.",
      "Santa Francisca Javier Cabrini, ruega por nosotros, y por todos los migrantes y refugiados. ¿Conoces a alguien que vive lejos de su tierra? Reza hoy por esa persona por su nombre.",
    ],
    fontes: "Martirológio Romano, 22 de dezembro.",
    fontesEs: "Martirologio Romano, 22 de diciembre.",
  ),
  PublicacaoInstagram(
    id: "2026-12-22-tripe-do-caminho",
    data: "2026-12-22",
    titulo: "O tripé do Caminho: Palavra, Liturgia e Comunidade",
    tituloEs: "El trípode del Camino: Palabra, Liturgia y Comunidad",
    secao: "Caminho Neocatecumenal",
    secaoEs: "Camino Neocatecumenal",
    tags: ["Caminho Neocatecumenal", "Doutrina"],
    clara: false,
    cards: [
      "assets/conteudo/2026-12-22-tripe-do-caminho/01.webp",
      "assets/conteudo/2026-12-22-tripe-do-caminho/02.webp",
      "assets/conteudo/2026-12-22-tripe-do-caminho/03.webp",
      "assets/conteudo/2026-12-22-tripe-do-caminho/04.webp",
      "assets/conteudo/2026-12-22-tripe-do-caminho/05.webp",
      "assets/conteudo/2026-12-22-tripe-do-caminho/06.webp",
    ],
    legenda: "O tripé do Caminho: Palavra, Liturgia e Comunidade.\n\nMuita gente pergunta o que sustenta a vida de uma comunidade do Caminho Neocatecumenal ao longo de tantos anos. A resposta é simples e profunda: três apoios que se seguram uns aos outros.\n\nA Palavra chama: Deus fala hoje, na nossa história concreta, e a escuta em comunidade ilumina, corrige e consola. A Liturgia alimenta: na Eucaristia, Cristo se entrega e forma em nós a sua vida — não é prêmio para quem já está pronto, é alimento para quem caminha. E a Comunidade sustenta: é nela que a Palavra se verifica na vida real, no perdão, na partilha e na ajuda concreta ao irmão.\n\nUm tripé não fica de pé com duas pernas. Palavra sem comunidade vira ideia; comunidade sem Liturgia vira só um grupo de amigos; Liturgia sem Palavra vira costume. Juntos, os três apoios formam cristãos adultos na fé.\n\nE na tua vida, qual perna está mais fraca: Palavra, Liturgia ou Comunidade? Conta nos comentários e marca alguém da tua comunidade.\n\n#CaminhoNeocatecumenal #Neocatecumenal #IniciaçãoCristã #PalavraDeDeus #Eucaristia #Comunidade #IgrejaCatólica #Dabar",
    legendaEs: "El trípode del Camino: Palabra, Liturgia y Comunidad.\n\nMucha gente pregunta qué sostiene la vida de una comunidad del Camino Neocatecumenal a lo largo de tantos años. La respuesta es sencilla y profunda: tres apoyos que se sostienen unos a otros.\n\nLa Palabra llama: Dios habla hoy, en nuestra historia concreta, y la escucha en comunidad ilumina, corrige y consuela. La Liturgia alimenta: en la Eucaristía, Cristo se entrega y forma en nosotros su vida; no es un premio para quien ya está listo, es alimento para quien camina. Y la Comunidad sostiene: en ella la Palabra se verifica en la vida real, en el perdón, en el compartir y en la ayuda concreta al hermano.\n\nUn trípode no se mantiene en pie con dos patas. Palabra sin comunidad se vuelve idea; comunidad sin Liturgia, solo un grupo de amigos; Liturgia sin Palabra, costumbre. Juntos, los tres apoyos forman cristianos adultos en la fe.\n\nY en tu vida, ¿qué pata está más débil: Palabra, Liturgia o Comunidad? Cuéntanos en los comentarios y etiqueta a alguien de tu comunidad.\n\n#CaminhoNeocatecumenal #Neocatecumenal #IniciaçãoCristã #PalavraDeDeus #Eucaristia #Comunidade #IgrejaCatólica #Dabar",
    linkInstagram: "https://www.instagram.com/p/DhRK6lfCVyg/",
    citacao: "Palavra, Liturgia e Comunidade: três apoios, uma só vida cristã.",
    citacaoEs:
        "Palabra, Liturgia y Comunidad: tres apoyos, una sola vida cristiana.",
    referencia: "@dabar.catolico, 22/12/2026",
    referenciaEs: "@dabar.catolico, 22/12/2026",
    aprofundamento: [
      "Muita gente pergunta o que sustenta a vida de uma comunidade do Caminho Neocatecumenal ao longo de tantos anos. A resposta é simples e profunda: três apoios que se seguram uns aos outros. Sem um deles, a fé manca.",
      "A Palavra que chama: no Caminho, a Palavra não é informação sobre Deus: é Deus falando hoje, na história concreta de cada um. Escutada em comunidade, ela ilumina a vida, corrige, consola e põe a pessoa a caminho. Por isso a celebração da Palavra prepara a Eucaristia: primeiro Deus fala, depois nós respondemos.",
      "A Liturgia que alimenta: a Eucaristia não é um prêmio para quem já está pronto: é alimento para quem caminha. Na Liturgia, Cristo se entrega e forma em nós a sua vida. Quem só escuta, mas não celebra, fica sem a fonte; quem celebra sem escutar corre o risco de cair no rito vazio.",
      "A Comunidade que sustenta: ninguém se converte sozinho por muito tempo. A comunidade é o lugar onde a Palavra se verifica na vida: perdão, partilha, correção fraterna e ajuda concreta. É nela que aprendemos, pouco a pouco, a amar o outro como Cristo nos amou.",
      "Um tripé não fica de pé com duas pernas. Palavra sem comunidade vira ideia; comunidade sem Liturgia vira só um grupo de amigos; Liturgia sem Palavra vira costume. Juntos, os três apoios sustentam uma fé adulta, provada na vida real. E na tua vida, qual perna está mais fraca: Palavra, Liturgia ou Comunidade?",
    ],
    aprofundamentoEs: [
      "Mucha gente pregunta qué sostiene la vida de una comunidad del Camino Neocatecumenal a lo largo de tantos años. La respuesta es sencilla y profunda: tres apoyos que se sostienen unos a otros. Sin uno de ellos, la fe cojea.",
      "La Palabra que llama: en el Camino, la Palabra no es información sobre Dios: es Dios hablando hoy, en la historia concreta de cada uno. Escuchada en comunidad, ilumina la vida, corrige, consuela y pone a la persona en camino. Por eso la celebración de la Palabra prepara la Eucaristía: primero Dios habla, después nosotros respondemos.",
      "La Liturgia que alimenta: la Eucaristía no es un premio para quien ya está listo: es alimento para quien camina. En la Liturgia, Cristo se entrega y forma en nosotros su vida. Quien solo escucha, pero no celebra, se queda sin la fuente; quien celebra sin escuchar corre el riesgo de caer en el rito vacío.",
      "La Comunidad que sostiene: nadie se convierte solo por mucho tiempo. La comunidad es el lugar donde la Palabra se verifica en la vida: perdón, compartir, corrección fraterna y ayuda concreta. En ella aprendemos, poco a poco, a amar al otro como Cristo nos amó.",
      "Un trípode no se mantiene en pie con dos patas. Palabra sin comunidad se vuelve idea; comunidad sin Liturgia se vuelve solo un grupo de amigos; Liturgia sin Palabra se vuelve costumbre. Juntos, los tres apoyos sostienen una fe adulta, probada en la vida real. Y en tu vida, ¿qué pata está más débil: Palabra, Liturgia o Comunidad?",
    ],
    fontes: "Catequeses do Caminho Neocatecumenal sobre a Palavra, a Liturgia e a Comunidade.",
    fontesEs: "Catequesis del Camino Neocatecumenal sobre la Palabra, la Liturgia y la Comunidad.",
  ),
];
