enum Condicao {
  novo('Novo'),
  usado('Usado');

  const Condicao(this.displayName);
  final String displayName;
}

class Tenis {
  final int? id;
  final String nome;
  final String marca;
  final double valorCompra;
  final double valorAtual;
  final Condicao condicao;
  final String imagem; // URL or path to image

  Tenis({
    this.id,
    required this.nome,
    required this.marca,
    required this.valorCompra,
    required this.valorAtual,
    required this.condicao,
    required this.imagem,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'marca': marca,
      'valorCompra': valorCompra,
      'valorAtual': valorAtual,
      'condicao': condicao.index,
      'imagem': imagem,
    };
  }

  factory Tenis.fromMap(Map<String, dynamic> map) {
    return Tenis(
      id: map['id'],
      nome: map['nome'],
      marca: map['marca'],
      valorCompra: map['valorCompra'],
      valorAtual: map['valorAtual'],
      condicao: Condicao.values[map['condicao']],
      imagem: map['imagem'],
    );
  }
}
