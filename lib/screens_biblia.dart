part of 'screens.dart';

// ---------------------------------------------------------------------------
// Bíblia com ferramentas: tocar num versículo abre marcar com cores,
// sublinhar, favoritar, escrever nota, copiar e partilhar a citação.
// Busca, marcações, favoritos, notas e histórico, tudo paginado e salvo
// no aparelho. Sem letrinha explicativa: títulos e ações.
// ---------------------------------------------------------------------------

Color corDaMarcacao(CorMarcacao cor) => switch (cor) {
  CorMarcacao.dourado => ShemaColors.dourado,
  CorMarcacao.tijolo => ShemaColors.tijolo,
  CorMarcacao.oliva => ShemaColors.oliva,
  CorMarcacao.azul => ShemaColors.azul,
  CorMarcacao.vinho => ShemaColors.vinho,
};

/// Título pintado à mão, parte do desenho do fundo
/// (Cainã, 2026-12-27): lettering gerada em pincel grosso,
/// caligrafia cursiva com textura de tinta impasto,
/// recortada com fundo transparente e assentada direto na
/// textura — sem fonte, sem card, sem selo atrás. Amostra
/// Cobertura completa (2026-12-27): 73 livros, Bíblia,
/// testamentos, categorias, Capítulo e algarismos, mais
/// os títulos fixos auxiliares. Só título dinâmico
/// (referência, santo, liturgia do dia) usa fonte.
/// Regra da produção em massa (Cainã, 2026-12-27): cada
/// livro inteiro na MESMA cor do card dele — capítulos com
/// imagem própria do acontecimento, sempre na mesma paleta
/// do livro (claro bege/marrom ou escuro azul/amarelo),
/// pincelada grossa marcada, nível de detalhe do Conteúdo.
// Livros de card escuro (azul/amarelo); os demais são
// claros (bege/marrom). O livro inteiro segue a cor do
// card, capítulos e arte de compartilhar inclusive.
/// Todos os capítulos claros, título pintado intacto, cada
/// um sobre o seu fundo HQ próprio 1024x3072
/// (assets/fundo_capitulos/, ver assetFundoCapitulo): sai a
/// pintura comprida procedural borrada dos livros de página
/// inteira e a textura compartilhada dos demais.

/// Amostra aprovada para conferência (Cainã, 2026-12-27):
/// capítulos cuja arte já nasce página inteira — cena no
/// topo dissolvendo na própria textura impasto e título
/// (livro + Capítulo N) DESENHADO na pintura, na mesma
/// tinta, sem fonte nem lettering aplicada por cima.
/// Nestes, o código não desenha título nenhum. Os demais
/// capítulos entram neste formato só depois da aprovação
/// da amostra, por partes.
const capitulosTituloNaArte = {
  '1CH-1',
  '1CH-10',
  '1CH-11',
  '1CH-12',
  '1CH-13',
  '1CH-14',
  '1CH-15',
  '1CH-16',
  '1CH-17',
  '1CH-18',
  '1CH-19',
  '1CH-2',
  '1CH-20',
  '1CH-21',
  '1CH-22',
  '1CH-23',
  '1CH-24',
  '1CH-25',
  '1CH-26',
  '1CH-27',
  '1CH-28',
  '1CH-29',
  '1CH-3',
  '1CH-4',
  '1CH-5',
  '1CH-6',
  '1CH-7',
  '1CH-8',
  '1CH-9',
  '1CO-1',
  '1CO-10',
  '1CO-11',
  '1CO-12',
  '1CO-13',
  '1CO-14',
  '1CO-15',
  '1CO-16',
  '1CO-2',
  '1CO-3',
  '1CO-4',
  '1CO-5',
  '1CO-6',
  '1CO-7',
  '1CO-8',
  '1CO-9',
  '1JN-1',
  '1JN-2',
  '1JN-3',
  '1JN-4',
  '1JN-5',
  '1KI-1',
  '1KI-10',
  '1KI-11',
  '1KI-12',
  '1KI-13',
  '1KI-14',
  '1KI-15',
  '1KI-16',
  '1KI-17',
  '1KI-18',
  '1KI-19',
  '1KI-2',
  '1KI-20',
  '1KI-21',
  '1KI-22',
  '1KI-3',
  '1KI-4',
  '1KI-5',
  '1KI-6',
  '1KI-7',
  '1KI-8',
  '1KI-9',
  '1MA-1',
  '1MA-10',
  '1MA-11',
  '1MA-12',
  '1MA-13',
  '1MA-14',
  '1MA-15',
  '1MA-16',
  '1MA-2',
  '1MA-3',
  '1MA-4',
  '1MA-5',
  '1MA-6',
  '1MA-7',
  '1MA-8',
  '1MA-9',
  '1PE-1',
  '1PE-2',
  '1PE-3',
  '1PE-4',
  '1PE-5',
  '1SA-1',
  '1SA-10',
  '1SA-11',
  '1SA-12',
  '1SA-13',
  '1SA-14',
  '1SA-15',
  '1SA-16',
  '1SA-17',
  '1SA-18',
  '1SA-19',
  '1SA-2',
  '1SA-20',
  '1SA-21',
  '1SA-22',
  '1SA-23',
  '1SA-24',
  '1SA-25',
  '1SA-26',
  '1SA-27',
  '1SA-28',
  '1SA-29',
  '1SA-3',
  '1SA-30',
  '1SA-31',
  '1SA-4',
  '1SA-5',
  '1SA-6',
  '1SA-7',
  '1SA-8',
  '1SA-9',
  '1TH-1',
  '1TH-2',
  '1TH-3',
  '1TH-4',
  '1TH-5',
  '1TI-1',
  '1TI-2',
  '1TI-3',
  '1TI-4',
  '1TI-5',
  '1TI-6',
  '2CH-1',
  '2CH-10',
  '2CH-11',
  '2CH-12',
  '2CH-13',
  '2CH-14',
  '2CH-15',
  '2CH-16',
  '2CH-17',
  '2CH-18',
  '2CH-19',
  '2CH-2',
  '2CH-20',
  '2CH-21',
  '2CH-22',
  '2CH-23',
  '2CH-24',
  '2CH-25',
  '2CH-26',
  '2CH-27',
  '2CH-28',
  '2CH-29',
  '2CH-3',
  '2CH-30',
  '2CH-31',
  '2CH-32',
  '2CH-33',
  '2CH-34',
  '2CH-35',
  '2CH-36',
  '2CH-4',
  '2CH-5',
  '2CH-6',
  '2CH-7',
  '2CH-8',
  '2CH-9',
  '2CO-1',
  '2CO-10',
  '2CO-11',
  '2CO-12',
  '2CO-13',
  '2CO-2',
  '2CO-3',
  '2CO-4',
  '2CO-5',
  '2CO-6',
  '2CO-7',
  '2CO-8',
  '2CO-9',
  '2JN-1',
  '2KI-1',
  '2KI-10',
  '2KI-11',
  '2KI-12',
  '2KI-13',
  '2KI-14',
  '2KI-15',
  '2KI-16',
  '2KI-17',
  '2KI-18',
  '2KI-19',
  '2KI-2',
  '2KI-20',
  '2KI-21',
  '2KI-22',
  '2KI-23',
  '2KI-24',
  '2KI-25',
  '2KI-3',
  '2KI-4',
  '2KI-5',
  '2KI-6',
  '2KI-7',
  '2KI-8',
  '2KI-9',
  '2MA-1',
  '2MA-10',
  '2MA-11',
  '2MA-12',
  '2MA-13',
  '2MA-14',
  '2MA-15',
  '2MA-2',
  '2MA-3',
  '2MA-4',
  '2MA-5',
  '2MA-6',
  '2MA-7',
  '2MA-8',
  '2MA-9',
  '2PE-1',
  '2PE-2',
  '2PE-3',
  '2SA-1',
  '2SA-10',
  '2SA-11',
  '2SA-12',
  '2SA-13',
  '2SA-14',
  '2SA-15',
  '2SA-16',
  '2SA-17',
  '2SA-18',
  '2SA-19',
  '2SA-2',
  '2SA-20',
  '2SA-21',
  '2SA-22',
  '2SA-23',
  '2SA-24',
  '2SA-3',
  '2SA-4',
  '2SA-5',
  '2SA-6',
  '2SA-7',
  '2SA-8',
  '2SA-9',
  '2TH-1',
  '2TH-2',
  '2TH-3',
  '2TI-1',
  '2TI-2',
  '2TI-3',
  '2TI-4',
  '3JN-1',
  'ACT-1',
  'ACT-10',
  'ACT-11',
  'ACT-12',
  'ACT-13',
  'ACT-14',
  'ACT-15',
  'ACT-16',
  'ACT-17',
  'ACT-18',
  'ACT-19',
  'ACT-2',
  'ACT-20',
  'ACT-21',
  'ACT-22',
  'ACT-23',
  'ACT-24',
  'ACT-25',
  'ACT-26',
  'ACT-27',
  'ACT-28',
  'ACT-3',
  'ACT-4',
  'ACT-5',
  'ACT-6',
  'ACT-7',
  'ACT-8',
  'ACT-9',
  'AMO-1',
  'AMO-2',
  'AMO-3',
  'AMO-4',
  'AMO-5',
  'AMO-6',
  'AMO-7',
  'AMO-8',
  'AMO-9',
  'BAR-1',
  'BAR-2',
  'BAR-3',
  'BAR-4',
  'BAR-5',
  'BAR-6',
  'COL-1',
  'COL-2',
  'COL-3',
  'COL-4',
  'DAG-1',
  'DAG-10',
  'DAG-11',
  'DAG-12',
  'DAG-13',
  'DAG-14',
  'DAG-2',
  'DAG-3',
  'DAG-4',
  'DAG-5',
  'DAG-6',
  'DAG-7',
  'DAG-8',
  'DAG-9',
  'DEU-1',
  'DEU-10',
  'DEU-11',
  'DEU-12',
  'DEU-13',
  'DEU-14',
  'DEU-15',
  'DEU-16',
  'DEU-17',
  'DEU-18',
  'DEU-19',
  'DEU-2',
  'DEU-20',
  'DEU-21',
  'DEU-22',
  'DEU-23',
  'DEU-24',
  'DEU-25',
  'DEU-26',
  'DEU-27',
  'DEU-28',
  'DEU-29',
  'DEU-3',
  'DEU-30',
  'DEU-31',
  'DEU-32',
  'DEU-33',
  'DEU-34',
  'DEU-4',
  'DEU-5',
  'DEU-6',
  'DEU-7',
  'DEU-8',
  'DEU-9',
  'ECC-1',
  'ECC-10',
  'ECC-11',
  'ECC-12',
  'ECC-2',
  'ECC-3',
  'ECC-4',
  'ECC-5',
  'ECC-6',
  'ECC-7',
  'ECC-8',
  'ECC-9',
  'EPH-1',
  'EPH-2',
  'EPH-3',
  'EPH-4',
  'EPH-5',
  'EPH-6',
  'ESG-1',
  'ESG-10',
  'ESG-2',
  'ESG-3',
  'ESG-4',
  'ESG-5',
  'ESG-6',
  'ESG-7',
  'ESG-8',
  'ESG-9',
  'EXO-1',
  'EXO-10',
  'EXO-11',
  'EXO-12',
  'EXO-13',
  'EXO-14',
  'EXO-15',
  'EXO-16',
  'EXO-17',
  'EXO-18',
  'EXO-19',
  'EXO-2',
  'EXO-20',
  'EXO-21',
  'EXO-22',
  'EXO-23',
  'EXO-24',
  'EXO-25',
  'EXO-26',
  'EXO-27',
  'EXO-28',
  'EXO-29',
  'EXO-3',
  'EXO-30',
  'EXO-31',
  'EXO-32',
  'EXO-33',
  'EXO-34',
  'EXO-35',
  'EXO-36',
  'EXO-37',
  'EXO-38',
  'EXO-39',
  'EXO-4',
  'EXO-40',
  'EXO-5',
  'EXO-6',
  'EXO-7',
  'EXO-8',
  'EXO-9',
  'EZK-1',
  'EZK-10',
  'EZK-11',
  'EZK-12',
  'EZK-13',
  'EZK-14',
  'EZK-15',
  'EZK-16',
  'EZK-17',
  'EZK-18',
  'EZK-19',
  'EZK-2',
  'EZK-20',
  'EZK-21',
  'EZK-22',
  'EZK-23',
  'EZK-24',
  'EZK-25',
  'EZK-26',
  'EZK-27',
  'EZK-28',
  'EZK-29',
  'EZK-3',
  'EZK-30',
  'EZK-31',
  'EZK-32',
  'EZK-33',
  'EZK-34',
  'EZK-35',
  'EZK-36',
  'EZK-37',
  'EZK-38',
  'EZK-39',
  'EZK-4',
  'EZK-40',
  'EZK-41',
  'EZK-42',
  'EZK-43',
  'EZK-44',
  'EZK-45',
  'EZK-46',
  'EZK-47',
  'EZK-48',
  'EZK-5',
  'EZK-6',
  'EZK-7',
  'EZK-8',
  'EZK-9',
  'EZR-1',
  'EZR-10',
  'EZR-2',
  'EZR-3',
  'EZR-4',
  'EZR-5',
  'EZR-6',
  'EZR-7',
  'EZR-8',
  'EZR-9',
  'GAL-1',
  'GAL-2',
  'GAL-3',
  'GAL-4',
  'GAL-5',
  'GAL-6',
  'GEN-1',
  'GEN-10',
  'GEN-11',
  'GEN-12',
  'GEN-13',
  'GEN-14',
  'GEN-15',
  'GEN-16',
  'GEN-17',
  'GEN-18',
  'GEN-19',
  'GEN-2',
  'GEN-20',
  'GEN-21',
  'GEN-22',
  'GEN-23',
  'GEN-24',
  'GEN-25',
  'GEN-26',
  'GEN-27',
  'GEN-28',
  'GEN-29',
  'GEN-3',
  'GEN-30',
  'GEN-31',
  'GEN-32',
  'GEN-33',
  'GEN-34',
  'GEN-35',
  'GEN-36',
  'GEN-37',
  'GEN-38',
  'GEN-39',
  'GEN-4',
  'GEN-40',
  'GEN-41',
  'GEN-42',
  'GEN-43',
  'GEN-44',
  'GEN-45',
  'GEN-46',
  'GEN-47',
  'GEN-48',
  'GEN-49',
  'GEN-5',
  'GEN-50',
  'GEN-6',
  'GEN-7',
  'GEN-8',
  'GEN-9',
  'HAB-1',
  'HAB-2',
  'HAB-3',
  'HAG-1',
  'HAG-2',
  'HEB-1',
  'HEB-10',
  'HEB-11',
  'HEB-12',
  'HEB-13',
  'HEB-2',
  'HEB-3',
  'HEB-4',
  'HEB-5',
  'HEB-6',
  'HEB-7',
  'HEB-8',
  'HEB-9',
  'HOS-1',
  'HOS-10',
  'HOS-11',
  'HOS-12',
  'HOS-13',
  'HOS-14',
  'HOS-2',
  'HOS-3',
  'HOS-4',
  'HOS-5',
  'HOS-6',
  'HOS-7',
  'HOS-8',
  'HOS-9',
  'ISA-1',
  'ISA-10',
  'ISA-11',
  'ISA-12',
  'ISA-13',
  'ISA-14',
  'ISA-15',
  'ISA-16',
  'ISA-17',
  'ISA-18',
  'ISA-19',
  'ISA-2',
  'ISA-20',
  'ISA-21',
  'ISA-22',
  'ISA-23',
  'ISA-24',
  'ISA-25',
  'ISA-26',
  'ISA-27',
  'ISA-28',
  'ISA-29',
  'ISA-3',
  'ISA-30',
  'ISA-31',
  'ISA-32',
  'ISA-33',
  'ISA-34',
  'ISA-35',
  'ISA-36',
  'ISA-37',
  'ISA-38',
  'ISA-39',
  'ISA-4',
  'ISA-40',
  'ISA-41',
  'ISA-42',
  'ISA-43',
  'ISA-44',
  'ISA-45',
  'ISA-46',
  'ISA-47',
  'ISA-48',
  'ISA-49',
  'ISA-5',
  'ISA-50',
  'ISA-51',
  'ISA-52',
  'ISA-53',
  'ISA-54',
  'ISA-55',
  'ISA-56',
  'ISA-57',
  'ISA-58',
  'ISA-59',
  'ISA-6',
  'ISA-60',
  'ISA-61',
  'ISA-62',
  'ISA-63',
  'ISA-64',
  'ISA-65',
  'ISA-66',
  'ISA-7',
  'ISA-8',
  'ISA-9',
  'JAS-1',
  'JAS-2',
  'JAS-3',
  'JAS-4',
  'JAS-5',
  'JDG-1',
  'JDG-10',
  'JDG-11',
  'JDG-12',
  'JDG-13',
  'JDG-14',
  'JDG-15',
  'JDG-16',
  'JDG-17',
  'JDG-18',
  'JDG-19',
  'JDG-2',
  'JDG-20',
  'JDG-21',
  'JDG-3',
  'JDG-4',
  'JDG-5',
  'JDG-6',
  'JDG-7',
  'JDG-8',
  'JDG-9',
  'JDT-1',
  'JDT-10',
  'JDT-11',
  'JDT-12',
  'JDT-13',
  'JDT-14',
  'JDT-15',
  'JDT-16',
  'JDT-2',
  'JDT-3',
  'JDT-4',
  'JDT-5',
  'JDT-6',
  'JDT-7',
  'JDT-8',
  'JDT-9',
  'JER-1',
  'JER-10',
  'JER-11',
  'JER-12',
  'JER-13',
  'JER-14',
  'JER-15',
  'JER-16',
  'JER-17',
  'JER-18',
  'JER-19',
  'JER-2',
  'JER-20',
  'JER-21',
  'JER-22',
  'JER-23',
  'JER-24',
  'JER-25',
  'JER-26',
  'JER-27',
  'JER-28',
  'JER-29',
  'JER-3',
  'JER-30',
  'JER-31',
  'JER-32',
  'JER-33',
  'JER-34',
  'JER-35',
  'JER-36',
  'JER-37',
  'JER-38',
  'JER-39',
  'JER-4',
  'JER-40',
  'JER-41',
  'JER-42',
  'JER-43',
  'JER-44',
  'JER-45',
  'JER-46',
  'JER-47',
  'JER-48',
  'JER-49',
  'JER-5',
  'JER-50',
  'JER-51',
  'JER-52',
  'JER-6',
  'JER-7',
  'JER-8',
  'JER-9',
  'JHN-1',
  'JHN-10',
  'JHN-11',
  'JHN-12',
  'JHN-13',
  'JHN-14',
  'JHN-15',
  'JHN-16',
  'JHN-17',
  'JHN-18',
  'JHN-19',
  'JHN-2',
  'JHN-20',
  'JHN-21',
  'JHN-3',
  'JHN-4',
  'JHN-5',
  'JHN-6',
  'JHN-7',
  'JHN-8',
  'JHN-9',
  'JOB-1',
  'JOB-10',
  'JOB-11',
  'JOB-12',
  'JOB-13',
  'JOB-14',
  'JOB-15',
  'JOB-16',
  'JOB-17',
  'JOB-18',
  'JOB-19',
  'JOB-2',
  'JOB-20',
  'JOB-21',
  'JOB-22',
  'JOB-23',
  'JOB-24',
  'JOB-25',
  'JOB-26',
  'JOB-27',
  'JOB-28',
  'JOB-29',
  'JOB-3',
  'JOB-30',
  'JOB-31',
  'JOB-32',
  'JOB-33',
  'JOB-34',
  'JOB-35',
  'JOB-36',
  'JOB-37',
  'JOB-38',
  'JOB-39',
  'JOB-4',
  'JOB-40',
  'JOB-41',
  'JOB-42',
  'JOB-5',
  'JOB-6',
  'JOB-7',
  'JOB-8',
  'JOB-9',
  'JOL-1',
  'JOL-2',
  'JOL-3',
  'JON-1',
  'JON-2',
  'JON-3',
  'JON-4',
  'JOS-1',
  'JOS-10',
  'JOS-11',
  'JOS-12',
  'JOS-13',
  'JOS-14',
  'JOS-15',
  'JOS-16',
  'JOS-17',
  'JOS-18',
  'JOS-19',
  'JOS-2',
  'JOS-20',
  'JOS-21',
  'JOS-22',
  'JOS-23',
  'JOS-24',
  'JOS-3',
  'JOS-4',
  'JOS-5',
  'JOS-6',
  'JOS-7',
  'JOS-8',
  'JOS-9',
  'JUD-1',
  'LAM-1',
  'LAM-2',
  'LAM-3',
  'LAM-4',
  'LAM-5',
  'LEV-1',
  'LEV-10',
  'LEV-11',
  'LEV-12',
  'LEV-13',
  'LEV-14',
  'LEV-15',
  'LEV-16',
  'LEV-17',
  'LEV-18',
  'LEV-19',
  'LEV-2',
  'LEV-20',
  'LEV-21',
  'LEV-22',
  'LEV-23',
  'LEV-24',
  'LEV-25',
  'LEV-26',
  'LEV-27',
  'LEV-3',
  'LEV-4',
  'LEV-5',
  'LEV-6',
  'LEV-7',
  'LEV-8',
  'LEV-9',
  'LUK-1',
  'LUK-10',
  'LUK-11',
  'LUK-12',
  'LUK-13',
  'LUK-14',
  'LUK-15',
  'LUK-16',
  'LUK-17',
  'LUK-18',
  'LUK-19',
  'LUK-2',
  'LUK-20',
  'LUK-21',
  'LUK-22',
  'LUK-23',
  'LUK-24',
  'LUK-3',
  'LUK-4',
  'LUK-5',
  'LUK-6',
  'LUK-7',
  'LUK-8',
  'LUK-9',
  'MAL-1',
  'MAL-2',
  'MAL-3',
  'MAL-4',
  'MAT-1',
  'MAT-10',
  'MAT-11',
  'MAT-12',
  'MAT-13',
  'MAT-14',
  'MAT-15',
  'MAT-16',
  'MAT-17',
  'MAT-18',
  'MAT-19',
  'MAT-2',
  'MAT-20',
  'MAT-21',
  'MAT-22',
  'MAT-23',
  'MAT-24',
  'MAT-25',
  'MAT-26',
  'MAT-27',
  'MAT-28',
  'MAT-3',
  'MAT-4',
  'MAT-5',
  'MAT-6',
  'MAT-7',
  'MAT-8',
  'MAT-9',
  'MIC-1',
  'MIC-2',
  'MIC-3',
  'MIC-4',
  'MIC-5',
  'MIC-6',
  'MIC-7',
  'MRK-1',
  'MRK-10',
  'MRK-11',
  'MRK-12',
  'MRK-13',
  'MRK-14',
  'MRK-15',
  'MRK-16',
  'MRK-2',
  'MRK-3',
  'MRK-4',
  'MRK-5',
  'MRK-6',
  'MRK-7',
  'MRK-8',
  'MRK-9',
  'NAM-1',
  'NAM-2',
  'NAM-3',
  'NEH-1',
  'NEH-10',
  'NEH-11',
  'NEH-12',
  'NEH-13',
  'NEH-2',
  'NEH-3',
  'NEH-4',
  'NEH-5',
  'NEH-6',
  'NEH-7',
  'NEH-8',
  'NEH-9',
  'NUM-1',
  'NUM-10',
  'NUM-11',
  'NUM-12',
  'NUM-13',
  'NUM-14',
  'NUM-15',
  'NUM-16',
  'NUM-17',
  'NUM-18',
  'NUM-19',
  'NUM-2',
  'NUM-20',
  'NUM-21',
  'NUM-22',
  'NUM-23',
  'NUM-24',
  'NUM-25',
  'NUM-26',
  'NUM-27',
  'NUM-28',
  'NUM-29',
  'NUM-3',
  'NUM-30',
  'NUM-31',
  'NUM-32',
  'NUM-33',
  'NUM-34',
  'NUM-35',
  'NUM-36',
  'NUM-4',
  'NUM-5',
  'NUM-6',
  'NUM-7',
  'NUM-8',
  'NUM-9',
  'OBA-1',
  'PHM-1',
  'PHP-1',
  'PHP-2',
  'PHP-3',
  'PHP-4',
  'PRO-1',
  'PRO-10',
  'PRO-11',
  'PRO-12',
  'PRO-13',
  'PRO-14',
  'PRO-15',
  'PRO-16',
  'PRO-17',
  'PRO-18',
  'PRO-19',
  'PRO-2',
  'PRO-20',
  'PRO-21',
  'PRO-22',
  'PRO-23',
  'PRO-24',
  'PRO-25',
  'PRO-26',
  'PRO-27',
  'PRO-28',
  'PRO-29',
  'PRO-3',
  'PRO-30',
  'PRO-31',
  'PRO-4',
  'PRO-5',
  'PRO-6',
  'PRO-7',
  'PRO-8',
  'PRO-9',
  'PSA-1',
  'PSA-10',
  'PSA-100',
  'PSA-101',
  'PSA-102',
  'PSA-103',
  'PSA-104',
  'PSA-105',
  'PSA-106',
  'PSA-107',
  'PSA-108',
  'PSA-109',
  'PSA-11',
  'PSA-110',
  'PSA-111',
  'PSA-112',
  'PSA-113',
  'PSA-114',
  'PSA-115',
  'PSA-116',
  'PSA-117',
  'PSA-118',
  'PSA-119',
  'PSA-12',
  'PSA-120',
  'PSA-121',
  'PSA-122',
  'PSA-123',
  'PSA-124',
  'PSA-125',
  'PSA-126',
  'PSA-127',
  'PSA-128',
  'PSA-129',
  'PSA-13',
  'PSA-130',
  'PSA-131',
  'PSA-132',
  'PSA-133',
  'PSA-134',
  'PSA-135',
  'PSA-136',
  'PSA-137',
  'PSA-138',
  'PSA-139',
  'PSA-14',
  'PSA-140',
  'PSA-141',
  'PSA-142',
  'PSA-143',
  'PSA-144',
  'PSA-145',
  'PSA-146',
  'PSA-147',
  'PSA-148',
  'PSA-149',
  'PSA-15',
  'PSA-150',
  'PSA-16',
  'PSA-17',
  'PSA-18',
  'PSA-19',
  'PSA-2',
  'PSA-20',
  'PSA-21',
  'PSA-22',
  'PSA-23',
  'PSA-24',
  'PSA-25',
  'PSA-26',
  'PSA-27',
  'PSA-28',
  'PSA-29',
  'PSA-3',
  'PSA-30',
  'PSA-31',
  'PSA-32',
  'PSA-33',
  'PSA-34',
  'PSA-35',
  'PSA-36',
  'PSA-37',
  'PSA-38',
  'PSA-39',
  'PSA-4',
  'PSA-40',
  'PSA-41',
  'PSA-42',
  'PSA-43',
  'PSA-44',
  'PSA-45',
  'PSA-46',
  'PSA-47',
  'PSA-48',
  'PSA-49',
  'PSA-5',
  'PSA-50',
  'PSA-51',
  'PSA-52',
  'PSA-53',
  'PSA-54',
  'PSA-55',
  'PSA-56',
  'PSA-57',
  'PSA-58',
  'PSA-59',
  'PSA-6',
  'PSA-60',
  'PSA-61',
  'PSA-62',
  'PSA-63',
  'PSA-64',
  'PSA-65',
  'PSA-66',
  'PSA-67',
  'PSA-68',
  'PSA-69',
  'PSA-7',
  'PSA-70',
  'PSA-71',
  'PSA-72',
  'PSA-73',
  'PSA-74',
  'PSA-75',
  'PSA-76',
  'PSA-77',
  'PSA-78',
  'PSA-79',
  'PSA-8',
  'PSA-80',
  'PSA-81',
  'PSA-82',
  'PSA-83',
  'PSA-84',
  'PSA-85',
  'PSA-86',
  'PSA-87',
  'PSA-88',
  'PSA-89',
  'PSA-9',
  'PSA-90',
  'PSA-91',
  'PSA-92',
  'PSA-93',
  'PSA-94',
  'PSA-95',
  'PSA-96',
  'PSA-97',
  'PSA-98',
  'PSA-99',
  'REV-1',
  'REV-10',
  'REV-11',
  'REV-12',
  'REV-13',
  'REV-14',
  'REV-15',
  'REV-16',
  'REV-17',
  'REV-18',
  'REV-19',
  'REV-2',
  'REV-20',
  'REV-21',
  'REV-22',
  'REV-3',
  'REV-4',
  'REV-5',
  'REV-6',
  'REV-7',
  'REV-8',
  'REV-9',
  'ROM-1',
  'ROM-10',
  'ROM-11',
  'ROM-12',
  'ROM-13',
  'ROM-14',
  'ROM-15',
  'ROM-16',
  'ROM-2',
  'ROM-3',
  'ROM-4',
  'ROM-5',
  'ROM-6',
  'ROM-7',
  'ROM-8',
  'ROM-9',
  'RUT-1',
  'RUT-2',
  'RUT-3',
  'RUT-4',
  'SIR-1',
  'SIR-10',
  'SIR-11',
  'SIR-12',
  'SIR-13',
  'SIR-14',
  'SIR-15',
  'SIR-16',
  'SIR-17',
  'SIR-18',
  'SIR-19',
  'SIR-2',
  'SIR-20',
  'SIR-21',
  'SIR-22',
  'SIR-23',
  'SIR-24',
  'SIR-25',
  'SIR-26',
  'SIR-27',
  'SIR-28',
  'SIR-29',
  'SIR-3',
  'SIR-30',
  'SIR-31',
  'SIR-32',
  'SIR-33',
  'SIR-34',
  'SIR-35',
  'SIR-36',
  'SIR-37',
  'SIR-38',
  'SIR-39',
  'SIR-4',
  'SIR-40',
  'SIR-41',
  'SIR-42',
  'SIR-43',
  'SIR-44',
  'SIR-45',
  'SIR-46',
  'SIR-47',
  'SIR-48',
  'SIR-49',
  'SIR-5',
  'SIR-50',
  'SIR-51',
  'SIR-6',
  'SIR-7',
  'SIR-8',
  'SIR-9',
  'SNG-1',
  'SNG-2',
  'SNG-3',
  'SNG-4',
  'SNG-5',
  'SNG-6',
  'SNG-7',
  'SNG-8',
  'TIT-1',
  'TIT-2',
  'TIT-3',
  'TOB-1',
  'TOB-10',
  'TOB-11',
  'TOB-12',
  'TOB-13',
  'TOB-14',
  'TOB-2',
  'TOB-3',
  'TOB-4',
  'TOB-5',
  'TOB-6',
  'TOB-7',
  'TOB-8',
  'TOB-9',
  'WIS-1',
  'WIS-10',
  'WIS-11',
  'WIS-12',
  'WIS-13',
  'WIS-14',
  'WIS-15',
  'WIS-16',
  'WIS-17',
  'WIS-18',
  'WIS-19',
  'WIS-2',
  'WIS-3',
  'WIS-4',
  'WIS-5',
  'WIS-6',
  'WIS-7',
  'WIS-8',
  'WIS-9',
  'ZEC-1',
  'ZEC-10',
  'ZEC-11',
  'ZEC-12',
  'ZEC-13',
  'ZEC-14',
  'ZEC-2',
  'ZEC-3',
  'ZEC-4',
  'ZEC-5',
  'ZEC-6',
  'ZEC-7',
  'ZEC-8',
  'ZEC-9',
  'ZEP-1',
  'ZEP-2',
  'ZEP-3',
};

class _TituloTinta extends StatelessWidget {
  const _TituloTinta(
    this.texto, {
    this.tamanho = 24,
    this.claro = false,
    this.largura,
  });
  final String texto;
  final double tamanho;

  /// Sobre pintura escura, a tinta é creme/dourada; sobre o
  /// impasto claro do fundo, a lettering marrom/dourada
  /// original aparece como foi pintada.
  final bool claro;

  /// Largura da lettering pintada; sem ela, deriva do
  /// tamanho pedido.
  final double? largura;

  static const _pintados = <String, String>{
    'Gênesis': 'assets/titulos/genesis.webp',
    'Êxodo': 'assets/titulos/exodo.webp',
    'Levítico': 'assets/titulos/levitico.webp',
    'Números': 'assets/titulos/numeros.webp',
    'Deuteronômio': 'assets/titulos/deuteronomio.webp',
    'Josué': 'assets/titulos/josue.webp',
    'Juízes': 'assets/titulos/juizes.webp',
    'Rute': 'assets/titulos/rute.webp',
    '1 Samuel': 'assets/titulos/1-samuel.webp',
    '2 Samuel': 'assets/titulos/2-samuel.webp',
    '1 Reis': 'assets/titulos/1-reis.webp',
    '2 Reis': 'assets/titulos/2-reis.webp',
    '1 Crônicas': 'assets/titulos/1-cronicas.webp',
    '2 Crônicas': 'assets/titulos/2-cronicas.webp',
    'Esdras': 'assets/titulos/esdras.webp',
    'Neemias': 'assets/titulos/neemias.webp',
    'Tobias': 'assets/titulos/tobias.webp',
    'Judite': 'assets/titulos/judite.webp',
    'Ester': 'assets/titulos/ester.webp',
    '1 Macabeus': 'assets/titulos/1-macabeus.webp',
    '2 Macabeus': 'assets/titulos/2-macabeus.webp',
    'Jó': 'assets/titulos/jo.webp',
    'Salmos': 'assets/titulos/salmos.webp',
    'Provérbios': 'assets/titulos/proverbios.webp',
    'Eclesiastes': 'assets/titulos/eclesiastes.webp',
    'Cântico dos Cânticos': 'assets/titulos/cantico-dos-canticos.webp',
    'Sabedoria': 'assets/titulos/sabedoria.webp',
    'Eclesiástico': 'assets/titulos/eclesiastico.webp',
    'Isaías': 'assets/titulos/isaias.webp',
    'Jeremias': 'assets/titulos/jeremias.webp',
    'Lamentações': 'assets/titulos/lamentacoes.webp',
    'Baruc': 'assets/titulos/baruc.webp',
    'Ezequiel': 'assets/titulos/ezequiel.webp',
    'Daniel': 'assets/titulos/daniel.webp',
    'Oseias': 'assets/titulos/oseias.webp',
    'Joel': 'assets/titulos/joel.webp',
    'Amós': 'assets/titulos/amos.webp',
    'Abdias': 'assets/titulos/abdias.webp',
    'Jonas': 'assets/titulos/jonas.webp',
    'Miqueias': 'assets/titulos/miqueias.webp',
    'Naum': 'assets/titulos/naum.webp',
    'Habacuc': 'assets/titulos/habacuc.webp',
    'Sofonias': 'assets/titulos/sofonias.webp',
    'Ageu': 'assets/titulos/ageu.webp',
    'Zacarias': 'assets/titulos/zacarias.webp',
    'Malaquias': 'assets/titulos/malaquias.webp',
    'Mateus': 'assets/titulos/mateus.webp',
    'Marcos': 'assets/titulos/marcos.webp',
    'Lucas': 'assets/titulos/lucas.webp',
    'João': 'assets/titulos/joao.webp',
    'Atos dos Apóstolos': 'assets/titulos/atos-dos-apostolos.webp',
    'Romanos': 'assets/titulos/romanos.webp',
    '1 Coríntios': 'assets/titulos/1-corintios.webp',
    '2 Coríntios': 'assets/titulos/2-corintios.webp',
    'Gálatas': 'assets/titulos/galatas.webp',
    'Efésios': 'assets/titulos/efesios.webp',
    'Filipenses': 'assets/titulos/filipenses.webp',
    'Colossenses': 'assets/titulos/colossenses.webp',
    '1 Tessalonicenses': 'assets/titulos/1-tessalonicenses.webp',
    '2 Tessalonicenses': 'assets/titulos/2-tessalonicenses.webp',
    '1 Timóteo': 'assets/titulos/1-timoteo.webp',
    '2 Timóteo': 'assets/titulos/2-timoteo.webp',
    'Tito': 'assets/titulos/tito.webp',
    'Filêmon': 'assets/titulos/filemon.webp',
    'Hebreus': 'assets/titulos/hebreus.webp',
    'Tiago': 'assets/titulos/tiago.webp',
    '1 Pedro': 'assets/titulos/1-pedro.webp',
    '2 Pedro': 'assets/titulos/2-pedro.webp',
    '1 João': 'assets/titulos/1-joao.webp',
    '2 João': 'assets/titulos/2-joao.webp',
    '3 João': 'assets/titulos/3-joao.webp',
    'Judas': 'assets/titulos/judas.webp',
    'Apocalipse': 'assets/titulos/apocalipse.webp',
    'Bíblia': 'assets/titulos/biblia.webp',
    'Antigo Testamento': 'assets/titulos/antigo-testamento.webp',
    'Novo Testamento': 'assets/titulos/novo-testamento.webp',
    'Pentateuco': 'assets/titulos/pentateuco.webp',
    'Livros históricos': 'assets/titulos/livros-historicos.webp',
    'Sapienciais': 'assets/titulos/sapienciais.webp',
    'Profetas': 'assets/titulos/profetas.webp',
    'Evangelhos e Atos': 'assets/titulos/evangelhos-e-atos.webp',
    'Cartas': 'assets/titulos/cartas.webp',
    'Conteúdo': 'assets/titulos/conteudo.webp',
    'Orações': 'assets/titulos/oracoes.webp',
    'Oraciones': 'assets/titulos/oraciones-es.webp',
    'Biblia': 'assets/titulos/biblia-es.webp',
    'Antiguo Testamento': 'assets/titulos/antiguo-testamento-es.webp',
    'Libros históricos': 'assets/titulos/libros-historicos-es.webp',
    'Arte do versículo': 'assets/titulos/arte-do-versiculo.webp',
    'Buscar na Bíblia': 'assets/titulos/buscar-na-biblia.webp',
    'Marcações': 'assets/titulos/marcacoes.webp',
    'Histórico': 'assets/titulos/historico.webp',
    'Créditos': 'assets/titulos/creditos.webp',
    'Escolher leitura': 'assets/titulos/escolher-leitura.webp',
    'Nota': 'assets/titulos/nota.webp',
  };

  // Altura-alvo manda, largura é teto: título curto (Jó,
  // Cartas) não fica gigante nem longo (Atos dos
  // Apóstolos, Livros históricos) fica miúdo.
  Widget _imagem(String caminho, double larguraMaxima, {double? alturaAlvo}) {
    Widget arte = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: larguraMaxima),
      child: Image.asset(
        caminho,
        height: alturaAlvo ?? tamanho * 2.2,
        fit: BoxFit.contain,
        semanticLabel: texto,
        errorBuilder: (_, _, _) => Text(
          texto,
          style: TextStyle(
            fontFamily: 'ShemaSerif',
            fontWeight: FontWeight.w700,
            fontSize: tamanho,
          ),
        ),
      ),
    );
    if (claro) {
      arte = ShaderMask(
        shaderCallback: (rect) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF6E3), Color(0xFFFFC21F)],
        ).createShader(rect),
        blendMode: BlendMode.srcIn,
        child: arte,
      );
    }
    return arte;
  }

  @override
  Widget build(BuildContext context) {
    // Capítulo N: palavra e algarismos também pintados à mão,
    // nunca fonte (Cainã, 2026-12-27).
    final capitulo = RegExp(r'^Capítulo (\d+)$').firstMatch(texto);
    if (capitulo != null) {
      final numero = capitulo.group(1)!;
      final larguraFinal = largura ?? tamanho * 8;
      return Semantics(
        label: texto,
        image: true,
        child: ExcludeSemantics(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: larguraFinal),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _imagem(
                    'assets/titulos/capitulo.webp',
                    larguraFinal,
                    alturaAlvo: tamanho * 1.65,
                  ),
                  const SizedBox(width: 10),
                  for (final digito in numero.split(''))
                    _imagem(
                      'assets/titulos/digito-$digito.webp',
                      larguraFinal,
                      alturaAlvo: tamanho * 1.95,
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    final pintado = _pintados[texto];
    if (pintado != null) {
      final larguraFinal = largura ?? tamanho * 9.2;
      final arte = _imagem(pintado, larguraFinal);
      return Semantics(
        label: texto,
        image: true,
        child: ExcludeSemantics(child: arte),
      );
    }
    return ShaderMask(
      shaderCallback: (rect) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: claro
            ? const [Color(0xFFFFF6E3), Color(0xFFFFC21F)]
            : const [Color(0xFF4A2E12), Color(0xFF9A6200)],
      ).createShader(rect),
      blendMode: BlendMode.srcIn,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 3, 0, 5),
        child: Text(
          texto,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: 'ShemaSerif',
            fontWeight: FontWeight.w900,
            fontSize: tamanho,
            height: 1.15,
            letterSpacing: 0.2,
            color: Colors.white,
            shadows: claro
                ? const [
                    Shadow(
                      color: Color(0xE6000000),
                      offset: Offset(1.5, 2),
                      blurRadius: 3,
                    ),
                    Shadow(
                      color: Color(0x99000000),
                      offset: Offset(-1, 1),
                      blurRadius: 6,
                    ),
                  ]
                : const [
                    Shadow(
                      color: Color(0x59FFF6E3),
                      offset: Offset(1, 1.5),
                      blurRadius: 2,
                    ),
                    Shadow(
                      color: Color(0x409A6200),
                      offset: Offset(-1, 1),
                      blurRadius: 5,
                    ),
                  ],
          ),
        ),
      ),
    );
  }
}

/// Número de capítulo na grade, algarismo pintado à mão.
class _NumeroTinta extends StatelessWidget {
  const _NumeroTinta(this.numero, {this.altura = 30});
  final int numero;
  final double altura;
  @override
  Widget build(BuildContext context) => Semantics(
    label: '$numero',
    image: true,
    child: ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final d in '$numero'.split(''))
            Image.asset(
              'assets/titulos/digito-$d.webp',
              height: altura,
              fit: BoxFit.contain,
            ),
        ],
      ),
    ),
  );
}

void _avisar(BuildContext context, String texto) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
}

/// Linha de páginas: ‹ 2 de 7 ›.
Widget _paginador({
  required int pagina,
  required int total,
  required ValueChanged<int> aoMudar,
}) {
  if (total <= 1) return const SizedBox(height: 48);
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      IconButton(
        icon: Icon(Icons.chevron_left, size: 30),
        tooltip: textos.paginaAnterior,
        onPressed: pagina == 0 ? null : () => aoMudar(pagina - 1),
      ),
      Text(textos.paginaDe(pagina + 1, total)),
      IconButton(
        icon: Icon(Icons.chevron_right, size: 30),
        tooltip: textos.paginaSeguinte,
        onPressed: pagina >= total - 1 ? null : () => aoMudar(pagina + 1),
      ),
    ],
  );
}

void _abrirCapitulo(
  BuildContext context,
  LivroBiblia livro,
  int capitulo, {
  int? versiculo,
  bool substituir = false,
  ShemaStore? store,
}) {
  final rota = MaterialPageRoute<void>(
    builder: (_) => LeituraBibliaScreen(
      titulo: '${nomeLivroIdioma(livro.nome)} $capitulo',
      versiculos: livro.versiculosDoCapitulo(capitulo),
      livro: livro,
      capitulo: capitulo,
      versiculoInicial: versiculo,
      store: store,
    ),
  );
  if (substituir) {
    Navigator.of(context).pushReplacement(rota);
  } else {
    Navigator.of(context).push(rota);
  }
}

/// Abre o capítulo do versículo, já na página dele. É assim que busca,
/// marcações e histórico voltam ao texto.
Future<void> _abrirVersiculo(
  BuildContext context,
  Versiculo versiculo, {
  ShemaStore? store,
}) async {
  final biblia = await Biblia.carregar();
  final livro = biblia.porCodigo(versiculo.livroCodigo);
  if (livro == null || !context.mounted) return;
  _abrirCapitulo(
    context,
    livro,
    versiculo.capitulo,
    versiculo: versiculo.numero,
    store: store,
  );
}

class BibliaScreen extends StatefulWidget {
  const BibliaScreen({super.key, this.store});

  final ShemaStore? store;

  @override
  State<BibliaScreen> createState() => _BibliaScreenState();
}

class _BibliaScreenState extends State<BibliaScreen> {
  bool _menuAberto = false;

  /// Bíblia em duas páginas (Cainã, 2026-12-27): Antigo
  /// Testamento e Novo Testamento, passando pro lado pelo
  /// botão lateral ou arrastando. O fundo fica; só os
  /// elementos trocam de página.
  final _paginasTestamentos = PageController();
  int _testamento = 0;

  @override
  void dispose() {
    _paginasTestamentos.dispose();
    super.dispose();
  }

  void _passarTestamento(int pagina) {
    _paginasTestamentos.animateToPage(
      pagina,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  /// Botão AT/NT embaixo, simétrico ao menu flutuante
  /// (Cainã, 2026-12-27): menu à esquerda, AT/NT à direita,
  /// os dois logo acima da barra inferior, mesmo tamanho.
  /// O texto mostra para onde ele leva conforme a página:
  /// no Antigo Testamento lê-se NT; no Novo, AT.
  Widget _botaoPassarLado() {
    final paraNovo = _testamento == 0;
    return Positioned(
      right: 18,
      bottom: baseBotoesFlutuantes + MediaQuery.paddingOf(context).bottom,
      child: Semantics(
        button: true,
        label: paraNovo
            ? textos.passarNovoTestamento
            : textos.voltarAntigoTestamento,
        child: Vidro(
          cor: ShemaColors.azulBarra,
          raio: BorderRadius.circular(999),
          elevacao: 1.1,
          desfoque: 10,
          bordaCor: ShemaColors.dourado.withValues(alpha: .55),
          onTap: () => _passarTestamento(paraNovo ? 1 : 0),
          child: SizedBox(
            width: tamanhoBotaoFlutuante,
            height: tamanhoBotaoFlutuante,
            child: ExcludeSemantics(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!paraNovo)
                    const Icon(
                      Icons.chevron_left,
                      size: 18,
                      color: ShemaColors.dourado,
                    ),
                  Text(
                    paraNovo ? 'NT' : 'AT',
                    style: const TextStyle(
                      color: ShemaColors.dourado,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                  if (paraNovo)
                    const Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: ShemaColors.dourado,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _abrirMenu(Widget tela) {
    setState(() => _menuAberto = false);
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => tela));
  }

  /// Menu flutuante da Bíblia: botão redondo de vidro acima da
  /// barra inferior; tocou, sobem Buscar, Marcações e
  /// Histórico em pílulas coloridas.
  Widget _menuFlutuante() {
    Widget item(String texto, IconData icone, Color cor, Widget tela) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: BotaoPrincipal(
            texto: texto,
            icone: icone,
            altura: 50,
            cor: cor,
            onPressed: () => _abrirMenu(tela),
          ),
        );
    // Regra dos flutuantes: menu à esquerda, discreto,
    // logo acima da barra inferior.
    return Positioned(
      left: 18,
      bottom: baseBotoesFlutuantes + MediaQuery.paddingOf(context).bottom,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSlide(
            offset: _menuAberto ? Offset.zero : const Offset(0, .18),
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            child: AnimatedOpacity(
              opacity: _menuAberto ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: IgnorePointer(
                ignoring: !_menuAberto,
                child: SizedBox(
                  width: 190,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      item(
                        textos.buscar,
                        Icons.search,
                        ShemaColors.azul,
                        _BuscaBibliaScreen(store: widget.store),
                      ),
                      item(
                        textos.marcacoes,
                        Icons.bookmark,
                        ShemaColors.vinho,
                        _MarcacoesScreen(store: widget.store),
                      ),
                      item(
                        textos.historico,
                        Icons.history,
                        ShemaColors.oliva,
                        _HistoricoScreen(store: widget.store),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Semantics(
            button: true,
            label: _menuAberto ? textos.fecharMenuBiblia : textos.menuBiblia,
            child: Vidro(
              cor: ShemaColors.azulBarra,
              raio: BorderRadius.circular(999),
              elevacao: 1.1,
              desfoque: 10,
              bordaCor: ShemaColors.dourado.withValues(alpha: .55),
              onTap: () => setState(() => _menuAberto = !_menuAberto),
              child: SizedBox(
                width: tamanhoBotaoFlutuante,
                height: tamanhoBotaoFlutuante,
                child: AnimatedRotation(
                  turns: 0,
                  duration: const Duration(milliseconds: 220),
                  child: Icon(
                    _menuAberto ? Icons.close : Icons.menu,
                    size: 27,
                    color: ShemaColors.dourado,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Criado uma vez: recriar o futuro a cada reconstrução fazia o
  /// FutureBuilder voltar a esperar (e reconstruir a grade) à toa.
  late final Future<Biblia> _biblia = Biblia.carregar();

  @override
  void initState() {
    super.initState();
    BibliaMarcacoes.instancia.carregar();
  }

  @override
  Widget build(BuildContext context) {
    final marcacoes = BibliaMarcacoes.instancia;
    return _ReageIdioma(
      builder: (context) => Scaffold(
        body: FundoShema(
          corCeu: ShemaColors.pastelAzul,
          seguroTopo: false,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Área própria dos flutuantes (menu e AT/NT): a
              // rolagem termina acima deles, igual em PT e ES,
              // para nenhum card ficar coberto pelos botões.
              Padding(
                padding: EdgeInsets.only(
                  bottom:
                      baseBotoesFlutuantes +
                      tamanhoBotaoFlutuante +
                      2 * MediaQuery.paddingOf(context).bottom +
                      12,
                ),
                child: RolagemFlutuante(
                  respiroTopo: 2,
                  folgaTopoInicial: 180,
                  topo: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Cabecalho(
                        titulo: textos.navBiblia,
                        voltar: false,
                        centro: _TituloTinta(
                          textos.navBiblia,
                          tamanho: 24,
                          largura: 112,
                        ),
                      ),
                      ListenableBuilder(
                        listenable: marcacoes,
                        builder: (context, _) {
                          final ultima = marcacoes.ultimaLeitura;
                          if (ultima == null) return SizedBox.shrink();
                          return Padding(
                            padding: EdgeInsets.only(bottom: 10),
                            child: BotaoPrincipal(
                              texto: textos.continuarLeitura(
                                referenciaIdioma(ultima.titulo),
                              ),
                              icone: Icons.play_arrow,
                              altura: 56,
                              cor: ShemaColors.dourado,
                              onPressed: () => _abrirVersiculo(
                                context,
                                Versiculo(
                                  ultima.capitulo,
                                  ultima.versiculo,
                                  '',
                                  livroCodigo: ultima.livroCodigo,
                                  livroNome: ultima.livroNome,
                                ),
                                store: widget.store,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  builder: (context, folgaTopo, folgaBase) =>
                      FutureBuilder<Biblia>(
                        future: _biblia,
                        builder: (context, foto) {
                          if (!foto.hasData) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          final livros = foto.data!.livros;
                          // Bíblia organizada por seções (Cainã): cada grupo
                          // com cor própria, cabeçalho com contagem e livros
                          // em cards arredondados legíveis sobre o vitral.
                          final grupos = <(String, int, int, Color)>[
                            ('Pentateuco', 0, 5, ShemaColors.dourado),
                            ('Livros históricos', 5, 21, ShemaColors.azul),
                            ('Sapienciais', 21, 28, ShemaColors.oliva),
                            ('Profetas', 28, 46, ShemaColors.vinho),
                            ('Evangelhos e Atos', 46, 51, ShemaColors.tijolo),
                            ('Cartas', 51, 72, ShemaColors.azul),
                            ('Apocalipse', 72, 73, ShemaColors.dourado),
                          ];
                          Widget cabecalhoGrupo(String titulo) => Padding(
                            padding: const EdgeInsets.fromLTRB(18, 26, 18, 4),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: _TituloTinta(
                                titulo,
                                tamanho: 23,
                                largura: 218,
                              ),
                            ),
                          );
                          // Livros (Cainã, 2026-12-27): card igual ao
                          // do Conteúdo — o card é o post, arte impasto
                          // 4:5 inteira, sem bordas, cena em cima
                          // dissolvendo na textura e SÓ o nome do livro
                          // pintado em tinta na própria imagem. Nada de
                          // texto por cima, nada de contagem de capítulos.
                          // Cards todos do MESMO tamanho (Cainã,
                          // 2026-12-27), rolando na horizontal dentro
                          // de cada categoria.
                          const larguraCard = 248.0;
                          const alturaCard = larguraCard * 5 / 4;
                          Widget livroCard(
                            LivroBiblia livro,
                            Color cor,
                          ) => SizedBox(
                            width: larguraCard,
                            height: alturaCard,
                            child: Semantics(
                              button: true,
                              label: nomeLivroIdioma(livro.nome),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(28),
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => _CapitulosScreen(
                                        livro: livro,
                                        store: widget.store,
                                      ),
                                    ),
                                  ),
                                  // Sem sombra (Cainã, 2026-12-27): nada
                                  // de faixa escura entre uma fileira
                                  // horizontal e a próxima.
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(28),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(28),
                                      child: AspectRatio(
                                        aspectRatio: 4 / 5,
                                        child: Image.asset(
                                          'assets/livros/'
                                          '${livro.codigo.toLowerCase()}.webp',
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, erro, pilha) =>
                                                  CustomPaint(
                                                    painter: _CapaLivroPainter(
                                                      livro,
                                                      cor,
                                                    ),
                                                  ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                          Widget fileira(List<LivroBiblia> livros, Color cor) =>
                              SizedBox(
                                height: alturaCard + 12,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.fromLTRB(
                                    18,
                                    6,
                                    18,
                                    6,
                                  ),
                                  itemCount: livros.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(width: 16),
                                  itemBuilder: (_, i) => EntradaViva(
                                    atraso: i,
                                    child: livroCard(livros[i], cor),
                                  ),
                                ),
                              );
                          Widget paginaTestamento(
                            String titulo,
                            Iterable<(String, int, int, Color)> secoes,
                          ) => ListView(
                            key: PageStorageKey(titulo),
                            // Os livros passam atrás do título ao
                            // rolar; a área dos flutuantes fica fora
                            // da rolagem (Padding acima), então o fim
                            // da lista só precisa de um respiro.
                            padding: EdgeInsets.fromLTRB(0, folgaTopo, 0, 16),
                            children: [
                              Center(
                                child: _TituloTinta(
                                  titulo,
                                  tamanho: 28,
                                  largura: 342,
                                ),
                              ),
                              for (final g in secoes) ...[
                                cabecalhoGrupo(nomeCategoriaBiblia(g.$1)),
                                fileira(livros.sublist(g.$2, g.$3), g.$4),
                              ],
                              const SizedBox(height: 8),
                            ],
                          );
                          return PageView(
                            controller: _paginasTestamentos,
                            onPageChanged: (pagina) =>
                                setState(() => _testamento = pagina),
                            children: [
                              paginaTestamento(
                                textos.antigoTestamento,
                                grupos.take(4),
                              ),
                              paginaTestamento(
                                textos.novoTestamento,
                                grupos.skip(4),
                              ),
                            ],
                          );
                        },
                      ),
                ),
              ),
              _menuFlutuante(),
              _botaoPassarLado(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Capa própria de cada livro: vitral desenhado a partir do
/// código do livro — cacos, raios e cores únicos por livro,
/// sem repetir imagem entre eles.
class _CapaLivroPainter extends CustomPainter {
  _CapaLivroPainter(this.livro, this.cor);
  final LivroBiblia livro;
  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    var semente = 0;
    for (final c in livro.codigo.codeUnits) {
      semente = semente * 31 + c;
    }
    double rnd(int i) {
      var x = (semente + i * 2654435761) & 0x7fffffff;
      x = (x ^ (x >> 13)) * 1274126177 & 0x7fffffff;
      return ((x ^ (x >> 16)) & 0xffff) / 0xffff;
    }

    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(cor, const Color(0xFF101018), .35)!,
            const Color(0xFF101018),
            Color.lerp(cor, const Color(0xFF101018), .55)!,
          ],
        ).createShader(rect),
    );
    const cores = [
      Color(0xFF7FC4E8),
      Color(0xFFFFC21F),
      Color(0xFFFF7A66),
      Color(0xFF8FE8AC),
    ];
    // Cacos de vitral.
    for (var i = 0; i < 26; i++) {
      final cx = rnd(i) * size.width;
      final cy = rnd(i + 40) * size.height;
      final r = 7 + rnd(i + 80) * 20;
      final p = Path()
        ..moveTo(cx, cy - r)
        ..lineTo(cx + r * .8, cy)
        ..lineTo(cx, cy + r)
        ..lineTo(cx - r * .8, cy)
        ..close();
      canvas.drawPath(
        p,
        Paint()..color = cores[(semente + i) % 4].withValues(alpha: .30),
      );
      canvas.drawPath(
        p,
        Paint()
          ..color = const Color(0xFF0B0B0C).withValues(alpha: .55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }
    // Raios a partir do centro, atrás da abreviatura.
    final centro = Offset(size.width / 2, size.height / 2);
    final raio = Paint()
      ..color = cor.withValues(alpha: .35)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 12; i++) {
      final a = i * 3.14159265 / 6 + rnd(7);
      canvas.drawLine(
        centro,
        centro +
            Offset(size.width * .55 * _cos(a), size.height * .55 * _sin(a)),
        raio,
      );
    }
    canvas.drawCircle(
      centro,
      size.height * .34,
      Paint()
        ..color = cor.withValues(alpha: .75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  double _sin(double a) {
    var x = a % 6.2831853;
    if (x > 3.14159265) x -= 6.2831853;
    return x - x * x * x / 6 + x * x * x * x * x / 120;
  }

  double _cos(double a) => _sin(a + 1.5707963);

  @override
  bool shouldRepaint(_CapaLivroPainter old) =>
      old.livro.codigo != livro.codigo || old.cor != cor;
}

class _CapitulosScreen extends StatefulWidget {
  const _CapitulosScreen({required this.livro, this.store});
  final LivroBiblia livro;
  final ShemaStore? store;

  @override
  State<_CapitulosScreen> createState() => _CapitulosScreenState();
}

class _CapitulosScreenState extends State<_CapitulosScreen> {
  int _pagina = 0;

  @override
  void initState() {
    super.initState();
    BibliaMarcacoes.instancia.carregar();
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.livro.capitulos.length;
    final marcacoes = BibliaMarcacoes.instancia;
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelAzul,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
          child: Column(
            children: [
              Cabecalho(
                titulo: nomeLivroIdioma(widget.livro.nome),
                centro: _TituloTinta(
                  nomeLivroIdioma(widget.livro.nome),
                  tamanho: 24,
                  largura: 190,
                ),
              ),
              Expanded(
                child: ListenableBuilder(
                  listenable: marcacoes,
                  builder: (context, _) => LayoutBuilder(
                    builder: (context, limites) {
                      final colunas = limites.maxWidth > 560 ? 12 : 5;
                      final celula =
                          (limites.maxWidth - (colunas - 1) * 8) / colunas;
                      final linhas = math.max(
                        1,
                        ((limites.maxHeight - 160 + 8) / (celula + 8)).floor(),
                      );
                      final porPagina = colunas * linhas;
                      final paginas = math.max(1, (total / porPagina).ceil());
                      final pagina = _pagina.clamp(0, paginas - 1);
                      final inicio = pagina * porPagina;
                      final fim = math.min(total, inicio + porPagina);
                      return Column(
                        children: [
                          Expanded(
                            child: GridView.count(
                              crossAxisCount: colunas,
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                              physics: const NeverScrollableScrollPhysics(),
                              children: [
                                for (var c = inicio; c < fim; c++)
                                  ShemaCard(
                                    cor: ShemaColors.dourado,
                                    alpha: .30,
                                    bordaCor: ShemaColors.dourado.withValues(
                                      alpha: .65,
                                    ),
                                    padding: EdgeInsets.zero,
                                    onTap: () => _abrirCapitulo(
                                      context,
                                      widget.livro,
                                      c + 1,
                                      store: widget.store,
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        _NumeroTinta(c + 1, altura: 30),
                                        const SizedBox(height: 4),
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color:
                                                marcacoes.capituloTemMarcacao(
                                                  widget.livro.codigo,
                                                  c + 1,
                                                )
                                                ? ShemaColors.dourado
                                                : Colors.transparent,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          _paginador(
                            pagina: pagina,
                            total: paginas,
                            aoMudar: (p) => setState(() => _pagina = p),
                          ),
                        ],
                      );
                    },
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

/// Leitura com rolagem: cada capítulo numa página. Tocar num versículo seleciona
/// e abre as ferramentas: cores, sublinhar, favorito, nota, copiar e
/// partilhar. Segurar num versículo começa a seleção de versículos
/// INDIVIDUAIS (Cainã, 2026-12-27): cada toque seguinte liga ou
/// desliga só aquele versículo — nada de intervalo automático entre
/// dois toques. A barra de baixo abre os comentários de todos juntos
/// e a arte estilizada para partilhar. Serve o capítulo e a Liturgia.
class LeituraBibliaScreen extends StatefulWidget {
  const LeituraBibliaScreen({
    super.key,
    required this.titulo,
    required this.versiculos,
    this.livro,
    this.capitulo,
    this.versiculoInicial,
    this.store,
  });
  final String titulo;
  final List<Versiculo> versiculos;

  /// Livro e capítulo, quando a leitura é um capítulo inteiro:
  /// ligam anterior/seguinte capítulo.
  final LivroBiblia? livro;
  final int? capitulo;

  /// Versículo onde abrir (busca, marcações, continuar).
  final int? versiculoInicial;

  /// Para a página do canto aberta pela folha do versículo.
  final ShemaStore? store;

  @override
  State<LeituraBibliaScreen> createState() => _LeituraBibliaScreenState();
}

class _LeituraBibliaScreenState extends State<LeituraBibliaScreen> {
  String? _selecionado;
  bool _registrado = false;
  final _chaveInicial = GlobalKey();

  /// Seleção individual: chaves dos versículos acesos, um a um.
  bool _selecionando = false;
  final _faixa = <String>{};

  bool get _selecionandoFaixa => _selecionando;

  List<Versiculo> get _versiculosDaFaixa => [
    for (final versiculo in widget.versiculos)
      if (_faixa.contains(versiculo.chave)) versiculo,
  ];

  BibliaMarcacoes get _marcacoes => BibliaMarcacoes.instancia;

  @override
  void initState() {
    super.initState();
    _marcacoes.carregar();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.versiculos.isNotEmpty && !_registrado) {
        _registrado = true;
        final alvo = widget.versiculos.firstWhere(
          (v) => v.numero == widget.versiculoInicial,
          orElse: () => widget.versiculos.first,
        );
        _marcacoes.registrarLeitura(alvo);
      }
      final contexto = _chaveInicial.currentContext;
      if (contexto != null) {
        Scrollable.ensureVisible(
          contexto,
          alignment: 0.15,
          duration: const Duration(milliseconds: 350),
        );
      }
    });
  }

  Future<void> _tocarVersiculo(Versiculo versiculo) async {
    if (_selecionandoFaixa) {
      _alternarNaSelecao(versiculo);
      return;
    }
    setState(() => _selecionado = versiculo.chave);
    await _mostrarAcoesVersiculo(context, versiculo, store: widget.store);
    // Fechou a folha, apaga a mancha: seleção não é marcação.
    if (mounted) setState(() => _selecionado = null);
  }

  /// Segurar começa a seleção individual neste versículo.
  void _comecarFaixa(Versiculo versiculo) {
    HapticFeedback.selectionClick();
    setState(() {
      _selecionando = true;
      _faixa
        ..clear()
        ..add(versiculo.chave);
      _selecionado = null;
    });
  }

  /// Tocar durante a seleção liga/desliga SÓ este versículo —
  /// os do meio não entram sozinhos (nada de intervalo).
  void _alternarNaSelecao(Versiculo versiculo) {
    HapticFeedback.selectionClick();
    setState(() {
      if (!_faixa.remove(versiculo.chave)) {
        _faixa.add(versiculo.chave);
      }
      if (_faixa.isEmpty) _selecionando = false;
    });
  }

  /// A leitura inteira de uma vez: capítulo ou leitura da Liturgia.
  void _selecionarTudo() {
    setState(() {
      _selecionando = true;
      _faixa
        ..clear()
        ..addAll([for (final versiculo in widget.versiculos) versiculo.chave]);
    });
  }

  void _cancelarFaixa() {
    setState(() {
      _selecionando = false;
      _faixa.clear();
    });
  }

  Future<void> _verComentariosDaFaixa() async {
    final selecionados = _versiculosDaFaixa;
    if (selecionados.isEmpty) return;
    await _mostrarComentariosDaFaixa(
      context,
      selecionados,
      store: widget.store,
    );
  }

  /// Barra da seleção: cancelar e Tudo nas extremidades, a faixa ao
  /// centro e Comentários como ação — simétrica, sem letrinha.
  Widget _barraDaFaixa() {
    final selecionados = _versiculosDaFaixa;
    final comentarios = comentariosDaSelecao([
      for (final versiculo in selecionados)
        if (versiculo.temLivro)
          (
            livro: versiculo.livroCodigo,
            capitulo: versiculo.capitulo,
            numero: versiculo.numero,
          ),
    ]);
    return Vidro(
      cor: Color.lerp(ShemaColors.superficie, ShemaColors.dourado, 0.14)!,
      raio: BorderRadius.circular(24),
      alphaTopo: 0.97,
      alphaBase: 0.92,
      elevacao: 1.2,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${referenciaDaSelecao(selecionados)} · '
            '${comentarios.length == 1 ? '1 comentário' : '${comentarios.length} comentários'}',
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: estiloTitulo(17, cor: ShemaColors.douradoClaro),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.close, size: 28),
                tooltip: textos.cancelarSelecao,
                onPressed: _cancelarFaixa,
              ),
              SizedBox(width: 2),
              Expanded(
                child: _BotaoAcao(
                  texto: textos.tudo,
                  icone: Icons.select_all,
                  onPressed: _selecionarTudo,
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: BotaoPrincipal(
                  texto: textos.comentarios,
                  icone: Icons.local_fire_department,
                  altura: 54,
                  cor: ShemaColors.dourado,
                  onPressed: _verComentariosDaFaixa,
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          BotaoPrincipal(
            texto: textos.artePartilhar,
            icone: Icons.ios_share,
            altura: 54,
            cor: ShemaColors.azulBarra,
            onPressed: selecionados.isEmpty
                ? null
                : () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          ArteVersiculosScreen(versiculos: selecionados),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _blocoVersiculo(Versiculo versiculo, {bool clara = true}) {
    final marcacao = _marcacoes.de(versiculo);
    final cor = marcacao?.cor;
    // Marcação de tinta impasto na cor escolhida (Cainã,
    // 2026-12-27): a cor clareada vira a tinta da pincelada
    // atrás do versículo, com o texto escuro legível por cima.
    final fundo = cor == null
        ? Colors.transparent
        : Color.lerp(corDaMarcacao(cor), const Color(0xFFFFF6E3), 0.55)!;
    final selecionado = _selecionado == versiculo.chave;
    final naFaixa = _faixa.contains(versiculo.chave);
    // Chama dourada: há comentário da passagem.
    final temComentario =
        versiculo.temLivro &&
        versiculoTemComentario(
          versiculo.livroCodigo,
          versiculo.capitulo,
          versiculo.numero,
        );
    return Padding(
      key: versiculo.numero == widget.versiculoInicial ? _chaveInicial : null,
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _tocarVersiculo(versiculo),
          onLongPress: () => _comecarFaixa(versiculo),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            // Sem anel: o selecionado acende em vidro vivo com halo
            // na cor da marcação (ou dourado); o só marcado fica um
            // véu tingido, sem sombra para não pesar na leitura.
            // Seleção (Cainã, 2026-12-27): cor suave de papel
            // manchado de café — bege quente translúcido sobre a
            // textura, sem dourado vivo nem halo forte.
            // Véu café translúcido, sem imagem nem sombra:
            // a pincelada do fundo atravessa alinhada, como
            // mancha no papel — não vira card.
            decoration: (naFaixa || selecionado)
                ? BoxDecoration(
                    color: const Color(0x8CE3C69B),
                    borderRadius: BorderRadius.circular(16),
                    border: naFaixa
                        ? Border.all(color: const Color(0x59B98A56), width: 1)
                        : null,
                  )
                : cor == null
                ? BoxDecoration(borderRadius: BorderRadius.circular(16))
                : decoracaoVidro(
                    cor: fundo,
                    raio: BorderRadius.circular(16),
                    alphaTopo: 0.96,
                    alphaBase: 0.96,
                    sombra: false,
                  ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  textAlign: TextAlign.justify,
                  text: TextSpan(
                    style: TextStyle(
                      fontFamily: 'ShemaSerif',
                      // Capítulo escuro: versículo creme sobre a
                      // textura azul; marcado/selecionado acende
                      // claro e o texto volta a ser escuro.
                      color: (clara || naFaixa || selecionado || cor != null)
                          ? ShemaColors.marfim
                          : ShemaColors.creme,
                      fontSize: 18,
                      height: 1.55,
                      decoration: marcacao?.sublinhado == true
                          ? TextDecoration.underline
                          : null,
                      decorationColor: ShemaColors.douradoClaro,
                      decorationThickness: 2,
                    ),
                    children: [
                      TextSpan(
                        text: '${versiculo.numero} ',
                        style: const TextStyle(
                          color: ShemaColors.douradoClaro,
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      TextSpan(text: versiculo.texto.trim()),
                      if (temComentario) ...[
                        const TextSpan(text: '\u00A0'),
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (temComentario)
                                Tooltip(
                                  message: textos.comentarioVersiculo,
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => _tocarVersiculo(versiculo),
                                    child: const Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 2,
                                      ),
                                      child: IconeComentarioVersiculo(),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                      if (marcacao?.favorito == true) ...[
                        const TextSpan(text: ' '),
                        const WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Icon(
                            Icons.star,
                            size: 18,
                            color: ShemaColors.dourado,
                          ),
                        ),
                      ],
                      if ((marcacao?.nota.trim() ?? '').isNotEmpty) ...[
                        const TextSpan(text: ' '),
                        const WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Icon(
                            Icons.edit_note,
                            size: 19,
                            color: ShemaColors.ceu,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if ((marcacao?.nota.trim() ?? '').isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 5, left: 2),
                    child: Text(
                      marcacao!.nota.trim(),
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.35,
                        fontStyle: FontStyle.italic,
                        color: clara
                            ? ShemaColors.areia
                            : const Color(0xFFFFE9C4),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final livro = widget.livro;
    final capitulo = widget.capitulo;
    // Livro inteiro na mesma cor do card dele (Cainã,
    // 2026-12-27): capítulo claro ou escuro conforme a
    // paleta do livro, não alternando por capítulo. Livros
    // de card escuro (azul/amarelo); os demais são claros
    // (bege/marrom).
    // Fundo HQ próprio por capítulo (Cainã, 2026-12-28,
    // amostra aprovada): pintura 720x900 com cena e título
    // pintado intacto no topo, assentada sobre o fundo
    // impasto nítido 1024x3072 deste capítulo, que continua
    // atrás dos versículos até o fim da rolagem. Nada por
    // cima do título; sem faixa repetida nem recorte.
    final claraCapitulo = true;
    // O título do capítulo vai pintado na arte (em português);
    // em espanhol ele continua o da arte até a arte espanhola
    // ser gerada e aprovada — duplicar com título em fonte
    // por baixo quebra a página inteira.
    final tituloNaArte =
        livro != null &&
        capitulo != null &&
        capitulosTituloNaArte.contains('${livro.codigo}-$capitulo');
    // Arte do capítulo (720×900): altura proporcional à
    // largura, para a pintura aparecer inteira, com o
    // título desenhado nela acima dos versículos. Nas
    // pinturas compridas antigas, o topo 720×900 é a mesma
    // pintura (o resto procedural borrado não aparece).
    final alturaArte = tituloNaArte
        ? MediaQuery.sizeOf(context).width * 900 / 720
        : MediaQuery.sizeOf(context).height * 0.54;
    // Botões de capítulo em área própria abaixo da rolagem
    // (igual em PT e ES): nunca sobrepostos ao versículo.
    final areaBase = _selecionandoFaixa
        ? _barraDaFaixa()
        : (livro != null && capitulo != null)
        ? Row(
            children: [
              Expanded(
                child: BotaoPrincipal(
                  texto: textos.capituloAnterior,
                  altura: 52,
                  cor: ShemaColors.azul,
                  onPressed: capitulo <= 1
                      ? null
                      : () => _abrirCapitulo(
                          context,
                          livro,
                          capitulo - 1,
                          substituir: true,
                          store: widget.store,
                        ),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: BotaoPrincipal(
                  texto: textos.proximoCapitulo,
                  altura: 52,
                  cor: ShemaColors.dourado,
                  onPressed: capitulo >= livro.capitulos.length
                      ? null
                      : () => _abrirCapitulo(
                          context,
                          livro,
                          capitulo + 1,
                          substituir: true,
                          store: widget.store,
                        ),
                ),
              ),
            ],
          )
        : null;
    return Scaffold(
      backgroundColor: (livro != null && capitulo != null)
          ? const Color(0xFFF1E2C4)
          : null,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Textura do capítulo atrás da rolagem: overscroll
          // sem branco, claro e escuro (Cainã, 2026-12-27).
          FundoShema(
            corCeu: ShemaColors.pastelAzul,
            seguroTopo: false,
            child: Column(
              children: [
                Expanded(
                  // Sem respiro aqui: a área dos botões é
                  // opaca (textura) e recorta a rolagem na
                  // borda dela, sem faixa lisa entre os dois.
                  child: Padding(
                    padding: EdgeInsets.zero,
                    child: RolagemFlutuante(
                      margem: 20,
                      folgaTopoInicial: 90,
                      folgaBaseInicial: 24,
                      topo: Cabecalho(
                        // Setinha do capítulo sai do livro direto
                        // (Cainã, 2026-12-28): capítulo anterior/
                        // seguinte já tem botão próprio.
                        onVoltar: (livro != null && capitulo != null)
                            ? () =>
                                  Navigator.of(context)
                                      .popUntil((rota) => rota.isFirst)
                            : null,
                        // No capítulo, o título mora na tela comprida, abaixo
                        // do desenho (igual ao conteúdo aberto): no topo só
                        // flutuam voltar e marcações sobre a pintura.
                        titulo: (livro != null && capitulo != null)
                            ? ''
                            : widget.titulo,
                        acao: IconButton(
                          icon: Icon(Icons.bookmark, size: 27),
                          tooltip: textos.marcacoes,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  _MarcacoesScreen(store: widget.store),
                            ),
                          ),
                        ),
                      ),
                      builder: (context, folgaTopo, folgaBase) => ListenableBuilder(
                        listenable: _marcacoes,
                        builder: (context, _) => widget.versiculos.isEmpty
                            ? _Vazio(
                                icone: Icons.menu_book,
                                texto: textos.semTexto,
                              )
                            : StretchingOverscrollIndicator(
                                axisDirection: AxisDirection.down,
                                child: SingleChildScrollView(
                                  // Amostra Êxodo claro: overscroll
                                  // ancorado — topo grudado no topo e fim
                                  // grudado no fim, puxar só estica um
                                  // pouco, nunca desgruda continuando a
                                  // textura. Fora da amostra, elástico.
                                  // Capítulo: overscroll ancorado em
                                  // todos (topo/fim grudados, só
                                  // estica um pouco).
                                  physics: (livro != null && capitulo != null)
                                      ? fisicaAncorada
                                      : null,
                                  // Capítulo: uma tela comprida só, igual ao
                                  // conteúdo aberto (Cainã, 2026-12-27) — a
                                  // ilustração é parte do fundo da tela, de
                                  // ponta a ponta, sem card, sem margem, sem
                                  // canto arredondado nem sombra; o desenho
                                  // funde na textura impasto que continua sem
                                  // fim atrás dos versículos, e desenho, fundo
                                  // e texto rolam juntos. Nas outras leituras,
                                  // texto corrido sobre o fundo do app, com as
                                  // folgas medidas do cabeçalho e da base.
                                  padding: (livro != null && capitulo != null)
                                      ? EdgeInsets.zero
                                      : EdgeInsets.fromLTRB(
                                          14,
                                          folgaTopo,
                                          14,
                                          folgaBase,
                                        ),
                                  // Coluna inteira, não lista preguiçosa: abrir
                                  // já num versículo (busca, marcações, canto)
                                  // precisa dele montado para rolar até ele, e
                                  // um capítulo cabe montado de uma vez.
                                  child: (livro != null && capitulo != null)
                                      ? ConstrainedBox(
                                          // Capítulo curto (Salmos 117): a
                                          // textura cobre a tela inteira,
                                          // nunca termina em cor lisa.
                                          constraints: BoxConstraints(
                                            minHeight: MediaQuery.sizeOf(
                                              context,
                                            ).height,
                                          ),
                                          child: Stack(
                                            // Fundo página inteira dentro da
                                            // rolagem: topo no topo, fim no
                                            // fim, overscroll ancorado.
                                            clipBehavior: Clip.none,
                                            children: [
                                              // Fundo HQ próprio deste
                                              // capítulo atrás de tudo,
                                              // rolando junto, com a pintura
                                              // PRÓPRIA dele no topo — sem
                                              // faixa repetida, sem espelho,
                                              // sem recorte.
                                              Positioned.fill(
                                                child: IgnorePointer(
                                                  child: FundoPaginaInteira(
                                                    tom: TomFundoPagina.clara,
                                                    capa:
                                                        'assets/capitulos/'
                                                        '${livro.codigo.toLowerCase()}-'
                                                        '${capitulo.toString().padLeft(2, '0')}.webp',
                                                    capaReserva:
                                                        'assets/livros/'
                                                        '${livro.codigo.toLowerCase()}.webp',
                                                    alturaDesenho: alturaArte,
                                                    assetTextura:
                                                        assetFundoCapitulo(
                                                          livro.codigo,
                                                          capitulo,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.stretch,
                                                children: [
                                                  // Título desenhado na pintura:
                                                  // o leitor de tela ouve o nome
                                                  // do livro e do capítulo.
                                                  if (tituloNaArte)
                                                    Semantics(
                                                      label:
                                                          '${nomeLivroIdioma(livro.nome)} / '
                                                          '${textos.capituloN(capitulo)}',
                                                      image: true,
                                                      child: SizedBox(
                                                        height: alturaArte,
                                                      ),
                                                    )
                                                  else
                                                    SizedBox(
                                                      height: alturaArte,
                                                    ),
                                                  Padding(
                                                    padding:
                                                        EdgeInsets.fromLTRB(
                                                          22,
                                                          0,
                                                          22,
                                                          folgaBase,
                                                        ),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        if (!tituloNaArte) ...[
                                                          _TituloTinta(
                                                            nomeLivroIdioma(
                                                              livro.nome,
                                                            ),
                                                            tamanho: 20,
                                                            largura: 168,
                                                            claro:
                                                                !claraCapitulo,
                                                          ),
                                                          _TituloTinta(
                                                            textos.capituloN(
                                                              capitulo,
                                                            ),
                                                            tamanho: 34,
                                                            largura: 272,
                                                            claro:
                                                                !claraCapitulo,
                                                          ),
                                                        ],
                                                        const SizedBox(
                                                          height: 14,
                                                        ),
                                                        for (final versiculo
                                                            in widget
                                                                .versiculos)
                                                          _blocoVersiculo(
                                                            versiculo,
                                                            clara:
                                                                claraCapitulo,
                                                          ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        )
                                      : Column(
                                          children: [
                                            for (final versiculo
                                                in widget.versiculos)
                                              _blocoVersiculo(versiculo),
                                          ],
                                        ),
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
                if (areaBase != null)
                  // Mesma textura impasto do capítulo, para a
                  // área dos botões não virar faixa lisa.
                  DecoratedBox(
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage('assets/capas/impasto-clara-1.webp'),
                        fit: BoxFit.cover,
                        alignment: Alignment.bottomCenter,
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        12,
                        20,
                        MediaQuery.paddingOf(context).bottom + 12,
                      ),
                      child: areaBase,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Folha de ferramentas do versículo tocado.
Future<void> _mostrarAcoesVersiculo(
  BuildContext context,
  Versiculo versiculo, {
  ShemaStore? store,
}) async {
  final marcacoes = BibliaMarcacoes.instancia;
  // Abre já; a folha atualiza quando as marcações acabarem de carregar.
  marcacoes.carregar();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (folha) => Vidro(
      cor: Color.lerp(ShemaColors.superficie, ShemaColors.dourado, 0.14)!,
      raio: const BorderRadius.vertical(top: Radius.circular(28)),
      alphaTopo: 0.97,
      alphaBase: 0.92,
      elevacao: 1.4,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      child: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: marcacoes,
          builder: (context, _) {
            final marcacao = marcacoes.de(versiculo);
            final comentarios = versiculo.temLivro
                ? comentariosDoVersiculo(
                    versiculo.livroCodigo,
                    versiculo.capitulo,
                    versiculo.numero,
                  )
                : const <ComentarioVersiculo>[];
            final largura = MediaQuery.sizeOf(context).width - 36;
            final colunas = largura > 560 ? 3 : 2;
            final acoes = <Widget>[
              _BotaoAcao(
                texto: textos.sublinhar,
                icone: Icons.format_underlined,
                ativo: marcacao?.sublinhado == true,
                onPressed: () => marcacoes.alternarSublinhado(versiculo),
              ),
              _BotaoAcao(
                texto: textos.favoritar,
                icone: marcacao?.favorito == true
                    ? Icons.star
                    : Icons.star_border,
                ativo: marcacao?.favorito == true,
                onPressed: () => marcacoes.alternarFavorito(versiculo),
              ),
              _BotaoAcao(
                texto: (marcacao?.nota.trim() ?? '').isEmpty
                    ? textos.escreverNota
                    : textos.editarNota,
                icone: Icons.edit_note,
                ativo: (marcacao?.nota.trim() ?? '').isNotEmpty,
                onPressed: () {
                  Navigator.of(folha).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => _NotaScreen(versiculo: versiculo),
                    ),
                  );
                },
              ),
              _BotaoAcao(
                texto: textos.copiarCitacao,
                icone: Icons.content_copy,
                onPressed: () async {
                  await copiarCitacao(versiculo.citacao);
                  if (folha.mounted) Navigator.of(folha).pop();
                  if (context.mounted) _avisar(context, textos.citacaoCopiada);
                },
              ),
              _BotaoAcao(
                texto: textos.arteVersiculo,
                icone: Icons.image_outlined,
                onPressed: () {
                  Navigator.of(folha).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          ArteVersiculosScreen(versiculos: [versiculo]),
                    ),
                  );
                },
              ),
              _BotaoAcao(
                texto: textos.partilharCitacao,
                icone: Icons.share,
                onPressed: () async {
                  Navigator.of(folha).pop();
                  final partilhou = await partilharCitacao(versiculo.citacao);
                  if (!partilhou) {
                    await copiarCitacao(versiculo.citacao);
                    if (context.mounted) {
                      _avisar(context, textos.citacaoCopiada);
                    }
                  }
                },
              ),
              _BotaoAcao(
                texto: textos.limparMarcacoes,
                icone: Icons.cleaning_services,
                onPressed: marcacao == null
                    ? null
                    : () => marcacoes.remover(marcacao),
              ),
            ];
            return ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.86,
              ),
              child: SingleChildScrollView(
                child: SizedBox(
                  width: largura,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              referenciaIdioma(versiculo.referencia),
                              style: estiloTitulo(
                                23,
                                cor: ShemaColors.douradoClaro,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.close, size: 28),
                            tooltip: textos.fechar,
                            onPressed: () => Navigator.of(folha).pop(),
                          ),
                        ],
                      ),
                      Text(
                        versiculo.texto.trim(),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16, height: 1.35),
                      ),
                      for (final comentario in comentarios) ...[
                        const SizedBox(height: 14),
                        _CardComentario(comentario: comentario),
                      ],
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (final cor in CorMarcacao.values)
                            _CirculoCor(
                              cor: corDaMarcacao(cor),
                              nome: cor.nome,
                              escolhido: marcacao?.cor == cor,
                              onTap: () => marcacoes.definirCor(
                                versiculo,
                                marcacao?.cor == cor ? null : cor,
                              ),
                            ),
                          _CirculoCor(
                            cor: ShemaColors.superficieAlta,
                            nome: textos.semCor,
                            escolhido: marcacao?.cor == null,
                            icone: Icons.block,
                            onTap: () => marcacoes.definirCor(versiculo, null),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      for (var i = 0; i < acoes.length; i += colunas) ...[
                        Row(
                          children: [
                            for (var j = i; j < i + colunas; j++) ...[
                              if (j > i) const SizedBox(width: 10),
                              Expanded(
                                child: j < acoes.length
                                    ? acoes[j]
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ],
                        ),
                        if (i + colunas < acoes.length)
                          const SizedBox(height: 10),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

/// Referência da seleção individual: versículos um a um, do
/// jeito que se cita — "Gênesis 1,1.3.5", atravessando capítulo
/// "Lucas 1,46.49; 2,7" e entre livros separados por "; ".
String referenciaDaSelecao(List<Versiculo> versiculos) {
  if (versiculos.isEmpty) return '';
  final partes = <String>[];
  String? livroAtual;
  int? capituloAtual;
  final numeros = <int>[];
  void fechar() {
    if (numeros.isEmpty) return;
    partes.add(
      '${(livroAtual ?? '').isEmpty ? '' : '${nomeLivroIdioma(livroAtual!)} '}'
      '$capituloAtual,${numeros.join('.')}',
    );
    numeros.clear();
  }

  for (final v in versiculos) {
    if (v.livroNome != livroAtual || v.capitulo != capituloAtual) {
      fechar();
      livroAtual = v.livroNome;
      capituloAtual = v.capitulo;
    }
    numeros.add(v.numero);
  }
  fechar();
  // Mesmo livro em capítulos seguidos: repete só capítulo,versículos.
  final resultado = <String>[];
  String? livroAnterior;
  for (final parte in partes) {
    final espaco = parte.lastIndexOf(' ');
    final livro = espaco < 0 ? '' : parte.substring(0, espaco);
    if (livro.isNotEmpty && livro == livroAnterior) {
      resultado.add(parte.substring(espaco + 1));
    } else {
      resultado.add(parte);
      livroAnterior = livro;
    }
  }
  return resultado.join('; ');
}

/// Folha da seleção: os comentários de todos os versículos
/// juntos, na ordem da leitura.
Future<void> _mostrarComentariosDaFaixa(
  BuildContext context,
  List<Versiculo> selecionados, {
  ShemaStore? store,
}) async {
  final faixa = [
    for (final versiculo in selecionados)
      if (versiculo.temLivro)
        (
          livro: versiculo.livroCodigo,
          capitulo: versiculo.capitulo,
          numero: versiculo.numero,
        ),
  ];
  final comentarios = comentariosDaSelecao(faixa);
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (folha) => Vidro(
      cor: Color.lerp(ShemaColors.superficie, ShemaColors.dourado, 0.14)!,
      raio: const BorderRadius.vertical(top: Radius.circular(28)),
      alphaTopo: 0.97,
      alphaBase: 0.92,
      elevacao: 1.4,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.86,
          ),
          child: SingleChildScrollView(
            child: SizedBox(
              width: MediaQuery.sizeOf(context).width - 36,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const SizedBox(width: 48),
                      Expanded(
                        child: Text(
                          referenciaDaSelecao(selecionados),
                          textAlign: TextAlign.center,
                          style: estiloTitulo(
                            23,
                            cor: ShemaColors.douradoClaro,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, size: 28),
                        tooltip: textos.fechar,
                        onPressed: () => Navigator.of(folha).pop(),
                      ),
                    ],
                  ),
                  if (comentarios.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 22),
                      child: Text(
                        textos.aindaSemComentario,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16.5, height: 1.4),
                      ),
                    ),
                  for (final comentario in comentarios) ...[
                    const SizedBox(height: 14),
                    _CardComentario(comentario: comentario),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Comentário da passagem na folha do versículo: chama, título,
/// texto e quem assina, direto sobre o fundo da folha, sem card
/// atrás (Cainã, 2026-12-22).
/// Arte estilizada dos versículos selecionados (Cainã,
/// 2026-12-27): SEM imagem/cena — só textura impasto de
/// fundo, moldura de pinceladas grossas, texto em destaque,
/// referência em tinta dourada e a marca VLD. Pronta para
/// Instagram (post e story) e WhatsApp pela folha de
/// partilha do Android, ou salva na galeria.
enum FormatoArteVersiculo { post, story, quadrado }

extension on FormatoArteVersiculo {
  String get rotulo => switch (this) {
    FormatoArteVersiculo.post => 'Post',
    FormatoArteVersiculo.story => 'Story',
    FormatoArteVersiculo.quadrado => textos.quadrado,
  };

  /// Altura lógica para 540 de largura; a imagem sai com o
  /// dobro (1080 de largura), tamanho cheio das redes.
  double get altura => switch (this) {
    FormatoArteVersiculo.post => 675,
    FormatoArteVersiculo.story => 960,
    FormatoArteVersiculo.quadrado => 540,
  };
}

/// Texturas da arte de compartilhar (Cainã, 2026-12-27):
/// nenhuma cena/imagem — só impasto puro. A padrão segue a
/// paleta do livro; a galeria troca apenas a textura.
enum _FundoArte {
  clara('assets/capas/impasto-clara-1.webp', false),
  azul('assets/capas/impasto-azul-1.webp', true),
  escura('assets/capas/impasto-escura-1.webp', true);

  const _FundoArte(this.asset, this.escuro);
  final String asset;
  final bool escuro;
}

class ArteVersiculosScreen extends StatefulWidget {
  const ArteVersiculosScreen({super.key, required this.versiculos});

  final List<Versiculo> versiculos;

  @override
  State<ArteVersiculosScreen> createState() => _ArteVersiculosScreenState();
}

class _ArteVersiculosScreenState extends State<ArteVersiculosScreen> {
  final _chaveArte = GlobalKey();
  FormatoArteVersiculo _formato = FormatoArteVersiculo.post;
  bool _ocupado = false;
  late _FundoArte _fundo = _fundoPadrao();

  _FundoArte _fundoPadrao() {
    return _FundoArte.clara;
  }

  String get _referencia => referenciaDaSelecao(widget.versiculos);

  String get _citacao =>
      '${widget.versiculos.map((v) => v.texto.trim()).join(' ')}'
      ' — $_referencia';

  Future<Uint8List?> _png() async {
    final fronteira =
        _chaveArte.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (fronteira == null) return null;
    final imagem = await fronteira.toImage(pixelRatio: 2);
    final dados = await imagem.toByteData(format: ui.ImageByteFormat.png);
    return dados?.buffer.asUint8List();
  }

  Future<void> _partilhar() async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    var ok = false;
    try {
      final png = await _png();
      if (png != null) {
        final dir = await getApplicationDocumentsDirectory();
        final arquivo = File(
          '${dir.path}/versiculo_${DateTime.now().millisecondsSinceEpoch}.png',
        );
        await arquivo.writeAsBytes(png);
        ok = await partilharImagemArte(arquivo.path, _citacao);
      }
    } catch (_) {
      ok = false;
    }
    if (mounted) {
      setState(() => _ocupado = false);
      if (!ok) _avisar(context, textos.naoConseguiPartilha);
    }
  }

  Future<void> _salvar() async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    final png = await _png();
    final ok =
        png != null &&
        await salvarImagemArte(png, 'versiculo-${_formato.name}.png');
    if (mounted) {
      setState(() => _ocupado = false);
      _avisar(
        context,
        ok ? textos.arteSalvaGaleria : textos.naoConseguiSalvarArte,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        seguroTopo: false,
        child: RolagemFlutuante(
          margem: 20,
          folgaTopoInicial: 90,
          folgaBaseInicial: 110,
          topo: Cabecalho(
            titulo: textos.arteVersiculo,
            centro: _TituloTinta(
              textos.arteVersiculo,
              tamanho: 24,
              largura: 230,
            ),
          ),
          builder: (context, folgaTopo, folgaBase) => SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, folgaTopo, 20, folgaBase),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: RepaintBoundary(
                      key: _chaveArte,
                      child: _ArteVersiculo(
                        versiculos: widget.versiculos,
                        referencia: _referencia,
                        formato: _formato,
                        fundo: _fundo,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    for (final formato in FormatoArteVersiculo.values) ...[
                      if (formato != FormatoArteVersiculo.values.first)
                        const SizedBox(width: 10),
                      Expanded(
                        child: _BotaoAcao(
                          texto: formato.rotulo,
                          icone: switch (formato) {
                            FormatoArteVersiculo.post => Icons.crop_portrait,
                            FormatoArteVersiculo.story => Icons.phone_iphone,
                            FormatoArteVersiculo.quadrado => Icons.crop_square,
                          },
                          ativo: _formato == formato,
                          onPressed: () => setState(() => _formato = formato),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 14),
                // Galeria só de texturas impasto: rolagem
                // horizontal de miniaturas, toque troca.
                SizedBox(
                  height: 84,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _FundoArte.values.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, i) {
                      final fundo = _FundoArte.values[i];
                      final escolhido = fundo == _fundo;
                      return GestureDetector(
                        onTap: () => setState(() => _fundo = fundo),
                        child: Container(
                          width: 67,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: escolhido
                                  ? ShemaColors.dourado
                                  : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(11),
                            child: Image.asset(fundo.asset, fit: BoxFit.cover),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: 14),
                BotaoPrincipal(
                  texto: textos.compartilharArte,
                  icone: Icons.ios_share,
                  altura: 58,
                  cor: ShemaColors.azulBarra,
                  onPressed: _ocupado ? null : _partilhar,
                ),
                SizedBox(height: 10),
                _BotaoAcao(
                  texto: textos.salvarGaleria,
                  icone: Icons.download,
                  onPressed: _ocupado ? null : _salvar,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A arte em si, no tamanho lógico do formato escolhido.
/// Sem imagem/cena (Cainã, 2026-12-27): só a textura
/// impasto preenchendo tudo e a moldura de pinceladas
/// grossas ao redor; o texto é o destaque.
class _ArteVersiculo extends StatelessWidget {
  const _ArteVersiculo({
    required this.versiculos,
    required this.referencia,
    required this.formato,
    required this.fundo,
  });

  final List<Versiculo> versiculos;
  final String referencia;
  final FormatoArteVersiculo formato;
  final _FundoArte fundo;

  @override
  Widget build(BuildContext context) {
    const largura = 540.0;
    final altura = formato.altura;
    final texto = versiculos.map((v) => v.texto.trim()).join(' ');
    // Fonte menor conforme o tamanho do texto: cabe inteiro,
    // sem corte, em qualquer formato.
    final fonte = switch (texto.length) {
      < 140 => 44.0,
      < 280 => 38.0,
      < 480 => 32.0,
      < 800 => 27.0,
      _ => 23.0,
    };
    final escuro = fundo.escuro;
    final corTexto = escuro ? ShemaColors.creme : ShemaColors.marfim;
    return SizedBox(
      width: largura,
      height: altura,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Só textura impasto, de ponta a ponta.
          Positioned.fill(child: Image.asset(fundo.asset, fit: BoxFit.cover)),
          // Véu suave: assenta a leitura sem esconder a
          // pincelada grossa da textura.
          ColoredBox(
            color: escuro ? const Color(0x2E000000) : const Color(0x2BFFF6E3),
          ),
          // Moldura de pinceladas grossas ao redor.
          Positioned.fill(child: _MolduraPinceladas(fundo: fundo)),
          Padding(
            padding: const EdgeInsets.fromLTRB(64, 64, 64, 56),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  referencia.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'ShemaSerif',
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.6,
                    color: escuro
                        ? const Color(0xFFFFC21F)
                        : ShemaColors.douradoClaro,
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: Center(
                    // Texto inteiro sempre, encolhendo se
                    // precisar — nunca cortado.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: largura - 128,
                        child: Text(
                          '“$texto”',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'ShemaSerif',
                            fontSize: fonte,
                            height: 1.36,
                            fontWeight: FontWeight.w700,
                            color: corTexto,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ClipOval(
                        child: Image.asset(
                          'assets/marca/logo-vld.png',
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Verbum Logos Dabar',
                        style: TextStyle(
                          fontFamily: 'ShemaSerif',
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          letterSpacing: .6,
                          color: corTexto,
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
    );
  }
}

/// Moldura da arte: anel da própria textura impasto em
/// cor contrastante (azul sobre o fundo claro; clara
/// dourada sobre o fundo escuro), com pinceladas grossas
/// por cima seguindo o contorno e um fio interno de tinta.
class _MolduraPinceladas extends StatelessWidget {
  const _MolduraPinceladas({required this.fundo});
  final _FundoArte fundo;

  @override
  Widget build(BuildContext context) {
    final escuro = fundo.escuro;
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipPath(
          clipper: const _AnelMolduraClipper(),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                escuro
                    ? 'assets/capas/impasto-clara-1.webp'
                    : 'assets/capas/impasto-azul-1.webp',
                fit: BoxFit.cover,
              ),
              ColoredBox(
                color: escuro
                    ? const Color(0x59D98E00)
                    : const Color(0x1AFFC21F),
              ),
            ],
          ),
        ),
        CustomPaint(painter: _MolduraPinceladasPainter(escuro: escuro)),
      ],
    );
  }
}

/// Anel da moldura: retângulo arredondado externo menos o
/// interno (even-odd), 32 de largura de pincelada.
class _AnelMolduraClipper extends CustomClipper<Path> {
  const _AnelMolduraClipper();

  @override
  Path getClip(Size size) => Path()
    ..fillType = PathFillType.evenOdd
    ..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(14, 14, size.width - 28, size.height - 28),
        const Radius.circular(28),
      ),
    )
    ..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(46, 46, size.width - 92, size.height - 92),
        const Radius.circular(18),
      ),
    );

  @override
  bool shouldReclip(_AnelMolduraClipper old) => false;
}

class _MolduraPinceladasPainter extends CustomPainter {
  const _MolduraPinceladasPainter({required this.escuro});
  final bool escuro;

  @override
  void paint(Canvas canvas, Size size) {
    // Fio interno de tinta dourada; as pinceladas grossas
    // são as da própria textura impasto do anel.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(52, 52, size.width - 104, size.height - 104),
        const Radius.circular(16),
      ),
      Paint()
        ..color = (escuro ? const Color(0xFFFFC21F) : const Color(0xFF8A5A00))
            .withValues(alpha: .8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
  }

  @override
  bool shouldRepaint(_MolduraPinceladasPainter old) => old.escuro != escuro;
}

class _CardComentario extends StatelessWidget {
  const _CardComentario({required this.comentario});

  final ComentarioVersiculo comentario;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const IconeComentarioVersiculo(tamanho: 27),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                comentario.titulo,
                style: estiloTitulo(20, cor: ShemaColors.douradoClaro),
              ),
            ),
            Text(
              comentario.referencia,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: ShemaColors.areia,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        Text(
          comentario.texto,
          textAlign: TextAlign.justify,
          style: const TextStyle(
            fontSize: 16.5,
            height: 1.48,
            color: ShemaColors.marfim,
          ),
        ),
        const SizedBox(height: 9),
        Text(
          comentario.autor,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.4,
            color: ShemaColors.douradoClaro,
          ),
        ),
      ],
    );
  }
}

class _CirculoCor extends StatelessWidget {
  const _CirculoCor({
    required this.cor,
    required this.nome,
    required this.escolhido,
    required this.onTap,
    this.icone,
  });

  final Color cor;
  final String nome;
  final bool escolhido;
  final VoidCallback onTap;
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: nome,
      child: Tooltip(
        message: nome,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          // Sem anel: o escolhido cresce um fio, acende o halo na
          // própria cor e mostra o check; os outros flutuam baixos.
          child: AnimatedScale(
            scale: escolhido ? 1.14 : 1,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            child: Container(
              width: 48,
              height: 48,
              decoration: decoracaoVidro(
                cor: cor,
                raio: BorderRadius.circular(999),
                alphaTopo: escolhido ? 1 : 0.94,
                alphaBase: escolhido ? 0.94 : 0.86,
                elevacao: escolhido ? 1.5 : 0.55,
              ),
              child: Icon(
                icone ?? (escolhido ? Icons.check : null),
                color: corTextoSobre(cor),
                size: 24,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BotaoAcao extends StatelessWidget {
  const _BotaoAcao({
    required this.texto,
    required this.icone,
    required this.onPressed,
    this.ativo = false,
  });

  final String texto;
  final IconData icone;
  final VoidCallback? onPressed;
  final bool ativo;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      // Ativo acende dourado vivo; inativo é vidro escuro flutuante.
      child: _BotaoVidro(
        texto: texto,
        icone: icone,
        onPressed: onPressed,
        cor: ativo ? ShemaColors.dourado : ShemaColors.superficieAlta,
        frente: ativo ? ShemaColors.tinta : ShemaColors.marfim,
      ),
    );
  }
}

/// Botão secundário preenchido de vidro, sem borda: pílula
/// translúcida com sombra macia na própria cor. Desligado apaga o
/// vidro e o texto, sem perder o lugar.
class _BotaoVidro extends StatelessWidget {
  const _BotaoVidro({
    required this.texto,
    required this.onPressed,
    required this.cor,
    required this.frente,
    this.icone,
  });

  final String texto;
  final VoidCallback? onPressed;
  final Color cor;
  final Color frente;
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    final ativo = onPressed != null;
    final frenteEfetiva = ativo ? frente : frente.withValues(alpha: 0.45);
    return Semantics(
      button: true,
      enabled: ativo,
      child: Vidro(
        cor: cor,
        raio: BorderRadius.circular(999),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        onTap: onPressed,
        alphaTopo: ativo ? 0.96 : 0.42,
        alphaBase: ativo ? 0.88 : 0.34,
        elevacao: ativo ? 0.85 : 0.3,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icone != null) ...[
              Icon(icone, size: 22, color: frenteEfetiva),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  texto,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                    color: frenteEfetiva,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Escrever no versículo: nota guardada junto dele.
class _NotaScreen extends StatefulWidget {
  const _NotaScreen({required this.versiculo});
  final Versiculo versiculo;

  @override
  State<_NotaScreen> createState() => _NotaScreenState();
}

class _NotaScreenState extends State<_NotaScreen> {
  late final TextEditingController _controlador = TextEditingController(
    text: BibliaMarcacoes.instancia.de(widget.versiculo)?.nota ?? '',
  );

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  void _salvar(String nota) {
    final mensageiro = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    BibliaMarcacoes.instancia.definirNota(widget.versiculo, nota);
    mensageiro.showSnackBar(
      SnackBar(
        content: Text(
          nota.trim().isEmpty ? textos.notaApagada : textos.notaSalva,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tinhaNota = _controlador.text.trim().isNotEmpty;
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelVinho,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Cabecalho(
                titulo: textos.notaDe(
                  referenciaIdioma(widget.versiculo.referencia),
                ),
              ),
              // Versículo direto sobre o fundo, sem card atrás.
              Text(
                widget.versiculo.texto.trim(),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 16.5, height: 1.4),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TextField(
                  controller: _controlador,
                  autofocus: true,
                  expands: true,
                  maxLines: null,
                  textAlignVertical: TextAlignVertical.top,
                  style: TextStyle(fontSize: 17, height: 1.4),
                  decoration: _decoracaoCampo(textos.escrevaNota),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (tinhaNota) ...[
                    Expanded(
                      child: SizedBox(
                        height: 56,
                        child: _BotaoVidro(
                          texto: textos.apagarNota,
                          icone: Icons.delete_outline,
                          onPressed: () => _salvar(''),
                          cor: ShemaColors.tijolo,
                          frente: corTextoSobre(ShemaColors.tijolo),
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                  ],
                  Expanded(
                    child: BotaoPrincipal(
                      texto: textos.salvarNota,
                      icone: Icons.check,
                      altura: 56,
                      cor: ShemaColors.dourado,
                      onPressed: () => _salvar(_controlador.text),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Busca por palavra ou referência ("amor", "Lucas 1,5", "Sl 23").
class _BuscaBibliaScreen extends StatefulWidget {
  const _BuscaBibliaScreen({this.store});
  final ShemaStore? store;

  @override
  State<_BuscaBibliaScreen> createState() => _BuscaBibliaScreenState();
}

class _BuscaBibliaScreenState extends State<_BuscaBibliaScreen> {
  final _controlador = TextEditingController();
  List<Versiculo>? _resultados;
  int _total = 0;
  bool _ehReferencia = false;
  String _termo = '';
  int _pagina = 0;
  bool _buscando = false;

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  Future<void> _buscar() async {
    final termo = _controlador.text.trim();
    if (termo.isEmpty || _buscando) return;
    setState(() => _buscando = true);
    final biblia = await Biblia.carregar();
    final referencia = termo.contains(RegExp(r'\d'))
        ? biblia.resolver(termo)
        : const <Versiculo>[];
    if (!mounted) return;
    setState(() {
      _buscando = false;
      _termo = termo;
      _pagina = 0;
      if (referencia.isNotEmpty) {
        _ehReferencia = true;
        _resultados = referencia;
        _total = referencia.length;
      } else {
        _ehReferencia = false;
        final busca = biblia.buscarTexto(termo);
        _resultados = busca.versiculos;
        _total = busca.total;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final resultados = _resultados;
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelAzul,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Cabecalho(
                titulo: textos.buscarNaBiblia,
                centro: _TituloTinta(
                  textos.buscarNaBiblia,
                  tamanho: 24,
                  largura: 240,
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controlador,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _buscar(),
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: _decoracaoCampo(textos.palavraOuReferencia),
                    ),
                  ),
                  SizedBox(width: 10),
                  SizedBox(
                    width: 118,
                    child: BotaoPrincipal(
                      texto: textos.buscar,
                      icone: Icons.search,
                      altura: 56,
                      cor: ShemaColors.dourado,
                      onPressed: _buscando ? null : _buscar,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: resultados == null
                    ? _Vazio(icone: Icons.search, texto: textos.oQueProcura)
                    : resultados.isEmpty
                    ? _Vazio(
                        icone: Icons.search_off,
                        texto: textos.nadaEncontrado,
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _ehReferencia
                                ? textos.referenciaVersiculos(_total)
                                : textos.resultadosBusca(
                                    _total,
                                    resultados.length,
                                  ),
                            style: estiloTitulo(
                              20,
                              cor: ShemaColors.douradoClaro,
                            ),
                          ),
                          SizedBox(height: 10),
                          if (_ehReferencia) ...[
                            BotaoPrincipal(
                              texto: textos.lerReferencia,
                              icone: Icons.menu_book,
                              altura: 52,
                              cor: ShemaColors.azul,
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => LeituraBibliaScreen(
                                    titulo: _termo,
                                    versiculos: resultados,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, limites) {
                                const alturaCard = 92.0;
                                final porPagina = math.max(
                                  1,
                                  ((limites.maxHeight - 160 + 8) /
                                          (alturaCard + 8))
                                      .floor(),
                                );
                                final paginas = math.max(
                                  1,
                                  (resultados.length / porPagina).ceil(),
                                );
                                final pagina = _pagina.clamp(0, paginas - 1);
                                final visiveis = resultados
                                    .skip(pagina * porPagina)
                                    .take(porPagina)
                                    .toList();
                                return Column(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        children: [
                                          for (final versiculo in visiveis)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: 8,
                                              ),
                                              child: SizedBox(
                                                height: alturaCard,
                                                child: ShemaCard(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 14,
                                                        vertical: 10,
                                                      ),
                                                  onTap: () => _abrirVersiculo(
                                                    context,
                                                    versiculo,
                                                    store: widget.store,
                                                  ),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Text(
                                                        referenciaIdioma(
                                                          versiculo.referencia,
                                                        ),
                                                        style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w900,
                                                          fontSize: 15.5,
                                                          color: ShemaColors
                                                              .douradoClaro,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 3),
                                                      Text(
                                                        versiculo.texto.trim(),
                                                        maxLines: 2,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                          fontSize: 15,
                                                          height: 1.3,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    _paginador(
                                      pagina: pagina,
                                      total: paginas,
                                      aoMudar: (p) =>
                                          setState(() => _pagina = p),
                                    ),
                                  ],
                                );
                              },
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

enum _FiltroMarcacoes { todas, favoritos, notas, marcadas }

/// Marcações, favoritos e notas, paginados. Tocar volta ao versículo.
class _MarcacoesScreen extends StatefulWidget {
  const _MarcacoesScreen({this.store});
  final ShemaStore? store;

  @override
  State<_MarcacoesScreen> createState() => _MarcacoesScreenState();
}

class _MarcacoesScreenState extends State<_MarcacoesScreen> {
  _FiltroMarcacoes _filtro = _FiltroMarcacoes.todas;
  int _pagina = 0;

  /// Mesma regra dos Cantos: filtros escondidos, botão redondo
  /// embaixo à esquerda mostra/esconde no topo abaixo do título.
  bool _filtrosVisiveis = false;

  @override
  void initState() {
    super.initState();
    BibliaMarcacoes.instancia.carregar();
  }

  @override
  Widget build(BuildContext context) {
    final marcacoes = BibliaMarcacoes.instancia;
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelVinho,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Cabecalho(
                    titulo: textos.marcacoes,
                    centro: _TituloTinta(
                      textos.marcacoes,
                      tamanho: 24,
                      largura: 190,
                    ),
                  ),
                  if (_filtrosVisiveis) ...[
                    Row(
                      children: [
                        for (final (filtro, rotulo) in [
                          (_FiltroMarcacoes.todas, textos.todas),
                          (_FiltroMarcacoes.favoritos, textos.favoritos),
                          (_FiltroMarcacoes.notas, textos.notas),
                          (_FiltroMarcacoes.marcadas, textos.marcadas),
                        ]) ...[
                          if (filtro != _FiltroMarcacoes.todas)
                            const SizedBox(width: 8),
                          Expanded(
                            child: SizedBox(
                              height: 46,
                              // Escolhido dourado vivo com halo; os outros,
                              // vidro escuro — seleção sem anel.
                              child: _BotaoVidro(
                                texto: rotulo,
                                onPressed: () => setState(() {
                                  _filtro = filtro;
                                  _pagina = 0;
                                }),
                                cor: _filtro == filtro
                                    ? ShemaColors.dourado
                                    : ShemaColors.superficieAlta,
                                frente: _filtro == filtro
                                    ? ShemaColors.tinta
                                    : ShemaColors.marfim,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  Expanded(
                    child: ListenableBuilder(
                      listenable: marcacoes,
                      builder: (context, _) {
                        final lista = switch (_filtro) {
                          _FiltroMarcacoes.todas => marcacoes.todas,
                          _FiltroMarcacoes.favoritos => marcacoes.favoritos,
                          _FiltroMarcacoes.notas => marcacoes.comNota,
                          _FiltroMarcacoes.marcadas => marcacoes.marcadas,
                        };
                        if (lista.isEmpty) {
                          return _Vazio(
                            icone: Icons.bookmark_border,
                            texto: switch (_filtro) {
                              _FiltroMarcacoes.favoritos => textos.semFavoritos,
                              _FiltroMarcacoes.notas => textos.semNotas,
                              _ => textos.semMarcacoes,
                            },
                          );
                        }
                        return LayoutBuilder(
                          builder: (context, limites) {
                            const alturaCard = 116.0;
                            final porPagina = math.max(
                              1,
                              ((limites.maxHeight - 160 + 8) / (alturaCard + 8))
                                  .floor(),
                            );
                            final paginas = math.max(
                              1,
                              (lista.length / porPagina).ceil(),
                            );
                            final pagina = _pagina.clamp(0, paginas - 1);
                            final visiveis = lista
                                .skip(pagina * porPagina)
                                .take(porPagina)
                                .toList();
                            return Column(
                              children: [
                                Expanded(
                                  child: Column(
                                    children: [
                                      for (final marcacao in visiveis)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 8,
                                          ),
                                          child: SizedBox(
                                            height: alturaCard,
                                            child: ShemaCard(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                    14,
                                                    10,
                                                    6,
                                                    10,
                                                  ),
                                              onTap: () => _abrirVersiculo(
                                                context,
                                                marcacao.versiculo,
                                                store: widget.store,
                                              ),
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Row(
                                                          children: [
                                                            if (marcacao.cor !=
                                                                null) ...[
                                                              Container(
                                                                width: 14,
                                                                height: 14,
                                                                decoration: BoxDecoration(
                                                                  color:
                                                                      corDaMarcacao(
                                                                        marcacao
                                                                            .cor!,
                                                                      ),
                                                                  shape: BoxShape
                                                                      .circle,
                                                                  boxShadow: [
                                                                    BoxShadow(
                                                                      color: corDaMarcacao(
                                                                        marcacao
                                                                            .cor!,
                                                                      ).withValues(alpha: 0.65),
                                                                      blurRadius:
                                                                          7,
                                                                      spreadRadius:
                                                                          1,
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                              const SizedBox(
                                                                width: 7,
                                                              ),
                                                            ],
                                                            Flexible(
                                                              child: Text(
                                                                marcacao
                                                                    .referencia,
                                                                maxLines: 1,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                style: TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w900,
                                                                  fontSize:
                                                                      15.5,
                                                                  color: ShemaColors
                                                                      .douradoClaro,
                                                                  decoration:
                                                                      marcacao
                                                                          .sublinhado
                                                                      ? TextDecoration
                                                                            .underline
                                                                      : null,
                                                                  decorationColor:
                                                                      ShemaColors
                                                                          .douradoClaro,
                                                                  decorationThickness:
                                                                      2,
                                                                ),
                                                              ),
                                                            ),
                                                            if (marcacao
                                                                .favorito)
                                                              const Padding(
                                                                padding:
                                                                    EdgeInsets.only(
                                                                      left: 6,
                                                                    ),
                                                                child: Icon(
                                                                  Icons.star,
                                                                  size: 18,
                                                                  color: ShemaColors
                                                                      .dourado,
                                                                ),
                                                              ),
                                                          ],
                                                        ),
                                                        const SizedBox(
                                                          height: 3,
                                                        ),
                                                        Text(
                                                          marcacao.texto.trim(),
                                                          maxLines: 2,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style:
                                                              const TextStyle(
                                                                fontSize: 14.5,
                                                                height: 1.28,
                                                              ),
                                                        ),
                                                        if (marcacao.nota
                                                            .trim()
                                                            .isNotEmpty)
                                                          Padding(
                                                            padding:
                                                                const EdgeInsets.only(
                                                                  top: 3,
                                                                ),
                                                            child: Text(
                                                              marcacao.nota
                                                                  .trim(),
                                                              maxLines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style: const TextStyle(
                                                                fontSize: 14,
                                                                fontStyle:
                                                                    FontStyle
                                                                        .italic,
                                                                color:
                                                                    ShemaColors
                                                                        .areia,
                                                              ),
                                                            ),
                                                          ),
                                                      ],
                                                    ),
                                                  ),
                                                  IconButton(
                                                    icon: Icon(
                                                      Icons.delete_outline,
                                                      size: 25,
                                                    ),
                                                    tooltip:
                                                        textos.apagarMarcacao,
                                                    onPressed: () {
                                                      marcacoes.remover(
                                                        marcacao,
                                                      );
                                                      _avisar(
                                                        context,
                                                        textos.marcacaoApagada,
                                                      );
                                                    },
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                _paginador(
                                  pagina: pagina,
                                  total: paginas,
                                  aoMudar: (p) => setState(() => _pagina = p),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 18,
              bottom:
                  baseBotoesFlutuantes + MediaQuery.paddingOf(context).bottom,
              child: BotaoFiltrosRedondo(
                visiveis: _filtrosVisiveis,
                onTap: () =>
                    setState(() => _filtrosVisiveis = !_filtrosVisiveis),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Histórico de leitura: continuar de onde parou, capítulo a capítulo.
class _HistoricoScreen extends StatefulWidget {
  const _HistoricoScreen({this.store});
  final ShemaStore? store;

  @override
  State<_HistoricoScreen> createState() => _HistoricoScreenState();
}

class _HistoricoScreenState extends State<_HistoricoScreen> {
  int _pagina = 0;

  @override
  void initState() {
    super.initState();
    BibliaMarcacoes.instancia.carregar();
  }

  Future<void> _limpar() async {
    final marcacoes = BibliaMarcacoes.instancia;
    final limpar = await showDialog<bool>(
      context: context,
      builder: (context) => ModalDabar(
        titulo: textos.limparHistoricoPergunta,
        icone: Icons.delete_sweep_outlined,
        corIcone: ShemaColors.tijolo,
        acoes: [
          BotaoPrincipal(
            texto: textos.limpar,
            icone: Icons.delete_outline,
            altura: 54,
            cor: ShemaColors.tijolo,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          SizedBox(height: 6),
          Center(
            child: BotaoModalTexto(
              texto: textos.voltar,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ),
        ],
      ),
    );
    if (limpar == true) await marcacoes.limparHistorico();
  }

  @override
  Widget build(BuildContext context) {
    final marcacoes = BibliaMarcacoes.instancia;
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelOliva,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListenableBuilder(
                listenable: marcacoes,
                builder: (context, _) => Cabecalho(
                  titulo: textos.historico,
                  centro: _TituloTinta(
                    textos.historico,
                    tamanho: 24,
                    largura: 190,
                  ),
                  acao: marcacoes.historico.isEmpty
                      ? null
                      : IconButton(
                          icon: Icon(Icons.delete_sweep, size: 28),
                          tooltip: textos.limparHistorico,
                          onPressed: _limpar,
                        ),
                ),
              ),
              Expanded(
                child: ListenableBuilder(
                  listenable: marcacoes,
                  builder: (context, _) {
                    final historico = marcacoes.historico;
                    if (historico.isEmpty) {
                      return _Vazio(
                        icone: Icons.history,
                        texto: textos.semLeiturasAinda,
                      );
                    }
                    return LayoutBuilder(
                      builder: (context, limites) {
                        const alturaCard = 80.0;
                        final porPagina = math.max(
                          1,
                          ((limites.maxHeight - 160 + 8) / (alturaCard + 8))
                              .floor(),
                        );
                        final paginas = math.max(
                          1,
                          (historico.length / porPagina).ceil(),
                        );
                        final pagina = _pagina.clamp(0, paginas - 1);
                        final visiveis = historico
                            .skip(pagina * porPagina)
                            .take(porPagina)
                            .toList();
                        return Column(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  for (final registro in visiveis)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: SizedBox(
                                        height: alturaCard,
                                        child: ShemaCard(
                                          padding: const EdgeInsets.fromLTRB(
                                            14,
                                            10,
                                            6,
                                            10,
                                          ),
                                          onTap: () => _abrirVersiculo(
                                            context,
                                            Versiculo(
                                              registro.capitulo,
                                              registro.versiculo,
                                              '',
                                              livroCodigo: registro.livroCodigo,
                                              livroNome: registro.livroNome,
                                            ),
                                            store: widget.store,
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(
                                                Icons.menu_book,
                                                size: 30,
                                                color: ShemaColors.douradoClaro,
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Text(
                                                      referenciaIdioma(
                                                        registro.titulo,
                                                      ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: estiloTitulo(19),
                                                    ),
                                                    Text(
                                                      textos.versiculoN(
                                                        registro.versiculo,
                                                      ),
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        color:
                                                            ShemaColors.areia,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              IconButton(
                                                icon: Icon(
                                                  Icons.close,
                                                  size: 25,
                                                ),
                                                tooltip: textos.tirarHistorico,
                                                onPressed: () => marcacoes
                                                    .removerDoHistorico(
                                                      registro,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            _paginador(
                              pagina: pagina,
                              total: paginas,
                              aoMudar: (p) => setState(() => _pagina = p),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CreditosScreen extends StatelessWidget {
  const CreditosScreen({super.key});

  List<(String, String)> get _itens => [
    (textos.creditosBibliaTitulo, textos.creditosBiblia),
    (textos.creditosLiturgiaTitulo, textos.creditosLiturgia),
    (textos.creditosCantosTitulo, textos.creditosCantos),
    (textos.creditosImagensTitulo, textos.creditosImagens),
    (textos.creditosComentariosTitulo, textos.creditosComentarios),
    (textos.creditosSonsTitulo, textos.creditosSons),
  ];

  @override
  Widget build(BuildContext context) {
    final baixa = MediaQuery.sizeOf(context).height < 520;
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
                    for (final (titulo, texto) in _itens)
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
  }
}

/// Escolha da leitura na Bíblia: livro, capítulo, versículos, com
/// trechos de vários capítulos e livros na mesma leitura.
/// Devolve referência e texto completos.
class EscolhaLeitura {
  const EscolhaLeitura(this.referencia, this.texto);
  final String referencia;
  final String texto;
}

class EscolherLeituraScreen extends StatefulWidget {
  const EscolherLeituraScreen({super.key});

  @override
  State<EscolherLeituraScreen> createState() => _EscolherLeituraScreenState();
}

class _EscolherLeituraScreenState extends State<EscolherLeituraScreen> {
  int _pagina = 0;
  final _selecao = SelecaoLeitura();
  late final Future<Biblia> _biblia = Biblia.carregar();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelAzul,
        child: Padding(
          padding: EdgeInsets.fromLTRB(18, 8, 18, 18),
          child: Column(
            children: [
              Cabecalho(
                titulo: textos.escolherLeitura,
                centro: _TituloTinta(
                  textos.escolherLeitura,
                  tamanho: 24,
                  largura: 240,
                ),
              ),
              if (!_selecao.vazia) ...[
                Selo(
                  texto: referenciaIdioma(_selecao.referencia),
                  cor: ShemaColors.dourado,
                  icone: Icons.bookmark,
                ),
                const SizedBox(height: 10),
              ],
              Expanded(
                child: FutureBuilder<Biblia>(
                  future: _biblia,
                  builder: (context, foto) {
                    if (!foto.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final livros = foto.data!.livros;
                    return LayoutBuilder(
                      builder: (context, limites) {
                        final colunas = limites.maxWidth > 560 ? 4 : 2;
                        final larguraCelula =
                            (limites.maxWidth - (colunas - 1) * 8) / colunas;
                        final alturaCelula = larguraCelula / 2.6;
                        final linhas =
                            ((limites.maxHeight - 160 + 8) / (alturaCelula + 8))
                                .floor()
                                .clamp(1, 12);
                        final porPagina = colunas * linhas;
                        final paginas = (livros.length / porPagina).ceil();
                        final pagina = _pagina.clamp(0, paginas - 1);
                        final visiveis = livros
                            .skip(pagina * porPagina)
                            .take(porPagina)
                            .toList();
                        return Column(
                          children: [
                            Expanded(
                              child: GridView.count(
                                crossAxisCount: colunas,
                                mainAxisSpacing: 8,
                                crossAxisSpacing: 8,
                                childAspectRatio: 2.6,
                                physics: const NeverScrollableScrollPhysics(),
                                children: [
                                  for (final livro in visiveis)
                                    ShemaCard(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 4,
                                      ),
                                      onTap: () async {
                                        final escolha =
                                            await Navigator.of(
                                              context,
                                            ).push<EscolhaLeitura>(
                                              MaterialPageRoute<EscolhaLeitura>(
                                                builder: (_) =>
                                                    _EscolherCapituloScreen(
                                                      livro: livro,
                                                      selecao: _selecao,
                                                    ),
                                              ),
                                            );
                                        if (!context.mounted) return;
                                        if (escolha != null &&
                                            escolha.referencia.isNotEmpty) {
                                          Navigator.of(context).pop(escolha);
                                        } else {
                                          // "Outro trecho": volta aos livros
                                          // com o que já foi escolhido.
                                          setState(() {});
                                        }
                                      },
                                      child: Row(
                                        children: [
                                          Selo(texto: livro.abrev),
                                          const SizedBox(width: 9),
                                          Expanded(
                                            child: Text(
                                              nomeLivroIdioma(livro.nome),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w900,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            _paginador(
                              pagina: pagina,
                              total: paginas,
                              aoMudar: (p) => setState(() => _pagina = p),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EscolherCapituloScreen extends StatefulWidget {
  const _EscolherCapituloScreen({required this.livro, required this.selecao});
  final LivroBiblia livro;
  final SelecaoLeitura selecao;

  @override
  State<_EscolherCapituloScreen> createState() =>
      _EscolherCapituloScreenState();
}

class _EscolherCapituloScreenState extends State<_EscolherCapituloScreen> {
  int _pagina = 0;

  @override
  Widget build(BuildContext context) {
    final total = widget.livro.capitulos.length;
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelAzul,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
          child: Column(
            children: [
              Cabecalho(
                titulo: nomeLivroIdioma(widget.livro.nome),
                centro: _TituloTinta(
                  nomeLivroIdioma(widget.livro.nome),
                  tamanho: 24,
                  largura: 190,
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, limites) {
                    final colunas = limites.maxWidth > 560 ? 10 : 5;
                    final celula =
                        (limites.maxWidth - (colunas - 1) * 8) / colunas;
                    final linhas = ((limites.maxHeight + 8) / (celula + 8))
                        .floor()
                        .clamp(1, 10);
                    final porPagina = colunas * linhas;
                    final paginas = (total / porPagina).ceil();
                    final pagina = _pagina.clamp(0, paginas - 1);
                    final inicio = pagina * porPagina;
                    final fim = math.min(total, inicio + porPagina);
                    return Column(
                      children: [
                        Expanded(
                          child: GridView.count(
                            crossAxisCount: colunas,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                            physics: const NeverScrollableScrollPhysics(),
                            children: [
                              for (var c = inicio; c < fim; c++)
                                ShemaCard(
                                  padding: EdgeInsets.zero,
                                  onTap: () async {
                                    final escolha = await Navigator.of(context)
                                        .push<EscolhaLeitura>(
                                          MaterialPageRoute<EscolhaLeitura>(
                                            builder: (_) =>
                                                _EscolherVersiculosScreen(
                                                  livro: widget.livro,
                                                  capitulo: c + 1,
                                                  selecao: widget.selecao,
                                                ),
                                          ),
                                        );
                                    if (escolha != null && context.mounted) {
                                      Navigator.of(context).pop(escolha);
                                    }
                                  },
                                  child: Center(
                                    child: _NumeroTinta(c + 1, altura: 30),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        _paginador(
                          pagina: pagina,
                          total: paginas,
                          aoMudar: (p) => setState(() => _pagina = p),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EscolherVersiculosScreen extends StatefulWidget {
  const _EscolherVersiculosScreen({
    required this.livro,
    required this.capitulo,
    required this.selecao,
  });
  final LivroBiblia livro;
  final int capitulo;
  final SelecaoLeitura selecao;

  @override
  State<_EscolherVersiculosScreen> createState() =>
      _EscolherVersiculosScreenState();
}

class _EscolherVersiculosScreenState extends State<_EscolherVersiculosScreen> {
  final _escolhidos = <int>{};
  final _rolagem = ScrollController();
  late int _capitulo = widget.capitulo;

  @override
  void dispose() {
    _rolagem.dispose();
    super.dispose();
  }

  TrechoLeitura get _trechoAtual {
    final versiculos = widget.livro.versiculosDoCapitulo(_capitulo);
    return TrechoLeitura(
      livroAbrev: widget.livro.abrev,
      capitulo: _capitulo,
      textos: {
        for (final v in versiculos)
          if (_escolhidos.contains(v.numero)) v.numero: v.texto,
      },
    );
  }

  /// Referência de tudo, incluindo o capítulo aberto agora.
  String get _referencia {
    final previa = SelecaoLeitura()
      ..trechos.addAll([
        for (final t in widget.selecao.trechos)
          TrechoLeitura(
            livroAbrev: t.livroAbrev,
            capitulo: t.capitulo,
            textos: Map.of(t.textos),
          ),
      ])
      ..adicionar(_trechoAtual);
    return previa.referencia;
  }

  bool get _temAlgo => _escolhidos.isNotEmpty || !widget.selecao.vazia;

  void _guardarTrecho() {
    widget.selecao.adicionar(_trechoAtual);
    _escolhidos.clear();
  }

  void _mudarCapitulo(int capitulo) {
    setState(() {
      _guardarTrecho();
      _capitulo = capitulo;
    });
    if (_rolagem.hasClients) _rolagem.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final versiculos = widget.livro.versiculosDoCapitulo(_capitulo);
    return Scaffold(
      body: FundoShema(
        corCeu: ShemaColors.pastelAzul,
        seguroTopo: false,
        child: RolagemFlutuante(
          margem: 20,
          folgaTopoInicial: 110,
          folgaBaseInicial: 160,
          topo: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Cabecalho(
                titulo: '${nomeLivroIdioma(widget.livro.nome)} $_capitulo',
                centro: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _TituloTinta(
                      nomeLivroIdioma(widget.livro.nome),
                      tamanho: 22,
                      largura: 150,
                    ),
                    const SizedBox(width: 8),
                    _NumeroTinta(_capitulo, altura: 34),
                  ],
                ),
              ),
              if (!widget.selecao.vazia) ...[
                Selo(
                  texto: referenciaIdioma(widget.selecao.referencia),
                  cor: ShemaColors.dourado,
                  icone: Icons.bookmark,
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
          base: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _BotaoVidro(
                      texto: textos.capituloAnterior,
                      icone: Icons.chevron_left,
                      onPressed: _capitulo > 1
                          ? () => _mudarCapitulo(_capitulo - 1)
                          : null,
                      cor: ShemaColors.superficieAlta,
                      frente: ShemaColors.marfim,
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: _BotaoVidro(
                      texto: textos.capituloSeguinte,
                      icone: Icons.chevron_right,
                      onPressed: _capitulo < widget.livro.capitulos.length
                          ? () => _mudarCapitulo(_capitulo + 1)
                          : null,
                      cor: ShemaColors.superficieAlta,
                      frente: ShemaColors.marfim,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: BotaoPrincipal(
                      texto: textos.outroTrecho,
                      icone: Icons.add,
                      altura: 54,
                      cor: ShemaColors.azul,
                      onPressed: _temAlgo
                          ? () {
                              _guardarTrecho();
                              // Referência vazia = voltar aos livros
                              // para escolher outro trecho.
                              Navigator.of(context)
                                  .pop(const EscolhaLeitura('', ''));
                            }
                          : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: BotaoPrincipal(
                      texto: _temAlgo
                          ? textos.confirmarReferencia(
                              referenciaIdioma(_referencia),
                            )
                          : textos.toqueVersiculos,
                      icone: Icons.check,
                      altura: 54,
                      cor: ShemaColors.dourado,
                      onPressed: _temAlgo
                          ? () {
                              _guardarTrecho();
                              Navigator.of(context).pop(
                                EscolhaLeitura(
                                  referenciaIdioma(widget.selecao.referencia),
                                  widget.selecao.texto,
                                ),
                              );
                            }
                          : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
          builder: (context, folgaTopo, folgaBase) => ListView(
            controller: _rolagem,
            padding: EdgeInsets.fromLTRB(20, folgaTopo, 20, folgaBase),
            children: [
              // Texto direto sobre o fundo, sem card atrás.
              Column(
                children: [
                  for (final versiculo in versiculos)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          key: Key('versiculo-${versiculo.numero}'),
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => setState(() {
                            if (!_escolhidos.remove(versiculo.numero)) {
                              _escolhidos.add(versiculo.numero);
                            }
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            // Sem anel: escolhido acende em vidro
                            // dourado com halo e ganha o check no
                            // fim do versículo.
                            decoration: _escolhidos.contains(versiculo.numero)
                                ? decoracaoVidro(
                                    cor: Color.lerp(
                                      ShemaColors.dourado,
                                      ShemaColors.noite,
                                      0.38,
                                    )!,
                                    raio: BorderRadius.circular(16),
                                    alphaTopo: 0.94,
                                    alphaBase: 0.84,
                                    elevacao: 1.1,
                                  )
                                : BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                            child: RichText(
                              textAlign: TextAlign.justify,
                              text: TextSpan(
                                style: const TextStyle(
                                  fontFamily: 'Roboto',
                                  color: ShemaColors.marfim,
                                  fontSize: 17,
                                  height: 1.45,
                                ),
                                children: [
                                  TextSpan(
                                    text: '${versiculo.numero} ',
                                    style: const TextStyle(
                                      color: ShemaColors.douradoClaro,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13,
                                    ),
                                  ),
                                  TextSpan(text: versiculo.texto.trim()),
                                  if (_escolhidos.contains(
                                    versiculo.numero,
                                  )) ...[
                                    const TextSpan(text: ' '),
                                    const WidgetSpan(
                                      alignment: PlaceholderAlignment.middle,
                                      child: Icon(
                                        Icons.check_circle,
                                        size: 19,
                                        color: ShemaColors.douradoClaro,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
