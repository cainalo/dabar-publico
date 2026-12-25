/// Estado local do Dabar público: só preferências de leitura e
/// oração no aparelho. Sem conta, sem dados pessoais.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Uma novidade da versão, como vem do NOVIDADES.md copiado para
/// o corpo da release (`Título | descrição | print`). Guardada no
/// perfil ao baixar a atualização, para o tour da primeira
/// abertura funcionar mesmo sem internet.
class NovidadeAtualizacao {
  const NovidadeAtualizacao({
    required this.titulo,
    this.descricao = '',
    this.imagem = '',
  });

  final String titulo;
  final String descricao;

  /// Print da tela nova: caminho de asset (`assets/novidades/...`,
  /// embutido na versão nova e buscado no GitHub pela versão antiga
  /// na prévia) ou URL https. Vazio usa arte da casa de reserva.
  final String imagem;

  Map<String, dynamic> toJson() => {
    'titulo': titulo,
    'descricao': descricao,
    'imagem': imagem,
  };

  static NovidadeAtualizacao fromJson(Map<String, dynamic> j) =>
      NovidadeAtualizacao(
        titulo: j['titulo'] as String? ?? '',
        descricao: j['descricao'] as String? ?? '',
        imagem: j['imagem'] as String? ?? '',
      );

  @override
  bool operator ==(Object other) =>
      other is NovidadeAtualizacao &&
      other.titulo == titulo &&
      other.descricao == descricao &&
      other.imagem == imagem;

  @override
  int get hashCode => Object.hash(titulo, descricao, imagem);
}

class Perfil {
  Perfil({
    this.nome = '',
    this.somLigado = true,
    this.vozPerfil = 'serena',
    this.vozAparelho = '',
    this.vozAutomaticaTerco = false,
    this.tercoConjunto = '',
    this.tercoPasso = 0,
    this.tercoIdioma = 'portugues',
    this.versaoVista = '',
    this.tourPendenteVersao = '',
    List<NovidadeAtualizacao>? tourPendenteNovidades,
  }) : tourPendenteNovidades = tourPendenteNovidades ?? [];

  String nome;
  bool somLigado;
  String vozPerfil;
  String vozAparelho;
  bool vozAutomaticaTerco;
  String tercoConjunto;
  int tercoPasso;
  String tercoIdioma;
  String versaoVista;

  /// Novidades guardadas ao baixar a atualização, para o tour da
  /// primeira abertura depois de instalar (offline).
  String tourPendenteVersao;
  List<NovidadeAtualizacao> tourPendenteNovidades;

  Map<String, dynamic> toJson() => {
    'nome': nome,
    'somLigado': somLigado,
    'vozPerfil': vozPerfil,
    'vozAparelho': vozAparelho,
    'vozAutomaticaTerco': vozAutomaticaTerco,
    'tercoConjunto': tercoConjunto,
    'tercoPasso': tercoPasso,
    'tercoIdioma': tercoIdioma,
    'versaoVista': versaoVista,
    'tourPendenteVersao': tourPendenteVersao,
    'tourPendenteNovidades': [
      for (final n in tourPendenteNovidades) n.toJson(),
    ],
  };

  factory Perfil.fromJson(Map<String, dynamic> json) => Perfil(
    nome: json['nome'] as String? ?? '',
    somLigado: json['somLigado'] as bool? ?? true,
    vozPerfil: json['vozPerfil'] as String? ?? 'serena',
    vozAparelho: json['vozAparelho'] as String? ?? '',
    vozAutomaticaTerco: json['vozAutomaticaTerco'] as bool? ?? false,
    tercoConjunto: json['tercoConjunto'] as String? ?? '',
    tercoPasso: json['tercoPasso'] as int? ?? 0,
    tercoIdioma: json['tercoIdioma'] as String? ?? 'portugues',
    versaoVista: json['versaoVista'] as String? ?? '',
    tourPendenteVersao: json['tourPendenteVersao'] as String? ?? '',
    tourPendenteNovidades: [
      for (final n in (json['tourPendenteNovidades'] as List? ?? const []))
        NovidadeAtualizacao.fromJson((n as Map).cast<String, dynamic>()),
    ],
  );
}

class ShemaStore extends ChangeNotifier {
  Perfil perfil = Perfil();
  bool carregado = false;

  static const _kPerfil = 'dabar_publico_perfil_v1';

  Future<void> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_kPerfil);
    if (json != null) {
      try {
        perfil = Perfil.fromJson(
          (jsonDecode(json) as Map).cast<String, dynamic>(),
        );
      } catch (_) {
        perfil = Perfil();
      }
    }
    carregado = true;
    notifyListeners();
  }

  Future<void> salvar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPerfil, jsonEncode(perfil.toJson()));
  }

  void atualizar() {
    salvar();
    notifyListeners();
  }
}
