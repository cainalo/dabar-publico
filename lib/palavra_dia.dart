/// Palavra do Dia: módulo isolado, sem interface.
///
/// Pool curado de versículos curtos e edificantes, equilibrado
/// entre Antigo Testamento, Salmos, Evangelho e restante do Novo
/// Testamento (32 de cada grupo, 128 no total). Cada entrada guarda
/// só a referência na Bíblia embutida — `codigo` do livro (o mesmo
/// de [LivroBiblia.codigo]), `capitulo` e `numero` do versículo na
/// numeração da Bíblia embutida — mais o texto e a referência em
/// espanhol. O texto em português **não** é digitado aqui: sai da
/// Bíblia embutida via [PalavraDia.textoPt], para nunca divergir
/// dela. O texto em espanhol é tradução própria, feita para o app
/// a partir do sentido do versículo (não é citação de nenhuma
/// edição espanhola publicada); a referência em espanhol serve
/// para localizar o versículo numa Bíblia católica em espanhol.
///
/// Salmos, atenção à numeração: a Bíblia embutida segue a
/// numeração hebraica do salmo e não conta o título como
/// versículo. A referência católica tradicional em espanhol
/// (Septuaginta/Vulgata, a do Lecionário) numera a maioria dos
/// salmos um número abaixo e, em vários, conta o título como
/// versículo 1 (ou 1–2). Por isso [PalavraDia.referenciaEs] traz
/// primeiro o número católico e, entre parênteses, o hebraico —
/// ex.: o pastor é «Salmo 22 (23),1» — e o versículo já vem
/// deslocado quando o título conta: o «coração puro» é
/// PSA 51,10 na Bíblia embutida e «Salmo 50 (51),12» em espanhol.
/// Quando as duas numerações coincidem (Salmo 1, Salmo 150), vai
/// um número só.
///
/// Sorteio: determinístico por dia do calendário, sem repetir
/// dentro do ciclo. O ciclo tem o tamanho do pool (128 dias) e é
/// uma permutação embaralhada com PRNG próprio de 32 bits
/// ([Gerador32PalavraDia]), semeado pelo número do ciclo a partir
/// de época fixa ([epocaPalavraDia]). Na virada de ciclo o
/// primeiro dia nunca repete o último do ciclo anterior (ver
/// [ordemDoCicloPalavraDia]). Nada aqui lê relógio, disco ou
/// rede: quem chama passa a data, e a API é pura e testável.
library;

import 'biblia.dart';

/// Grupo do pool, para o equilíbrio entre as partes da Bíblia.
/// [novoTestamento] é o Novo Testamento fora os Evangelhos, que
/// têm grupo próprio.
enum GrupoPalavraDia { antigoTestamento, salmos, evangelho, novoTestamento }

extension GrupoPalavraDiaRotulo on GrupoPalavraDia {
  String get rotuloPt => switch (this) {
    GrupoPalavraDia.antigoTestamento => 'Antigo Testamento',
    GrupoPalavraDia.salmos => 'Salmos',
    GrupoPalavraDia.evangelho => 'Evangelho',
    GrupoPalavraDia.novoTestamento => 'Novo Testamento',
  };

  String get rotuloEs => switch (this) {
    GrupoPalavraDia.antigoTestamento => 'Antiguo Testamento',
    GrupoPalavraDia.salmos => 'Salmos',
    GrupoPalavraDia.evangelho => 'Evangelio',
    GrupoPalavraDia.novoTestamento => 'Nuevo Testamento',
  };
}

/// Uma palavra do pool: referência na Bíblia embutida + espanhol.
class PalavraDia {
  const PalavraDia(
    this.codigo,
    this.capitulo,
    this.numero,
    this.grupo,
    this.textoEs,
    this.referenciaEs,
  );

  /// Código do livro na Bíblia embutida (ex.: 'GEN', 'PSA', 'JHN').
  final String codigo;

  /// Capítulo na numeração da Bíblia embutida (Salmos: hebraica).
  final int capitulo;

  /// Versículo na numeração da Bíblia embutida (título do salmo
  /// não conta).
  final int numero;

  final GrupoPalavraDia grupo;

  /// Texto em espanhol, tradução própria para o app.
  final String textoEs;

  /// Referência católica em espanhol. Nos Salmos, número católico
  /// primeiro e hebraico entre parênteses, com o versículo já na
  /// numeração católica (ver o comentário do arquivo).
  final String referenciaEs;

  /// Chave estável da entrada: a mesma da marcação do versículo.
  String get chave => '$codigo|$capitulo|$numero';

  /// Versículo em português, lido da Bíblia embutida. `null` se a
  /// referência não existir nela (não deve acontecer com o pool).
  Versiculo? versiculoPt(Biblia biblia) =>
      biblia.versiculo(codigo, capitulo, numero);

  /// Texto em português, direto da Bíblia embutida.
  String? textoPt(Biblia biblia) => versiculoPt(biblia)?.texto;

  /// Referência em português com o nome do livro da Bíblia
  /// embutida (ex.: «Salmos 23,1»).
  String? referenciaPt(Biblia biblia) => versiculoPt(biblia)?.referencia;

  /// Texto no idioma pedido; em português vem da Bíblia embutida.
  String? textoEm(Biblia biblia, {required bool espanhol}) =>
      espanhol ? textoEs : textoPt(biblia);

  /// Referência no idioma pedido.
  String? referenciaEm(Biblia biblia, {required bool espanhol}) =>
      espanhol ? referenciaEs : referenciaPt(biblia);

  @override
  bool operator ==(Object other) => other is PalavraDia && other.chave == chave;

  @override
  int get hashCode => chave.hashCode;

  @override
  String toString() => 'PalavraDia($chave, $referenciaEs)';
}

const _at = GrupoPalavraDia.antigoTestamento;
const _sl = GrupoPalavraDia.salmos;
const _ev = GrupoPalavraDia.evangelho;
const _nt = GrupoPalavraDia.novoTestamento;

/// Pool curado: 128 entradas, 32 por grupo, versículos curtos e
/// edificantes. Ordem canônica dentro de cada grupo; a ordem de
/// exibição quem decide é o sorteio, não esta lista.
const List<PalavraDia> poolPalavraDia = [
  // Antigo Testamento (sem Salmos).
  PalavraDia(
    'GEN',
    1,
    27,
    _at,
    'Dios creó al hombre a su imagen; a imagen de Dios lo creó, varón y mujer los creó.',
    'Génesis 1,27',
  ),
  PalavraDia(
    'GEN',
    12,
    2,
    _at,
    'Haré de ti una nación grande, te bendeciré y engrandeceré tu nombre, y serás una bendición.',
    'Génesis 12,2',
  ),
  PalavraDia(
    'GEN',
    28,
    15,
    _at,
    'Yo estoy contigo y te guardaré dondequiera que vayas, y te haré volver a esta tierra, porque no te abandonaré hasta cumplir lo que te he prometido.',
    'Génesis 28,15',
  ),
  PalavraDia(
    'EXO',
    14,
    14,
    _at,
    'El Señor luchará por ustedes; ustedes quédense quietos.',
    'Éxodo 14,14',
  ),
  PalavraDia(
    'EXO',
    33,
    14,
    _at,
    'Mi presencia irá contigo y te daré descanso.',
    'Éxodo 33,14',
  ),
  PalavraDia(
    'DEU',
    6,
    5,
    _at,
    'Amarás al Señor, tu Dios, con todo tu corazón, con toda tu alma y con todas tus fuerzas.',
    'Deuteronomio 6,5',
  ),
  PalavraDia(
    'DEU',
    31,
    8,
    _at,
    'El Señor mismo irá delante de ti; él estará contigo, no te dejará ni te abandonará. No temas ni te acobardes.',
    'Deuteronomio 31,8',
  ),
  PalavraDia(
    'JOS',
    1,
    9,
    _at,
    '¿No te lo he mandado? Sé fuerte y valiente; no temas ni te acobardes, porque el Señor, tu Dios, estará contigo dondequiera que vayas.',
    'Josué 1,9',
  ),
  PalavraDia(
    '1CH',
    16,
    11,
    _at,
    'Busquen al Señor y su fuerza, busquen su rostro siempre.',
    '1 Crónicas 16,11',
  ),
  PalavraDia(
    'TOB',
    4,
    15,
    _at,
    'No hagas a nadie lo que tú aborreces. No bebas vino hasta embriagarte, ni te acompañe la embriaguez en tu camino.',
    'Tobías 4,15',
  ),
  PalavraDia(
    'JOB',
    1,
    21,
    _at,
    'Desnudo salí del vientre de mi madre y desnudo volveré a él. El Señor me lo dio y el Señor me lo quitó; bendito sea el nombre del Señor.',
    'Job 1,21',
  ),
  PalavraDia(
    'JOB',
    19,
    25,
    _at,
    'Yo sé que mi Redentor vive y que al final se levantará sobre la tierra.',
    'Job 19,25',
  ),
  PalavraDia(
    'PRO',
    3,
    5,
    _at,
    'Confía en el Señor con todo tu corazón y no te apoyes en tu propia prudencia.',
    'Proverbios 3,5',
  ),
  PalavraDia(
    'PRO',
    16,
    3,
    _at,
    'Encomienda al Señor tus obras y tus proyectos se realizarán.',
    'Proverbios 16,3',
  ),
  PalavraDia(
    'PRO',
    17,
    17,
    _at,
    'El amigo ama en todo tiempo; el hermano nace para la hora de la adversidad.',
    'Proverbios 17,17',
  ),
  PalavraDia(
    'PRO',
    18,
    10,
    _at,
    'El nombre del Señor es una torre fuerte: el justo corre a ella y está a salvo.',
    'Proverbios 18,10',
  ),
  PalavraDia(
    'ECC',
    3,
    1,
    _at,
    'Todo tiene su momento, y cada cosa su tiempo bajo el cielo.',
    'Eclesiastés 3,1',
  ),
  PalavraDia(
    'WIS',
    3,
    1,
    _at,
    'Las almas de los justos están en manos de Dios y ningún tormento las alcanzará.',
    'Sabiduría 3,1',
  ),
  PalavraDia(
    'SIR',
    6,
    14,
    _at,
    'Un amigo fiel es una protección poderosa; quien lo encuentra, encuentra un tesoro.',
    'Eclesiástico (Sirácida) 6,14',
  ),
  PalavraDia(
    'ISA',
    26,
    3,
    _at,
    'Tú guardas en paz perfecta a quien tiene la mente firme, porque confía en ti.',
    'Isaías 26,3',
  ),
  PalavraDia(
    'ISA',
    40,
    31,
    _at,
    'Los que esperan en el Señor renuevan sus fuerzas, suben con alas como águilas, corren sin cansarse y caminan sin fatigarse.',
    'Isaías 40,31',
  ),
  PalavraDia(
    'ISA',
    41,
    10,
    _at,
    'No temas, porque yo estoy contigo; no te acobardes, porque yo soy tu Dios. Te fortaleceré, te ayudaré y te sostendré con la diestra de mi justicia.',
    'Isaías 41,10',
  ),
  PalavraDia(
    'ISA',
    49,
    15,
    _at,
    '¿Puede una madre olvidar al niño que amamanta y no compadecerse del hijo de sus entrañas? Aunque ella lo olvidara, yo nunca te olvidaré.',
    'Isaías 49,15',
  ),
  PalavraDia(
    'ISA',
    53,
    5,
    _at,
    'Fue traspasado por nuestras rebeliones, aplastado por nuestras culpas; el castigo que nos trae la paz cayó sobre él, y por sus heridas fuimos curados.',
    'Isaías 53,5',
  ),
  PalavraDia(
    'ISA',
    60,
    1,
    _at,
    'Levántate y resplandece, porque ha llegado tu luz y la gloria del Señor amanece sobre ti.',
    'Isaías 60,1',
  ),
  PalavraDia(
    'JER',
    1,
    5,
    _at,
    'Antes de formarte en el vientre te conocí; antes de que nacieras te consagré y te constituí profeta de las naciones.',
    'Jeremías 1,5',
  ),
  PalavraDia(
    'JER',
    29,
    11,
    _at,
    'Yo sé los planes que tengo para ustedes —dice el Señor—, planes de paz y no de desgracia, para darles un futuro y una esperanza.',
    'Jeremías 29,11',
  ),
  PalavraDia(
    'JER',
    31,
    3,
    _at,
    'El Señor se me apareció desde lejos: te he amado con amor eterno; por eso te he atraído con misericordia.',
    'Jeremías 31,3',
  ),
  PalavraDia(
    'LAM',
    3,
    23,
    _at,
    'Se renuevan cada mañana; grande es tu fidelidad.',
    'Lamentaciones 3,23',
  ),
  PalavraDia(
    'EZK',
    36,
    26,
    _at,
    'Les daré un corazón nuevo y pondré en ustedes un espíritu nuevo; quitaré de su carne el corazón de piedra y les daré un corazón de carne.',
    'Ezequiel 36,26',
  ),
  PalavraDia(
    'HOS',
    6,
    6,
    _at,
    'Quiero misericordia y no sacrificio, conocimiento de Dios más que holocaustos.',
    'Oseas 6,6',
  ),
  PalavraDia(
    'MIC',
    6,
    8,
    _at,
    'Se te ha indicado, hombre, lo que es bueno y lo que el Señor espera de ti: practicar la justicia, amar la misericordia y caminar humildemente con tu Dios.',
    'Miqueas 6,8',
  ),

  // Salmos. capitulo/numero na numeração da Bíblia embutida
  // (hebraica, título sem contar); referenciaEs na católica.
  PalavraDia(
    'PSA',
    1,
    2,
    _sl,
    'Su gozo está en la ley del Señor y medita su ley día y noche.',
    'Salmo 1,2',
  ),
  PalavraDia(
    'PSA',
    16,
    11,
    _sl,
    'Me mostrarás el camino de la vida; en tu presencia hay plenitud de gozo, a tu derecha, delicias para siempre.',
    'Salmo 15 (16),11',
  ),
  PalavraDia(
    'PSA',
    19,
    1,
    _sl,
    'Los cielos proclaman la gloria de Dios y el firmamento anuncia la obra de sus manos.',
    'Salmo 18 (19),2',
  ),
  PalavraDia(
    'PSA',
    23,
    1,
    _sl,
    'El Señor es mi pastor, nada me falta.',
    'Salmo 22 (23),1',
  ),
  PalavraDia(
    'PSA',
    23,
    4,
    _sl,
    'Aunque camine por un valle oscuro, no temeré ningún mal, porque tú estás conmigo; tu vara y tu cayado me consuelan.',
    'Salmo 22 (23),4',
  ),
  PalavraDia(
    'PSA',
    27,
    1,
    _sl,
    'El Señor es mi luz y mi salvación, ¿a quién temeré? El Señor es la fortaleza de mi vida, ¿de quién tendré miedo?',
    'Salmo 26 (27),1',
  ),
  PalavraDia(
    'PSA',
    34,
    8,
    _sl,
    'Prueben y vean qué bueno es el Señor; dichoso quien se refugia en él.',
    'Salmo 33 (34),9',
  ),
  PalavraDia(
    'PSA',
    34,
    18,
    _sl,
    'El Señor está cerca de los corazones quebrantados y salva a los espíritus abatidos.',
    'Salmo 33 (34),19',
  ),
  PalavraDia(
    'PSA',
    37,
    4,
    _sl,
    'Deléitate en el Señor y él te concederá los deseos de tu corazón.',
    'Salmo 36 (37),4',
  ),
  PalavraDia(
    'PSA',
    42,
    1,
    _sl,
    'Como la cierva anhela las corrientes de agua, así mi alma te anhela a ti, Dios mío.',
    'Salmo 41 (42),2',
  ),
  PalavraDia(
    'PSA',
    46,
    1,
    _sl,
    'Dios es nuestro refugio y fortaleza, auxilio siempre presente en la angustia.',
    'Salmo 45 (46),2',
  ),
  PalavraDia(
    'PSA',
    46,
    10,
    _sl,
    'Quédense quietos y reconozcan que yo soy Dios; seré exaltado entre las naciones, seré exaltado en la tierra.',
    'Salmo 45 (46),11',
  ),
  PalavraDia(
    'PSA',
    51,
    10,
    _sl,
    'Crea en mí, oh Dios, un corazón puro y renueva en mi interior un espíritu firme.',
    'Salmo 50 (51),12',
  ),
  PalavraDia(
    'PSA',
    51,
    17,
    _sl,
    'El sacrificio que agrada a Dios es un espíritu quebrantado; tú no desprecias, oh Dios, un corazón contrito y humillado.',
    'Salmo 50 (51),19',
  ),
  PalavraDia(
    'PSA',
    73,
    26,
    _sl,
    'Mi carne y mi corazón desfallecen, pero Dios es la roca de mi corazón y mi porción para siempre.',
    'Salmo 72 (73),26',
  ),
  PalavraDia(
    'PSA',
    86,
    5,
    _sl,
    'Tú, Señor, eres bueno y perdonador, rico en misericordia con todos los que te invocan.',
    'Salmo 85 (86),5',
  ),
  PalavraDia(
    'PSA',
    90,
    12,
    _sl,
    'Enséñanos a contar nuestros días para que alcancemos un corazón sabio.',
    'Salmo 89 (90),12',
  ),
  PalavraDia(
    'PSA',
    91,
    1,
    _sl,
    'El que habita al amparo del Altísimo descansará a la sombra del Todopoderoso.',
    'Salmo 90 (91),1',
  ),
  PalavraDia(
    'PSA',
    91,
    11,
    _sl,
    'Él mandará a sus ángeles que te guarden en todos tus caminos.',
    'Salmo 90 (91),11',
  ),
  PalavraDia(
    'PSA',
    103,
    8,
    _sl,
    'El Señor es compasivo y misericordioso, lento a la ira y rico en amor.',
    'Salmo 102 (103),8',
  ),
  PalavraDia(
    'PSA',
    112,
    1,
    _sl,
    '¡Aleluya! Dichoso el hombre que teme al Señor y se complace mucho en sus mandamientos.',
    'Salmo 111 (112),1',
  ),
  PalavraDia(
    'PSA',
    118,
    24,
    _sl,
    'Este es el día que hizo el Señor; alegrémonos y gocemos en él.',
    'Salmo 117 (118),24',
  ),
  PalavraDia(
    'PSA',
    119,
    105,
    _sl,
    'Tu palabra es lámpara para mis pies y luz para mi camino.',
    'Salmo 118 (119),105',
  ),
  PalavraDia(
    'PSA',
    121,
    2,
    _sl,
    'Mi auxilio viene del Señor, que hizo el cielo y la tierra.',
    'Salmo 120 (121),2',
  ),
  PalavraDia(
    'PSA',
    126,
    5,
    _sl,
    'Los que siembran con lágrimas cosecharán con alegría.',
    'Salmo 125 (126),5',
  ),
  PalavraDia(
    'PSA',
    127,
    1,
    _sl,
    'Si el Señor no construye la casa, en vano trabajan los constructores; si el Señor no guarda la ciudad, en vano vigila el centinela.',
    'Salmo 126 (127),1',
  ),
  PalavraDia(
    'PSA',
    130,
    5,
    _sl,
    'Espero en el Señor, mi alma espera y confía en su palabra.',
    'Salmo 129 (130),5',
  ),
  PalavraDia(
    'PSA',
    133,
    1,
    _sl,
    '¡Qué bueno y agradable es que los hermanos vivan unidos!',
    'Salmo 132 (133),1',
  ),
  PalavraDia(
    'PSA',
    139,
    14,
    _sl,
    'Te doy gracias porque me hiciste de modo admirable; maravillosas son tus obras y mi alma lo sabe bien.',
    'Salmo 138 (139),14',
  ),
  PalavraDia(
    'PSA',
    145,
    18,
    _sl,
    'El Señor está cerca de todos los que lo invocan, de todos los que lo invocan de verdad.',
    'Salmo 144 (145),18',
  ),
  PalavraDia(
    'PSA',
    147,
    3,
    _sl,
    'Él sana a los de corazón quebrantado y venda sus heridas.',
    'Salmo 146 (147),3',
  ),
  PalavraDia(
    'PSA',
    150,
    6,
    _sl,
    'Todo ser que respira alabe al Señor. ¡Aleluya!',
    'Salmo 150,6',
  ),

  // Evangelho.
  PalavraDia(
    'MAT',
    4,
    4,
    _ev,
    'No solo de pan vive el hombre, sino de toda palabra que sale de la boca de Dios.',
    'Mateo 4,4',
  ),
  PalavraDia(
    'MAT',
    5,
    3,
    _ev,
    'Dichosos los pobres de espíritu, porque de ellos es el Reino de los cielos.',
    'Mateo 5,3',
  ),
  PalavraDia(
    'MAT',
    5,
    8,
    _ev,
    'Dichosos los limpios de corazón, porque verán a Dios.',
    'Mateo 5,8',
  ),
  PalavraDia(
    'MAT',
    5,
    9,
    _ev,
    'Dichosos los que trabajan por la paz, porque serán llamados hijos de Dios.',
    'Mateo 5,9',
  ),
  PalavraDia(
    'MAT',
    5,
    14,
    _ev,
    'Ustedes son la luz del mundo. No puede esconderse una ciudad situada en lo alto de un monte.',
    'Mateo 5,14',
  ),
  PalavraDia(
    'MAT',
    6,
    33,
    _ev,
    'Busquen primero el Reino de Dios y su justicia, y todo lo demás se les dará por añadidura.',
    'Mateo 6,33',
  ),
  PalavraDia(
    'MAT',
    7,
    7,
    _ev,
    'Pidan y se les dará; busquen y encontrarán; llamen y se les abrirá.',
    'Mateo 7,7',
  ),
  PalavraDia(
    'MAT',
    11,
    28,
    _ev,
    'Vengan a mí todos los que están cansados y agobiados, y yo los aliviaré.',
    'Mateo 11,28',
  ),
  PalavraDia(
    'MAT',
    18,
    20,
    _ev,
    'Donde dos o tres se reúnen en mi nombre, allí estoy yo en medio de ellos.',
    'Mateo 18,20',
  ),
  PalavraDia(
    'MAT',
    28,
    20,
    _ev,
    'Enséñenles a guardar todo lo que les he mandado. Y yo estaré con ustedes todos los días, hasta el fin del mundo.',
    'Mateo 28,20',
  ),
  PalavraDia(
    'MRK',
    1,
    15,
    _ev,
    'Se ha cumplido el tiempo y el Reino de Dios está cerca; conviértanse y crean en el Evangelio.',
    'Marcos 1,15',
  ),
  PalavraDia('MRK', 6, 50, _ev, '¡Ánimo, soy yo; no teman!', 'Marcos 6,50'),
  PalavraDia(
    'MRK',
    9,
    23,
    _ev,
    'Todo es posible para el que cree.',
    'Marcos 9,23',
  ),
  PalavraDia(
    'MRK',
    12,
    31,
    _ev,
    'Amarás a tu prójimo como a ti mismo. No hay mandamiento mayor que estos.',
    'Marcos 12,31',
  ),
  PalavraDia(
    'LUK',
    1,
    37,
    _ev,
    'Ninguna palabra de Dios es imposible.',
    'Lucas 1,37',
  ),
  PalavraDia(
    'LUK',
    1,
    38,
    _ev,
    'Aquí está la esclava del Señor; hágase en mí según tu palabra.',
    'Lucas 1,38',
  ),
  PalavraDia('LUK', 1, 46, _ev, 'Mi alma engrandece al Señor.', 'Lucas 1,46'),
  PalavraDia(
    'LUK',
    2,
    14,
    _ev,
    'Gloria a Dios en lo alto del cielo, y en la tierra paz y buena voluntad para con los hombres.',
    'Lucas 2,14',
  ),
  PalavraDia(
    'LUK',
    6,
    36,
    _ev,
    'Sean misericordiosos, como su Padre es misericordioso.',
    'Lucas 6,36',
  ),
  PalavraDia(
    'LUK',
    12,
    32,
    _ev,
    'No temas, pequeño rebaño, porque su Padre ha querido darles el Reino.',
    'Lucas 12,32',
  ),
  PalavraDia(
    'LUK',
    19,
    10,
    _ev,
    'El Hijo del hombre ha venido a buscar y a salvar lo que estaba perdido.',
    'Lucas 19,10',
  ),
  PalavraDia(
    'LUK',
    24,
    32,
    _ev,
    '¿No ardía nuestro corazón dentro de nosotros mientras nos hablaba por el camino y nos explicaba las Escrituras?',
    'Lucas 24,32',
  ),
  PalavraDia(
    'JHN',
    1,
    14,
    _ev,
    'La Palabra se hizo carne y habitó entre nosotros, y hemos visto su gloria, gloria como del Hijo único del Padre, lleno de gracia y de verdad.',
    'Juan 1,14',
  ),
  PalavraDia(
    'JHN',
    3,
    16,
    _ev,
    'Tanto amó Dios al mundo que entregó a su Hijo único, para que todo el que cree en él no perezca, sino que tenga vida eterna.',
    'Juan 3,16',
  ),
  PalavraDia(
    'JHN',
    6,
    35,
    _ev,
    'Yo soy el pan de vida; el que viene a mí no tendrá hambre y el que cree en mí no tendrá sed jamás.',
    'Juan 6,35',
  ),
  PalavraDia(
    'JHN',
    8,
    12,
    _ev,
    'Yo soy la luz del mundo; el que me sigue no caminará en tinieblas, sino que tendrá la luz de la vida.',
    'Juan 8,12',
  ),
  PalavraDia(
    'JHN',
    10,
    11,
    _ev,
    'Yo soy el buen pastor; el buen pastor da su vida por las ovejas.',
    'Juan 10,11',
  ),
  PalavraDia(
    'JHN',
    11,
    25,
    _ev,
    'Yo soy la resurrección y la vida; el que cree en mí, aunque muera, vivirá.',
    'Juan 11,25',
  ),
  PalavraDia(
    'JHN',
    13,
    34,
    _ev,
    'Les doy un mandamiento nuevo: ámense unos a otros; como yo los he amado, ámense también ustedes unos a otros.',
    'Juan 13,34',
  ),
  PalavraDia(
    'JHN',
    14,
    6,
    _ev,
    'Yo soy el camino, la verdad y la vida; nadie va al Padre sino por mí.',
    'Juan 14,6',
  ),
  PalavraDia(
    'JHN',
    14,
    27,
    _ev,
    'Les dejo la paz, les doy mi paz; no se la doy como la da el mundo. No se turbe su corazón ni se acobarde.',
    'Juan 14,27',
  ),
  PalavraDia(
    'JHN',
    16,
    33,
    _ev,
    'Les he dicho esto para que tengan paz en mí. En el mundo tendrán tribulación, pero tengan ánimo: yo he vencido al mundo.',
    'Juan 16,33',
  ),

  // Novo Testamento (fora os Evangelhos).
  PalavraDia(
    'ACT',
    1,
    8,
    _nt,
    'Recibirán la fuerza del Espíritu Santo que descenderá sobre ustedes y serán mis testigos en Jerusalén, en toda Judea y Samaría, y hasta los confines de la tierra.',
    'Hechos de los Apóstoles 1,8',
  ),
  PalavraDia(
    'ACT',
    4,
    12,
    _nt,
    'No hay salvación en ningún otro, porque no se nos ha dado bajo el cielo otro nombre por el que podamos salvarnos.',
    'Hechos de los Apóstoles 4,12',
  ),
  PalavraDia(
    'ROM',
    5,
    5,
    _nt,
    'La esperanza no defrauda, porque el amor de Dios ha sido derramado en nuestros corazones por el Espíritu Santo que se nos ha dado.',
    'Romanos 5,5',
  ),
  PalavraDia(
    'ROM',
    8,
    28,
    _nt,
    'Sabemos que todo contribuye al bien de los que aman a Dios, de los que han sido llamados según su designio.',
    'Romanos 8,28',
  ),
  PalavraDia(
    'ROM',
    12,
    21,
    _nt,
    'No te dejes vencer por el mal; vence el mal con el bien.',
    'Romanos 12,21',
  ),
  PalavraDia(
    'ROM',
    15,
    13,
    _nt,
    'Que el Dios de la esperanza los llene de todo gozo y paz en la fe, para que rebosen de esperanza por la fuerza del Espíritu Santo.',
    'Romanos 15,13',
  ),
  PalavraDia(
    '1CO',
    13,
    4,
    _nt,
    'El amor es paciente y servicial; el amor no es envidioso, no se jacta, no se engríe.',
    '1 Corintios 13,4',
  ),
  PalavraDia(
    '1CO',
    13,
    13,
    _nt,
    'Ahora permanecen la fe, la esperanza y el amor, estas tres; pero la mayor de ellas es el amor.',
    '1 Corintios 13,13',
  ),
  PalavraDia(
    '1CO',
    15,
    58,
    _nt,
    'Manténganse firmes e inconmovibles, progresando siempre en la obra del Señor, sabiendo que su trabajo no es en vano en el Señor.',
    '1 Corintios 15,58',
  ),
  PalavraDia(
    '1CO',
    16,
    14,
    _nt,
    'Todo lo que hagan, háganlo con amor.',
    '1 Corintios 16,14',
  ),
  PalavraDia(
    '2CO',
    5,
    17,
    _nt,
    'Si alguien está en Cristo, es una criatura nueva; lo antiguo ha pasado, todo se ha hecho nuevo.',
    '2 Corintios 5,17',
  ),
  PalavraDia(
    'GAL',
    2,
    20,
    _nt,
    'Estoy crucificado con Cristo; ya no vivo yo, sino que Cristo vive en mí. La vida que ahora vivo en la carne la vivo en la fe en el Hijo de Dios, que me amó y se entregó por mí.',
    'Gálatas 2,20',
  ),
  PalavraDia(
    'GAL',
    6,
    9,
    _nt,
    'No nos cansemos de hacer el bien, porque a su tiempo cosecharemos si no desfallecemos.',
    'Gálatas 6,9',
  ),
  PalavraDia(
    'EPH',
    2,
    8,
    _nt,
    'Por gracia han sido salvados mediante la fe; y esto no viene de ustedes, es don de Dios.',
    'Efesios 2,8',
  ),
  PalavraDia(
    'EPH',
    4,
    32,
    _nt,
    'Sean buenos unos con otros, compasivos, perdonándose mutuamente como Dios los perdonó en Cristo.',
    'Efesios 4,32',
  ),
  PalavraDia(
    'PHP',
    4,
    4,
    _nt,
    'Alégrense siempre en el Señor; se lo repito: ¡alégrense!',
    'Filipenses 4,4',
  ),
  PalavraDia(
    'PHP',
    4,
    7,
    _nt,
    'La paz de Dios, que supera todo entendimiento, guardará sus corazones y sus pensamientos en Cristo Jesús.',
    'Filipenses 4,7',
  ),
  PalavraDia(
    'PHP',
    4,
    13,
    _nt,
    'Todo lo puedo en aquel que me fortalece.',
    'Filipenses 4,13',
  ),
  PalavraDia(
    'COL',
    3,
    17,
    _nt,
    'Todo lo que hagan, de palabra o de obra, háganlo en nombre del Señor Jesús, dando gracias a Dios Padre por medio de él.',
    'Colosenses 3,17',
  ),
  PalavraDia(
    '1TH',
    5,
    16,
    _nt,
    'Estén siempre alegres.',
    '1 Tesalonicenses 5,16',
  ),
  PalavraDia('1TH', 5, 17, _nt, 'Oren sin cesar.', '1 Tesalonicenses 5,17'),
  PalavraDia(
    '2TH',
    3,
    3,
    _nt,
    'El Señor es fiel; él los fortalecerá y los guardará del maligno.',
    '2 Tesalonicenses 3,3',
  ),
  PalavraDia(
    '2TI',
    1,
    7,
    _nt,
    'Dios no nos ha dado un espíritu de cobardía, sino de fuerza, de amor y de dominio propio.',
    '2 Timoteo 1,7',
  ),
  PalavraDia(
    '2TI',
    4,
    7,
    _nt,
    'He peleado el buen combate, he terminado la carrera, he conservado la fe.',
    '2 Timoteo 4,7',
  ),
  PalavraDia(
    'HEB',
    11,
    1,
    _nt,
    'La fe es garantía de lo que se espera y prueba de lo que no se ve.',
    'Hebreos 11,1',
  ),
  PalavraDia(
    'HEB',
    13,
    8,
    _nt,
    'Jesucristo es el mismo ayer, hoy y siempre.',
    'Hebreos 13,8',
  ),
  PalavraDia(
    'JAS',
    1,
    5,
    _nt,
    'Si a alguno le falta sabiduría, pídasela a Dios, que da a todos generosamente y sin reprochar, y se le dará.',
    'Santiago 1,5',
  ),
  PalavraDia(
    '1PE',
    5,
    7,
    _nt,
    'Descarguen en él todas sus preocupaciones, porque él cuida de ustedes.',
    '1 Pedro 5,7',
  ),
  PalavraDia(
    '1JN',
    4,
    7,
    _nt,
    'Amados, amémonos unos a otros, porque el amor viene de Dios y todo el que ama ha nacido de Dios y conoce a Dios.',
    '1 Juan 4,7',
  ),
  PalavraDia(
    '1JN',
    4,
    8,
    _nt,
    'El que no ama no conoce a Dios, porque Dios es amor.',
    '1 Juan 4,8',
  ),
  PalavraDia(
    'REV',
    3,
    20,
    _nt,
    'Estoy a la puerta y llamo; si alguien escucha mi voz y abre la puerta, entraré en su casa y cenaré con él y él conmigo.',
    'Apocalipsis 3,20',
  ),
  PalavraDia(
    'REV',
    21,
    4,
    _nt,
    'Enjugará toda lágrima de sus ojos y ya no habrá muerte, ni llanto, ni gritos, ni dolor, porque lo anterior ha pasado.',
    'Apocalipsis 21,4',
  ),
];

/// Contagem por grupo, para conferir o equilíbrio do pool.
Map<GrupoPalavraDia, int> contagemPorGrupoPalavraDia([
  List<PalavraDia> pool = poolPalavraDia,
]) {
  final contagem = {for (final grupo in GrupoPalavraDia.values) grupo: 0};
  for (final palavra in pool) {
    contagem[palavra.grupo] = contagem[palavra.grupo]! + 1;
  }
  return contagem;
}

/// Época fixa do sorteio: o dia 0 do ciclo 0. Datas anteriores
/// caem em ciclos negativos, com a mesma regra, sem repetir.
final DateTime epocaPalavraDia = DateTime.utc(2026, 1, 1);

/// Índice do dia (dias desde [epocaPalavraDia]) da data de
/// calendário dada. Só ano/mês/dia contam: hora e fuso de quem
/// chama não mudam a palavra do dia.
int indiceDiaPalavraDia(DateTime data) => DateTime.utc(
  data.year,
  data.month,
  data.day,
).difference(epocaPalavraDia).inDays;

/// PRNG próprio de 32 bits (xorshift32 com mistura da semente),
/// para o sorteio ser idêntico em qualquer aparelho e versão —
/// sem depender do `Random` da plataforma.
class Gerador32PalavraDia {
  Gerador32PalavraDia(int semente) : _estado = _estadoInicial(semente);

  int _estado;

  static const int _mascara = 0xFFFFFFFF;

  /// Mistura tipo splitmix32: sementes vizinhas (ciclos seguidos)
  /// geram sequências sem parentesco visível. Nunca devolve 0,
  /// que travaria o xorshift.
  static int _estadoInicial(int semente) {
    var z = (semente + 0x9E3779B9) & _mascara;
    z = ((z ^ (z >> 16)) * 0x21F0AAAD) & _mascara;
    z = ((z ^ (z >> 15)) * 0x735A2D97) & _mascara;
    z = (z ^ (z >> 15)) & _mascara;
    return z == 0 ? 0x9E3779B9 : z;
  }

  /// Próximo inteiro de 32 bits sem sinal (0 a 4294967295).
  int proximo() {
    var x = _estado;
    x ^= (x << 13) & _mascara;
    x ^= x >> 17;
    x ^= (x << 5) & _mascara;
    return _estado = x & _mascara;
  }

  /// Inteiro em `[0, limite)`, sem viés de módulo (rejeita a
  /// sobra do intervalo de 32 bits).
  int abaixoDe(int limite) {
    if (limite <= 0) {
      throw ArgumentError.value(limite, 'limite', 'deve ser positivo');
    }
    if (limite == 1) return 0;
    const total = 0x100000000;
    final teto = total - (total % limite);
    var sorteado = proximo();
    while (sorteado >= teto) {
      sorteado = proximo();
    }
    return sorteado % limite;
  }
}

const int _sementeBase = 0x50414C56; // 'PALV'

/// Índices do pool embaralhados para o ciclo (Fisher–Yates com o
/// PRNG de 32 bits semeado pelo ciclo), ainda sem o ajuste da
/// virada.
List<int> _indicesEmbaralhados(int ciclo, int tamanho) {
  final gerador = Gerador32PalavraDia(
    _sementeBase ^ ((ciclo & 0xFFFFFFFF) * 0x9E3779B9),
  );
  final indices = List<int>.generate(tamanho, (i) => i);
  for (var i = tamanho - 1; i > 0; i--) {
    final j = gerador.abaixoDe(i + 1);
    final troca = indices[i];
    indices[i] = indices[j];
    indices[j] = troca;
  }
  return indices;
}

void _validarPool(List<PalavraDia> pool) {
  if (pool.isEmpty) {
    throw ArgumentError.value(pool, 'pool', 'não pode ser vazio');
  }
  final chaves = <String>{};
  for (final palavra in pool) {
    if (!chaves.add(palavra.chave)) {
      throw ArgumentError.value(
        pool,
        'pool',
        'referência repetida: ${palavra.chave}',
      );
    }
  }
}

/// Ordem completa de um ciclo: permutação do pool, sem repetir
/// nenhuma palavra dentro do ciclo.
///
/// Virada sem repetir: se a primeira palavra do ciclo fosse a
/// mesma que fechou o ciclo anterior, as duas primeiras trocam
/// de lugar. Com 3 ou mais palavras a troca não mexe no fim do
/// ciclo, então o último dia de cada ciclo é conhecido sem
/// recursão e a garantia vale para qualquer ciclo, positivo ou
/// negativo. Pool de 2 mantém sempre a mesma ordem (é a única
/// forma de alternar sem repetir na virada); pool de 1 repete,
/// porque não há outra palavra.
List<PalavraDia> ordemDoCicloPalavraDia(
  int ciclo, {
  List<PalavraDia> pool = poolPalavraDia,
}) {
  _validarPool(pool);
  if (pool.length == 1) return [pool.single];
  if (pool.length == 2) return List<PalavraDia>.of(pool);
  final indices = _indicesEmbaralhados(ciclo, pool.length);
  final ultimoAnterior = _indicesEmbaralhados(ciclo - 1, pool.length).last;
  if (indices.first == ultimoAnterior) {
    final troca = indices[0];
    indices[0] = indices[1];
    indices[1] = troca;
  }
  return [for (final i in indices) pool[i]];
}

/// Divisão com piso (o `~/` trunca para zero e quebraria os
/// ciclos negativos).
int _divPiso(int dividendo, int divisor) =>
    (dividendo - (dividendo % divisor)) ~/ divisor;

/// Palavra do índice de dia dado (dias desde [epocaPalavraDia];
/// negativo para antes da época).
PalavraDia palavraNoIndiceDia(
  int indiceDia, {
  List<PalavraDia> pool = poolPalavraDia,
}) {
  _validarPool(pool);
  final ciclo = _divPiso(indiceDia, pool.length);
  final posicao = indiceDia - ciclo * pool.length;
  return ordemDoCicloPalavraDia(ciclo, pool: pool)[posicao];
}

/// Palavra do dia da data de calendário dada. Determinística:
/// mesma data, mesma palavra, em qualquer aparelho; dias
/// seguidos nunca repetem, nem na virada de ciclo.
PalavraDia palavraDoDia(
  DateTime data, {
  List<PalavraDia> pool = poolPalavraDia,
}) => palavraNoIndiceDia(indiceDiaPalavraDia(data), pool: pool);
