/// Orações e mistérios do terço em espanhol (2026-12-28).
///
/// Fórmulas tradicionais em espanhol, na forma consagrada pelo
/// uso (Padre nuestro, Ave María, Credo, Salve Regina etc.).
/// As demais foram traduzidas das fórmulas em português/latim
/// do app, sem copiar tradução editorial moderna protegida.
/// Chave: id da oração; mistérios pela chave do título latino.
library;

/// (título, texto) de cada oração em espanhol, pelo id.
const oracoesEspanhol = <String, (String, String)>{
  'sinal-da-cruz': (
    'Señal de la cruz',
    'En el nombre del Padre, y del Hijo, y del Espíritu Santo. Amén.',
  ),
  'pai-nosso': (
    'Padre nuestro',
    'Padre nuestro, que estás en el cielo, santificado sea tu Nombre; '
        'venga a nosotros tu reino; hágase tu voluntad en la tierra '
        'como en el cielo. Danos hoy nuestro pan de cada día; '
        'perdona nuestras ofensas, como también nosotros perdonamos '
        'a los que nos ofenden; no nos dejes caer en la tentación, '
        'y líbranos del mal. Amén.',
  ),
  'ave-maria': (
    'Ave María',
    'Dios te salve, María, llena eres de gracia; el Señor es contigo; '
        'bendita tú eres entre todas las mujeres, y bendito es el '
        'fruto de tu vientre, Jesús. Santa María, Madre de Dios, '
        'ruega por nosotros, pecadores, ahora y en la hora de '
        'nuestra muerte. Amén.',
  ),
  'gloria': (
    'Gloria',
    'Gloria al Padre, y al Hijo, y al Espíritu Santo. Como era en el '
        'principio, ahora y siempre, por los siglos de los siglos. Amén.',
  ),
  'credo': (
    'Credo',
    'Creo en Dios, Padre todopoderoso, Creador del cielo y de la '
        'tierra. Creo en Jesucristo, su único Hijo, nuestro Señor, '
        'que fue concebido por obra y gracia del Espíritu Santo, '
        'nació de santa María Virgen, padeció bajo el poder de '
        'Poncio Pilato, fue crucificado, muerto y sepultado, '
        'descendió a los infiernos, al tercer día resucitó de entre '
        'los muertos, subió a los cielos y está sentado a la derecha '
        'de Dios, Padre todopoderoso. Desde allí ha de venir a juzgar '
        'a vivos y muertos. Creo en el Espíritu Santo, la santa '
        'Iglesia católica, la comunión de los santos, el perdón de '
        'los pecados, la resurrección de la carne y la vida eterna. '
        'Amén.',
  ),
  'salve-rainha': (
    'Salve Regina',
    'Dios te salve, Reina y Madre de misericordia, vida, dulzura y '
        'esperanza nuestra; Dios te salve. A ti llamamos los '
        'desterrados hijos de Eva; a ti suspiramos, gimiendo y '
        'llorando en este valle de lágrimas. Ea, pues, Señora, '
        'abogada nuestra, vuelve a nosotros esos tus ojos '
        'misericordiosos, y después de este destierro muéstranos a '
        'Jesús, fruto bendito de tu vientre. ¡Oh clemente, oh piadosa, '
        'oh dulce Virgen María!\n\n'
        '℣. Ruega por nosotros, santa Madre de Dios.\n'
        '℟. Para que seamos dignos de alcanzar las promesas de '
        'nuestro Señor Jesucristo.',
  ),
  'anjo-de-deus': (
    'Ángel de Dios',
    'Ángel de Dios, que eres mi custodio, pues la piedad divina me '
        'ha encomendado a ti, ilumíname, guárdame, rígeme y '
        'gobiérname. Amén.',
  ),
  'vinde-espirito-santo': (
    'Ven, Espíritu Santo',
    'Ven, Espíritu Santo, llena los corazones de tus fieles y '
        'enciende en ellos el fuego de tu amor.\n\n'
        '℣. Envía tu Espíritu y todo será creado.\n'
        '℟. Y renovarás la faz de la tierra.\n\n'
        'Oremos. Oh Dios, que iluminaste los corazones de tus fieles '
        'con la luz del Espíritu Santo, concédenos sentir rectamente '
        'con el mismo Espíritu y gozar siempre de su consuelo. Por '
        'Cristo, nuestro Señor. Amén.',
  ),
  'alma-de-cristo': (
    'Alma de Cristo',
    'Alma de Cristo, santifícame. Cuerpo de Cristo, sálvame. Sangre '
        'de Cristo, embriágame. Agua del costado de Cristo, lávame. '
        'Pasión de Cristo, confórtame. Oh buen Jesús, óyeme. Dentro '
        'de tus llagas, escóndeme. No permitas que me aparte de ti. '
        'Del enemigo maligno, defiéndeme. En la hora de mi muerte, '
        'llámame. Y mándame ir a ti, para que con tus santos te alabe '
        'por los siglos de los siglos. Amén.',
  ),
  'lembrai-vos': (
    'Acordaos',
    'Acordaos, oh piadosísima Virgen María, que jamás se ha oído '
        'decir que ninguno de los que han acudido a vuestra '
        'protección, implorado vuestra asistencia y reclamado '
        'vuestro socorro, haya sido abandonado por vos. Animado yo, '
        'pues, con igual confianza, a vos, oh Virgen entre todas '
        'singular, como a Madre recurro; de vos me valgo y, gimiendo '
        'bajo el peso de mis pecados, me postro a vuestros pies. No '
        'despreciéis mis súplicas, oh Madre del Verbo, antes bien '
        'dignaos oírlas propicia y alcanzarme lo que os pido. Amén.',
  ),
  'ato-de-contricao': (
    'Acto de contrición',
    'Dios mío, porque eres infinitamente bueno y te amo con todo '
        'mi corazón, me pesa haberte ofendido y, con el auxilio de '
        'tu divina gracia, propongo firmemente enmendarme y nunca '
        'más volver a ofenderte. Pido y espero el perdón de mis '
        'culpas por tu infinita misericordia. Amén.',
  ),
  'oh-meu-jesus': (
    'Oh Jesús mío',
    'Oh Jesús mío, perdona nuestros pecados, líbranos del fuego del '
        'infierno, lleva al cielo a todas las almas y socorre '
        'especialmente a las más necesitadas de tu misericordia.',
  ),
  'imaculada': (
    'Inmaculada del Espíritu Santo',
    'Inmaculada del Espíritu Santo, por el poder que el Padre '
        'eterno te dio sobre los ángeles y arcángeles, envía filas '
        'de ángeles con su jefe, san Miguel Arcángel, para librarnos '
        'del maligno y sanarnos. Amén.',
  ),
  'providencia-santissima': (
    'Providencia Santísima',
    'Providencia Santísima del Eterno, omnipotente y '
        'misericordiosísimo Dios, que todo lo has provisto, proveerás '
        'para nuestro bien. Provee en todas nuestras necesidades; '
        'así lo creo, así lo espero. Hágase siempre tu santísima '
        'voluntad. Amén.',
  ),
  'angelus': (
    'Ángelus',
    'V. El ángel del Señor anunció a María.\n'
        'R. Y concibió por obra del Espíritu Santo.\n\n'
        'Dios te salve, María, llena eres de gracia; el Señor es '
        'contigo; bendita tú eres entre todas las mujeres, y bendito '
        'es el fruto de tu vientre, Jesús. Santa María, Madre de '
        'Dios, ruega por nosotros, pecadores, ahora y en la hora de '
        'nuestra muerte. Amén.\n\n'
        'V. He aquí la esclava del Señor.\n'
        'R. Hágase en mí según tu palabra.\n\n'
        'Dios te salve, María, llena eres de gracia; el Señor es '
        'contigo; bendita tú eres entre todas las mujeres, y bendito '
        'es el fruto de tu vientre, Jesús. Santa María, Madre de '
        'Dios, ruega por nosotros, pecadores, ahora y en la hora de '
        'nuestra muerte. Amén.\n\n'
        'V. Y el Verbo se hizo carne.\n'
        'R. Y habitó entre nosotros.\n\n'
        'Dios te salve, María, llena eres de gracia; el Señor es '
        'contigo; bendita tú eres entre todas las mujeres, y bendito '
        'es el fruto de tu vientre, Jesús. Santa María, Madre de '
        'Dios, ruega por nosotros, pecadores, ahora y en la hora de '
        'nuestra muerte. Amén.\n\n'
        'V. Ruega por nosotros, santa Madre de Dios.\n'
        'R. Para que seamos dignos de alcanzar las promesas de '
        'nuestro Señor Jesucristo.\n\n'
        'Oremos. Infunde, Señor, tu gracia en nuestros corazones, '
        'para que, conociendo por el anuncio del ángel la '
        'encarnación de Cristo, tu Hijo, lleguemos, por su pasión y '
        'cruz, a la gloria de la resurrección. Por Cristo, nuestro '
        'Señor. Amén.',
  ),
  'regina-caeli': (
    'Regina Caeli',
    'Reina del cielo, alégrate, aleluya.\n'
        'Porque el Señor, a quien mereciste llevar, aleluya.\n'
        'Resucitó, como había dicho, aleluya.\n'
        'Ruega a Dios por nosotros, aleluya.\n\n'
        'V. Gózate y alégrate, Virgen María, aleluya.\n'
        'R. Porque verdaderamente ha resucitado el Señor, aleluya.\n\n'
        'Oremos. Oh Dios, que te dignaste alegrar al mundo con la '
        'resurrección de tu Hijo, nuestro Señor Jesucristo, concédenos, '
        'por intercesión de la Virgen María, su Madre, alcanzar los '
        'gozos de la vida eterna. Por Cristo, nuestro Señor. Amén.',
  ),
  'oferecimento-do-dia': (
    'Ofrecimiento del día',
    'Oh Jesús, por medio del Corazón Inmaculado de María, te '
        'ofrezco las oraciones, obras, alegrías y sufrimientos de '
        'este día, en reparación de las ofensas y por todas las '
        'intenciones de tu Sagrado Corazón. Amén.',
  ),
  'hora-da-misericordia': (
    'Hora de la Misericordia',
    'Señor Jesús, en esta hora en que expiraste en la cruz por amor '
        'a nosotros, me uno a tu Pasión. Por tu dolorosa Pasión, ten '
        'misericordia de nosotros y del mundo entero. Jesús, en ti '
        'confío. Amén.',
  ),
  'exame-da-noite': (
    'Examen de la noche',
    'Dios mío, te agradezco este día y todos los beneficios '
        'recibidos. Ilumíname para conocer mis faltas.\n\n'
        'Reviso, en silencio, el día que pasó: los pensamientos, las '
        'palabras, las obras y las omisiones.\n\n'
        'Dios mío, porque eres infinitamente bueno y te amo con todo '
        'mi corazón, me pesa haberte ofendido y, con el auxilio de '
        'tu divina gracia, propongo firmemente enmendarme y nunca '
        'más volver a ofenderte. Pido y espero el perdón de mis '
        'culpas por tu infinita misericordia. Amén.\n\n'
        'María, Madre mía, guárdame esta noche. Ángel de Dios, mi '
        'custodio, rígeme, guárdame, gobiérname e ilumíname. Amén.',
  ),
  'sao-miguel-arcanjo': (
    'Oración a san Miguel Arcángel',
    'San Miguel Arcángel, defiéndenos en la lucha; sé nuestro '
        'amparo contra la perversidad y asechanzas del demonio. '
        'Reprímale Dios, pedimos suplicantes; y tú, Príncipe de la '
        'milicia celestial, con el poder que Dios te ha conferido, '
        'arroja al infierno a Satanás y a los demás espíritus '
        'malignos que vagan por el mundo para la perdición de las '
        'almas. Amén.',
  ),
  'a-vossa-protecao': (
    'Bajo tu amparo',
    'Bajo tu amparo nos acogemos, santa Madre de Dios; no '
        'desprecies las súplicas que te dirigimos en nuestras '
        'necesidades, antes bien líbranos siempre de todo peligro, '
        'oh Virgen gloriosa y bendita. Amén.',
  ),
  'magnificat': (
    'Magnificat',
    'Mi alma glorifica al Señor,\n'
        'y mi espíritu se alegra en Dios, mi Salvador,\n'
        'porque ha mirado la humildad de su esclava.\n'
        'Desde ahora me llamarán bienaventurada todas las '
        'generaciones,\n'
        'porque el Poderoso ha hecho obras grandes por mí,\n'
        'y su nombre es santo,\n'
        'y su misericordia llega de generación en generación a los '
        'que le temen.\n'
        'Ha hecho proezas con su brazo;\n'
        'dispersó a los soberbios de corazón.\n'
        'Derribó a los poderosos de sus tronos\n'
        'y ensalzó a los humildes.\n'
        'A los hambrientos colmó de bienes\n'
        'y a los ricos despidió vacíos.\n'
        'Acogió a Israel, su siervo,\n'
        'acordándose de su misericordia,\n'
        'como había prometido a nuestros padres,\n'
        'a Abraham y a su descendencia por siempre.',
  ),
  'benedictus': (
    'Benedictus — Cántico de Zacarías',
    'Bendito sea el Señor, Dios de Israel,\n'
        'porque ha visitado y redimido a su pueblo,\n'
        'y nos ha suscitado una fuerza de salvación\n'
        'en la casa de David, su siervo,\n'
        'como había anunciado por boca de sus santos profetas,\n'
        'desde los tiempos antiguos:\n'
        'salvación de nuestros enemigos\n'
        'y de la mano de todos los que nos odian;\n'
        'para hacer misericordia con nuestros padres\n'
        'y acordarse de su santa alianza,\n'
        'del juramento que hizo a Abraham, nuestro padre,\n'
        'de concedernos que, sin temor,\n'
        'libres de la mano de nuestros enemigos, le sirvamos\n'
        'en santidad y justicia delante de él,\n'
        'todos los días de nuestra vida.\n'
        'Y tú, niño, serás llamado profeta del Altísimo,\n'
        'porque irás delante del Señor a preparar sus caminos,\n'
        'para dar a su pueblo el conocimiento de la salvación,\n'
        'en el perdón de sus pecados,\n'
        'por las entrañas de misericordia de nuestro Dios,\n'
        'con las que nos visitó el Sol naciente de lo alto,\n'
        'para iluminar a los que están sentados en tinieblas y en '
        'sombra de muerte\n'
        'y dirigir nuestros pasos por el camino de la paz.',
  ),
  'nunc-dimittis': (
    'Nunc dimittis — Cántico de Simeón',
    'Ahora, Señor, deja a tu siervo partir en paz,\n'
        'según tu palabra,\n'
        'porque mis ojos han visto tu salvación,\n'
        'que has preparado ante todos los pueblos:\n'
        'luz para revelación de las naciones\n'
        'y gloria de tu pueblo Israel.',
  ),
  'adoro-te-devote': (
    'Adoro te devote',
    'Te adoro devotamente, Divinidad escondida,\n'
        'que bajo estas apariencias verdaderamente te ocultas;\n'
        'a ti mi corazón se somete por entero,\n'
        'porque, contemplándote, todo desfallece.\n\n'
        'La vista, el tacto y el gusto en ti se engañan,\n'
        'mas solo por el oído con seguridad se cree;\n'
        'creo todo lo que dijo el Hijo de Dios:\n'
        'nada es más verdadero que esta palabra de la Verdad.\n\n'
        'En la cruz estaba oculta solamente la Divinidad,\n'
        'pero aquí se oculta también la Humanidad;\n'
        'creyendo y confesando, sin embargo, una y otra,\n'
        'pido lo que pidió el ladrón arrepentido.\n\n'
        'No veo las llagas, como Tomás,\n'
        'pero te confieso, sin embargo, mi Dios;\n'
        'hazme creer siempre más en ti,\n'
        'en ti esperar y amarte.\n\n'
        'Oh memorial de la muerte del Señor,\n'
        'Pan vivo, que das vida al hombre,\n'
        'concede a mi alma vivir de ti\n'
        'y siempre saborearte con dulzura.\n\n'
        'Piadoso Pelícano, Jesús Señor,\n'
        'purifícame, impuro, con tu Sangre,\n'
        'de la cual una sola gota puede salvar\n'
        'al mundo entero de todo pecado.\n\n'
        'Jesús, a quien ahora veo velado,\n'
        'te pido que se realice lo que tanto deseo:\n'
        'que, viéndote con el rostro revelado,\n'
        'sea bienaventurado con la visión de tu gloria. Amén.',
  ),
  'tantum-ergo': (
    'Tantum ergo',
    'Adoremos, postrados, tan gran Sacramento,\n'
        'y la antigua figura ceda el lugar al nuevo rito;\n'
        'la fe supla lo que falta a los sentidos.\n\n'
        'Al Padre que engendra y al Hijo engendrado\n'
        'sean alabanza y júbilo,\n'
        'salvación, honor, poder y también bendición;\n'
        'y al que de ambos procede\n'
        'sea igual alabanza. Amén.',
  ),
  'veni-creator-spiritus': (
    'Veni Creator Spiritus — Ven, Espíritu Creador',
    'Ven, Espíritu Creador,\n'
        'visita las mentes de los tuyos,\n'
        'llena de la gracia de lo alto\n'
        'los corazones que creaste.\n\n'
        'Tú, que eres llamado Paráclito,\n'
        'don del Dios altísimo,\n'
        'fuente viva, fuego, caridad\n'
        'y unción espiritual.\n\n'
        'Tú, cuyo don es siete veces,\n'
        'dedo de la mano derecha del Padre,\n'
        'tú, promesa fiel del Padre,\n'
        'enriqueces los labios con la palabra.\n\n'
        'Enciende la luz en los sentidos,\n'
        'derrama el amor en los corazones,\n'
        'y la debilidad de nuestro cuerpo\n'
        'afirma con fuerza que no pasa.\n\n'
        'Aleja lejos al enemigo\n'
        'y danos pronto la paz;\n'
        'yendo tú delante como guía,\n'
        'evitemos todo mal.\n\n'
        'Concédenos que por ti conozcamos al Padre\n'
        'y conozcamos también al Hijo,\n'
        'y que en ti, Espíritu de ambos,\n'
        'creamos en todo tiempo.\n\n'
        'Gloria a Dios Padre,\n'
        'y al Hijo, que de entre los muertos\n'
        'resucitó, y al Paráclito,\n'
        'por los siglos de los siglos. Amén.',
  ),
  'te-deum': (
    'Te Deum — A ti, oh Dios, te alabamos',
    'A ti, oh Dios, te alabamos; a ti, Señor, te confesamos.\n'
        'A ti, Padre eterno, toda la tierra te venera.\n'
        'A ti todos los ángeles, a ti los cielos y todas las '
        'potestades,\n'
        'a ti los querubines y los serafines con voz incesante '
        'proclaman:\n'
        'Santo, Santo, Santo, Señor Dios de los ejércitos.\n'
        'Los cielos y la tierra están llenos de la majestad de tu '
        'gloria.\n'
        'A ti el glorioso coro de los apóstoles,\n'
        'a ti el laudable número de los profetas,\n'
        'a ti el ejército de los mártires, vestido de blanco, te '
        'alaba.\n'
        'A ti, por toda la tierra, la santa Iglesia te confiesa:\n'
        'Padre de inmensa majestad,\n'
        'tu venerable, verdadero y único Hijo,\n'
        'y también el Santo Espíritu Paráclito.\n'
        'Tú eres el Rey de la gloria, oh Cristo.\n'
        'Tú eres el Hijo eterno del Padre.\n'
        'Tú, para liberar al hombre, tomando su naturaleza,\n'
        'no rechazaste el seno de la Virgen.\n'
        'Tú, vencido el aguijón de la muerte,\n'
        'abriste a los creyentes el reino de los cielos.\n'
        'Estás sentado a la derecha de Dios, en la gloria del Padre.\n'
        'Creemos que has de venir como Juez.\n'
        'A ti, pues, suplicamos: socorre a tus siervos,\n'
        'que redimiste con tu preciosa Sangre.\n'
        'Haz que seamos contados con tus santos en la gloria eterna.\n'
        '℣. Salva a tu pueblo, Señor, y bendice tu heredad.\n'
        '℟. Y gobiérnalos y ensálzalos para siempre.\n'
        '℣. Día tras día te bendecimos.\n'
        '℟. Y alabamos tu nombre por los siglos, y por los siglos de '
        'los siglos.\n'
        '℣. Dígnate, Señor, en este día guardarnos sin pecado.\n'
        '℟. Ten piedad de nosotros, Señor, ten piedad de nosotros.\n'
        '℣. Sea tu misericordia, Señor, sobre nosotros,\n'
        'como en ti esperamos.\n'
        '℟. En ti, Señor, esperé: no seré confundido para siempre.',
  ),
};

/// Ó meu Jesus do terço, com o Abençoai Santo Padre, em espanhol.
const textoOhMeuJesusTercoEspanhol =
    'Oh Jesús mío, perdona nuestros pecados y líbranos del fuego del '
    'infierno, lleva al cielo a todas las almas y socorre '
    'especialmente a las más necesitadas de tu misericordia. Bendice '
    'al Santo Padre el Papa, a nuestro obispo y a todo el clero. '
    'Bendice y santifica a nuestras familias y danos la paz.';

/// (título, fruto, leitura, explicação) de cada mistério em
/// espanhol, pela chave do título latino.
const misteriosEspanhol = <String, (String, String, String, String)>{
  'Annuntiatio': (
    'La Anunciación del Ángel a María',
    'Humildad',
    'María dijo: «He aquí la esclava del Señor; hágase en mí según '
        'tu palabra». Y el ángel se retiró de ella.',
    'María escucha, cree y dice sí; Dios se hace hombre en su '
        'vientre. Rezamos para acoger la voluntad de Dios con humildad.',
  ),
  'Visitatio': (
    'La Visitación de María a Isabel',
    'Caridad',
    'Exclamó en alta voz: «Bendita tú entre las mujeres, y bendito '
        'el fruto de tu vientre. ¿Por qué se me concede que la madre '
        'de mi Señor venga a mí?»',
    'María lleva a Jesús a Isabel y sirve con alegría; Juan exulta '
        'en el vientre. Quien recibe a Cristo corre a compartirlo.',
  ),
  'Nativitas Domini': (
    'El Nacimiento de Jesús en Belén',
    'Pobreza de espíritu',
    'El ángel les dijo: «No temáis, porque os traigo una buena '
        'noticia de gran alegría, que será para todo el pueblo. Hoy '
        'os ha nacido, en la ciudad de David, un Salvador, que es '
        'Cristo el Señor».',
    'Jesús nace pobre en Belén, anunciado primero a los pastores. '
        'Dios se hace pequeño para estar cerca de nosotros.',
  ),
  'Praesentatio': (
    'La Presentación de Jesús en el Templo',
    'Obediencia',
    '«Ahora, Señor, dejas a tu siervo partir en paz, según tu '
        'palabra; porque mis ojos han visto tu salvación».',
    'María y José ofrecen a Jesús en el Templo; Simeón reconoce en '
        'él la salvación. Toda la vida es ofrenda a Dios.',
  ),
  'Inventio in Templo': (
    'La Pérdida y el Hallazgo de Jesús en el Templo',
    'Buscar a Jesús',
    'Él les dijo: «¿Por qué me buscabais? ¿No sabíais que debo '
        'estar en la casa de mi Padre?»',
    'Jesús es hallado en el Templo, ocupado en las cosas del Padre. '
        'Aprendemos a buscarlo donde él se deja encontrar.',
  ),
  'Baptismus Domini': (
    'El Bautismo de Jesús en el Jordán',
    'Hijos en el Hijo',
    'Una voz del cielo dijo: «Este es mi Hijo amado, en quien me '
        'complazco».',
    'El Padre revela a Jesús como Hijo amado y el Espíritu desciende '
        'sobre él. En el Bautismo también somos hijos en el Hijo.',
  ),
  'Nuptiae in Cana': (
    'Las Bodas de Caná',
    'Confianza en María',
    'Su madre dijo a los sirvientes: «Haced lo que él os diga».',
    'A petición de María, Jesús transforma el agua en vino y '
        'manifiesta su gloria. Hacemos todo lo que él nos diga.',
  ),
  'Proclamatio Regni': (
    'El Anuncio del Reino de Dios',
    'Conversión',
    'Después de que Juan fue arrestado, Jesús fue a Galilea, '
        'predicando el Evangelio del Reino de Dios, y diciendo: «El '
        'tiempo se ha cumplido y el Reino de Dios está cerca. '
        'Arrepentíos y creed en el Evangelio».',
    'Jesús anuncia el Reino y llama a la conversión y a la fe en el '
        'Evangelio. El Reino comienza cuando el corazón cambia.',
  ),
  'Transfiguratio': (
    'La Transfiguración de Jesús',
    'Deseo de santidad',
    'Una voz salió de la nube, diciendo: «Este es mi Hijo amado. '
        'Escuchadle».',
    'En el monte, Jesús resplandece y el Padre manda escucharlo. La '
        'gloria entrevista sostiene el camino de la cruz.',
  ),
  'Institutio Eucharistiae': (
    'La Institución de la Eucaristía',
    'Amor eucarístico',
    'Tomó el pan y, dando gracias, lo partió y se lo dio, diciendo: '
        '«Esto es mi cuerpo, que se entrega por vosotros. Haced esto '
        'en memoria mía».',
    'En la Última Cena, Jesús da su Cuerpo y manda hacer esto en su '
        'memoria. Es el corazón de la Misa.',
  ),
  'Agonia in Horto': (
    'La Agonía de Jesús en el Huerto',
    'Contrición',
    'Diciendo: «Padre, si quieres, aparta de mí este cáliz. Sin '
        'embargo, no se haga mi voluntad, sino la tuya».',
    'En el Huerto, Jesús acepta el cáliz por amor, en agonía y '
        'oración. Con él aprendemos a decir: hágase tu voluntad.',
  ),
  'Flagellatio': (
    'La Flagelación de Jesús',
    'Mortificación',
    'Entonces Pilato tomó a Jesús y lo azotó.',
    'Jesús es azotado inocente, cargando nuestras heridas. Su dolor '
        'nos enseña a mortificar el pecado.',
  ),
  'Coronatio spinarum': (
    'La Coronación de Espinas',
    'Humildad',
    'Trenzaron una corona de espinas y se la pusieron en la cabeza, '
        'y una caña en su mano derecha; y, arrodillándose ante él, '
        'se burlaban de él, diciendo: «¡Salve, Rey de los judíos!»',
    'Burlado como rey con corona de espinas, Jesús reina por la '
        'humildad. Su Reino no es de orgullo, sino de amor.',
  ),
  'Baiulatio Crucis': (
    'Jesús carga la cruz',
    'Paciencia',
    'Salió, cargando su cruz, hacia el lugar llamado «Lugar de la '
        'Calavera», que en hebreo se llama «Gólgota».',
    'Jesús carga la cruz hasta el Calvario por nosotros. Quien lo '
        'sigue aprende a cargar la propia cruz con paciencia.',
  ),
  'Crucifixio': (
    'La Crucifixión y Muerte de Jesús',
    'Amor hasta el fin',
    'Jesús, clamando en alta voz, dijo: «Padre, en tus manos '
        'entrego mi espíritu». Dicho esto, expiró.',
    'En la cruz, Jesús entrega el espíritu al Padre y muere por '
        'amor. De su costado abierto nace la Iglesia.',
  ),
  'Resurrectio': (
    'La Resurrección de Jesús',
    'Fe viva',
    'No está aquí, ha resucitado. Acordaos de lo que os dijo cuando '
        'aún estaba en Galilea.',
    'El sepulcro está vacío: Jesús resucitó y venció a la muerte. '
        'Nuestra fe no es vana; vivimos en la esperanza.',
  ),
  'Ascensio': (
    'La Ascensión de Jesús al cielo',
    'Esperanza del cielo',
    'Dicho esto, mientras ellos miraban, fue elevado, y una nube lo '
        'ocultó a sus ojos.',
    'Jesús sube al cielo y promete el Espíritu; seremos sus '
        'testigos. El cielo es nuestra patria.',
  ),
  'Descensus Spiritus Sancti': (
    'La Venida del Espíritu Santo',
    'Dones del Espíritu',
    'Todos quedaron llenos del Espíritu Santo y comenzaron a hablar '
        'en otras lenguas, según el Espíritu les concedía hablar.',
    'El Espíritu Santo desciende sobre María y los apóstoles y nace '
        'la Iglesia misionera. Pedimos sus dones.',
  ),
  'Assumptio Mariae': (
    'La Asunción de María al cielo',
    'Buena muerte',
    'Se vio una gran señal en el cielo: una mujer vestida del sol, '
        'con la luna bajo sus pies y sobre la cabeza una corona de '
        'doce estrellas.',
    'María es elevada al cielo en cuerpo y alma, primera en recoger '
        'el fruto de la Resurrección. Ella nos espera junto a Dios.',
  ),
  'Coronatio Mariae': (
    'La Coronación de María como Reina',
    'Confianza en María',
    'Se vio una gran señal en el cielo: una mujer vestida del sol, '
        'con la luna bajo sus pies y sobre la cabeza una corona de '
        'doce estrellas.',
    'María es coronada Reina del cielo y de la tierra, Madre que '
        'intercede por nosotros. Le confiamos nuestra vida.',
  ),
};

/// Título e dias de cada conjunto de mistérios em espanhol,
/// pela chave do conjunto (gozosos, luminosos...).
const conjuntosEspanhol = <String, (String, String)>{
  'gozosos': ('Misterios gozosos', 'Lunes y sábado'),
  'luminosos': ('Misterios luminosos', 'Jueves'),
  'dolorosos': ('Misterios dolorosos', 'Martes y viernes'),
  'gloriosos': ('Misterios gloriosos', 'Miércoles y domingo'),
};
