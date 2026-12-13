/// Fotografia dos números financeiros em um determinado momento.
class ResumoFinanceiro {
  final double totalReceitas;
  final double totalDespesas;
  final Map<String, double> despesasPorCategoria;
  final int quantidadeMovimentacoes;

  ResumoFinanceiro({
    required this.totalReceitas,
    required this.totalDespesas,
    required this.despesasPorCategoria,
    required this.quantidadeMovimentacoes,
  });

  /// O saldo pode ser negativo quando as despesas superam as receitas.
  double get saldo => totalReceitas - totalDespesas;
}
