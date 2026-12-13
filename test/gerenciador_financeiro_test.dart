import 'package:gerenciador_financeiro/gerenciador_financeiro.dart';
import 'package:test/test.dart';

void main() {
  late GerenciadorFinanceiroService service;

  setUp(() {
    service = GerenciadorFinanceiroService();
    service.cadastrar(
        descricao: 'Salário', valor: 3000, tipo: TipoMovimentacao.receita, categoria: 'Salário');
    service.cadastrar(
        descricao: 'Mercado', valor: 500.5, tipo: TipoMovimentacao.despesa, categoria: 'Alimentação');
    service.cadastrar(
        descricao: 'Lanche', valor: 30, tipo: TipoMovimentacao.despesa, categoria: 'alimentação');
    service.cadastrar(
        descricao: 'Uber', valor: 25.25, tipo: TipoMovimentacao.despesa, categoria: 'Transporte');
  });

  test('cadastra com IDs únicos e calcula totais', () {
    expect(service.movimentacoes.map((m) => m.id), [1, 2, 3, 4]);
    expect(service.totalReceitas, 3000);
    expect(service.totalDespesas, closeTo(555.75, 0.001));
    expect(service.saldo, closeTo(2444.25, 0.001));
  });

  test('agrupa despesas por categoria ignorando maiúsculas', () {
    final mapa = service.despesasPorCategoria();
    expect(mapa.keys, ['Alimentação', 'Transporte']);
    expect(mapa['Alimentação'], closeTo(530.5, 0.001));
  });

  test('filtra por tipo e por categoria', () {
    expect(service.filtrarPorTipo(TipoMovimentacao.receita).length, 1);
    expect(service.filtrarPorTipo(TipoMovimentacao.despesa).length, 3);
    expect(service.filtrarPorCategoria(' ALIMENTAÇÃO ').length, 2);
    expect(service.filtrarPorCategoria('alimentacao').length, 2);
  });

  test('remover atualiza os totais e rejeita ID inexistente', () {
    service.remover(2);
    expect(service.totalDespesas, closeTo(55.25, 0.001));
    expect(() => service.remover(99),
        throwsA(isA<MovimentacaoNaoEncontradaException>()));
  });

  test('rejeita valores inválidos e textos vazios', () {
    for (final valor in [0.0, -10.0, double.nan, double.infinity]) {
      expect(
          () => service.cadastrar(
              descricao: 'X', valor: valor, tipo: TipoMovimentacao.despesa, categoria: 'Y'),
          throwsArgumentError);
    }
    expect(
        () => service.cadastrar(
            descricao: '  ', valor: 10, tipo: TipoMovimentacao.despesa, categoria: 'Y'),
        throwsArgumentError);
    expect(
        () => service.cadastrar(
            descricao: 'X', valor: 10, tipo: TipoMovimentacao.despesa, categoria: ''),
        throwsArgumentError);
  });

  test('saldo pode ser negativo e é formatado em reais', () {
    service.cadastrar(
        descricao: 'Notebook', valor: 4000, tipo: TipoMovimentacao.despesa, categoria: 'Compras');
    expect(formatarReais(service.saldo), '-R\$ 1.555,75');
    expect(formatarReais(1234567.8), 'R\$ 1.234.567,80');
  });

  test('resumo assíncrono traz os mesmos números', () async {
    final resumo = await service.carregarResumo(atraso: Duration.zero);
    expect(resumo.saldo, closeTo(2444.25, 0.001));
    expect(resumo.quantidadeMovimentacoes, 4);
  });
}
