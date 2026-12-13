import '../models/movimentacao.dart';
import '../models/resumo_financeiro.dart';

/// Lançada quando o usuário informa um identificador que não existe.
class MovimentacaoNaoEncontradaException implements Exception {
  final int id;
  MovimentacaoNaoEncontradaException(this.id);

  @override
  String toString() => 'Nenhuma movimentação encontrada com o ID $id.';
}

/// Serviço com as regras financeiras do sistema.
///
/// As movimentações ficam guardadas em memória numa [List] enquanto o
/// programa estiver em execução.
class GerenciadorFinanceiroService {
  final List<Movimentacao> _movimentacoes = [];
  int _proximoId = 1;

  /// Cópia somente leitura de todas as movimentações.
  List<Movimentacao> get movimentacoes => List.unmodifiable(_movimentacoes);

  bool get estaVazio => _movimentacoes.isEmpty;

  /// Registra uma nova receita ou despesa e devolve a movimentação criada.
  Movimentacao cadastrar({
    required String descricao,
    required double valor,
    required TipoMovimentacao tipo,
    required String categoria,
  }) {
    final movimentacao = Movimentacao(
      id: _proximoId,
      descricao: descricao,
      // Arredonda para centavos (só se for finito; o construtor de
      // Movimentacao rejeita NaN e infinito com uma mensagem clara).
      valor: valor.isFinite ? (valor * 100).round() / 100 : valor,
      tipo: tipo,
      categoria: _padronizarCategoria(categoria),
    );
    _movimentacoes.add(movimentacao);
    _proximoId++;
    return movimentacao;
  }

  /// Filtra pelo tipo (receita ou despesa).
  List<Movimentacao> filtrarPorTipo(TipoMovimentacao tipo) =>
      _movimentacoes.where((m) => m.tipo == tipo).toList();

  /// Filtra pela categoria, ignorando maiúsculas/minúsculas, acentos e
  /// espaços: "alimentacao" encontra "Alimentação".
  List<Movimentacao> filtrarPorCategoria(String categoria) {
    final procurada = _normalizar(categoria);
    return _movimentacoes
        .where((m) => _normalizar(m.categoria) == procurada)
        .toList();
  }

  /// Categorias já usadas, sem repetição e em ordem alfabética.
  List<String> get categoriasCadastradas {
    final categorias = _movimentacoes.map((m) => m.categoria).toSet().toList();
    categorias.sort();
    return categorias;
  }

  /// Busca uma movimentação pelo ID ou lança exceção se não existir.
  Movimentacao buscarPorId(int id) {
    for (final m in _movimentacoes) {
      if (m.id == id) return m;
    }
    throw MovimentacaoNaoEncontradaException(id);
  }

  /// Remove a movimentação pelo ID. Os totais são recalculados
  /// automaticamente, pois são sempre obtidos a partir da lista.
  Movimentacao remover(int id) {
    final movimentacao = buscarPorId(id);
    _movimentacoes.remove(movimentacao);
    return movimentacao;
  }

  double get totalReceitas => _somar(TipoMovimentacao.receita);
  double get totalDespesas => _somar(TipoMovimentacao.despesa);
  double get saldo => totalReceitas - totalDespesas;

  /// Agrupa o total das despesas por categoria usando um [Map].
  /// O resultado vem ordenado do maior gasto para o menor.
  Map<String, double> despesasPorCategoria() {
    final Map<String, double> agrupado = {};
    for (final m in _movimentacoes) {
      if (m.ehDespesa) {
        agrupado[m.categoria] = (agrupado[m.categoria] ?? 0) + m.valor;
      }
    }
    final ordenado = agrupado.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(ordenado);
  }

  /// Monta o resumo financeiro de forma assíncrona, simulando o tempo de
  /// carregamento de um servidor com [Future.delayed].
  Future<ResumoFinanceiro> carregarResumo({
    Duration atraso = const Duration(seconds: 2),
  }) async {
    await Future.delayed(atraso);
    return ResumoFinanceiro(
      totalReceitas: totalReceitas,
      totalDespesas: totalDespesas,
      despesasPorCategoria: despesasPorCategoria(),
      quantidadeMovimentacoes: _movimentacoes.length,
    );
  }

  double _somar(TipoMovimentacao tipo) {
    double total = 0;
    for (final m in _movimentacoes) {
      if (m.tipo == tipo) total += m.valor;
    }
    return total;
  }

  /// "  alimentação " -> "Alimentação", para que a mesma categoria escrita
  /// de jeitos diferentes seja agrupada junto.
  String _padronizarCategoria(String categoria) {
    final texto = categoria.trim();
    if (texto.isEmpty) return texto;
    final existente = categoriasCadastradas.where(
      (c) => _normalizar(c) == _normalizar(texto),
    );
    if (existente.isNotEmpty) return existente.first;
    return texto[0].toUpperCase() + texto.substring(1);
  }

  /// Deixa o texto em minúsculas, sem espaços nas pontas e sem acentos.
  static String _normalizar(String texto) {
    const comAcento = 'áàâãäéèêëíìîïóòôõöúùûüç';
    const semAcento = 'aaaaaeeeeiiiiooooouuuuc';
    final buffer = StringBuffer();
    for (final letra in texto.trim().toLowerCase().split('')) {
      final i = comAcento.indexOf(letra);
      buffer.write(i >= 0 ? semAcento[i] : letra);
    }
    return buffer.toString();
  }
}
