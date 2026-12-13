/// Tipos possíveis de uma movimentação financeira.
enum TipoMovimentacao {
  receita('Receita'),
  despesa('Despesa');

  const TipoMovimentacao(this.rotulo);

  /// Nome amigável para exibir no terminal.
  final String rotulo;
}

/// Representa uma receita ou despesa registrada pelo usuário.
class Movimentacao {
  final int id;
  final String descricao;
  final double valor;
  final TipoMovimentacao tipo;
  final String categoria;
  final DateTime data;

  /// Cria uma movimentação já validada.
  ///
  /// Lança [ArgumentError] se a descrição ou a categoria estiverem vazias
  /// ou se o valor não for numérico, positivo e finito.
  Movimentacao({
    required this.id,
    required String descricao,
    required this.valor,
    required this.tipo,
    required String categoria,
    DateTime? data,
  })  : descricao = descricao.trim(),
        categoria = categoria.trim(),
        data = data ?? DateTime.now() {
    if (this.descricao.isEmpty) {
      throw ArgumentError('A descrição não pode ficar vazia.');
    }
    if (this.categoria.isEmpty) {
      throw ArgumentError('A categoria não pode ficar vazia.');
    }
    if (valor.isNaN || valor.isInfinite || valor <= 0) {
      throw ArgumentError('O valor deve ser um número positivo e finito.');
    }
  }

  bool get ehReceita => tipo == TipoMovimentacao.receita;
  bool get ehDespesa => tipo == TipoMovimentacao.despesa;

  @override
  String toString() =>
      '#$id ${tipo.rotulo} | $descricao | $categoria | ${valor.toStringAsFixed(2)}';
}
