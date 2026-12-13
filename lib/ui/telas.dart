import 'dart:io';

import '../models/movimentacao.dart';
import '../services/gerenciador_financeiro_service.dart';
import '../utils/entrada.dart';
import '../utils/formatador.dart';

const String nomeDoApp = 'Cofrinho Dart';

/// Categorias sugeridas no cadastro (o usuário também pode digitar outra).
const Map<TipoMovimentacao, List<String>> categoriasSugeridas = {
  TipoMovimentacao.receita: ['Salário', 'Freelance', 'Investimentos', 'Presente'],
  TipoMovimentacao.despesa: [
    'Alimentação',
    'Moradia',
    'Transporte',
    'Lazer',
    'Saúde',
    'Educação',
  ],
};

void mostrarBoasVindas() {
  print('');
  print(Cor.ciano('╔══════════════════════════════════════════════╗'));
  const titulo = '$nomeDoApp  ·  Gerenciador Financeiro';
  final espaco = 46 - titulo.length;
  final esquerda = ' ' * (espaco ~/ 2);
  final direita = ' ' * (espaco - espaco ~/ 2);
  print(Cor.ciano('║') +
      Cor.negrito('$esquerda${titulo.toUpperCase()}$direita') +
      Cor.ciano('║'));
  print(Cor.ciano('╚══════════════════════════════════════════════╝'));
  print('Bem-vindo(a)! Aqui você registra receitas e despesas,');
  print('acompanha o seu saldo e descobre para onde vai o seu dinheiro.');
}

void mostrarMenu() {
  print('');
  print(Cor.negrito('──────────────── MENU PRINCIPAL ────────────────'));
  print('  1 - Cadastrar receita');
  print('  2 - Cadastrar despesa');
  print('  3 - Consultar todas as movimentações');
  print('  4 - Filtrar movimentações');
  print('  5 - Remover movimentação');
  print('  6 - Resumo financeiro');
  print('  7 - Carregar dados fictícios (para testes)');
  print('  0 - Sair');
  print(Cor.negrito('────────────────────────────────────────────────'));
}

void telaCadastrar(GerenciadorFinanceiroService service, TipoMovimentacao tipo) {
  print('');
  print(Cor.negrito('== Nova ${tipo.rotulo.toLowerCase()} =='));

  final descricao = lerTextoObrigatorio('Descrição: ', 'A descrição');
  final valor = lerValor('Valor (R\$): ');
  final categoria = _escolherCategoria(tipo);

  final m = service.cadastrar(
    descricao: descricao,
    valor: valor,
    tipo: tipo,
    categoria: categoria,
  );
  print(Cor.verde(
      '✔ ${tipo.rotulo} #${m.id} cadastrada: ${m.descricao} — ${formatarReais(m.valor)} (${m.categoria})'));
}

/// Mostra as categorias sugeridas; o usuário digita o número ou um nome novo.
String _escolherCategoria(TipoMovimentacao tipo) {
  final sugestoes = categoriasSugeridas[tipo]!;
  print('Categorias sugeridas:');
  for (var i = 0; i < sugestoes.length; i++) {
    print('  ${i + 1} - ${sugestoes[i]}');
  }
  final resposta = lerTextoObrigatorio(
      'Digite o número ou o nome de uma nova categoria: ', 'A categoria');

  final indice = int.tryParse(resposta);
  if (indice != null) {
    if (indice < 1 || indice > sugestoes.length) {
      throw FormatException('Categoria $indice não existe na lista.');
    }
    return sugestoes[indice - 1];
  }
  return resposta;
}

void telaListar(GerenciadorFinanceiroService service) {
  print('');
  print(Cor.negrito('== Todas as movimentações =='));
  imprimirTabela(service.movimentacoes);
}

void telaFiltrar(GerenciadorFinanceiroService service) {
  print('');
  print(Cor.negrito('== Filtrar movimentações =='));
  print('  1 - Somente receitas');
  print('  2 - Somente despesas');
  print('  3 - Por categoria');
  final opcao = lerTexto('Escolha: ');

  switch (opcao) {
    case '1':
      imprimirTabela(service.filtrarPorTipo(TipoMovimentacao.receita));
    case '2':
      imprimirTabela(service.filtrarPorTipo(TipoMovimentacao.despesa));
    case '3':
      final categorias = service.categoriasCadastradas;
      if (categorias.isEmpty) {
        print(Cor.amarelo('Nenhuma categoria cadastrada ainda.'));
        return;
      }
      print('Categorias cadastradas: ${categorias.join(', ')}');
      final categoria = lerTextoObrigatorio('Categoria: ', 'A categoria');
      imprimirTabela(service.filtrarPorCategoria(categoria));
    default:
      throw FormatException('Opção de filtro "$opcao" inválida.');
  }
}

void telaRemover(GerenciadorFinanceiroService service) {
  print('');
  print(Cor.negrito('== Remover movimentação =='));
  if (service.estaVazio) {
    print(Cor.amarelo('Não há movimentações para remover.'));
    return;
  }
  imprimirTabela(service.movimentacoes);
  final id = lerInteiro('ID da movimentação a remover: ');
  final m = service.buscarPorId(id); // lança exceção se o ID não existir

  if (!confirmar('Remover "${m.descricao}" (${formatarReais(m.valor)})?')) {
    print('Remoção cancelada.');
    return;
  }
  service.remover(id);
  print(Cor.verde('✔ Movimentação #$id removida.'));
  print('Novo saldo: ${_corDoSaldo(service.saldo)}');
}

Future<void> telaResumo(GerenciadorFinanceiroService service) async {
  print('');
  stdout.write(Cor.amarelo('⏳ Carregando resumo financeiro...'));
  final resumo = await service.carregarResumo();
  print(Cor.verde(' pronto!'));

  print('');
  print(Cor.negrito('================ RESUMO FINANCEIRO ================'));
  print('Movimentações registradas: ${resumo.quantidadeMovimentacoes}');
  print('Total de receitas: ${Cor.verde(formatarReais(resumo.totalReceitas))}');
  print('Total de despesas: ${Cor.vermelho(formatarReais(resumo.totalDespesas))}');
  print('Saldo:             ${_corDoSaldo(resumo.saldo)}');

  print('');
  print(Cor.negrito('Gastos por categoria:'));
  if (resumo.despesasPorCategoria.isEmpty) {
    print(Cor.cinza('  (nenhuma despesa cadastrada)'));
  } else {
    const larguraBarra = 20;
    resumo.despesasPorCategoria.forEach((categoria, total) {
      final percentual = total / resumo.totalDespesas * 100;
      final blocos = (percentual / 100 * larguraBarra).round();
      final barra = '█' * blocos + '░' * (larguraBarra - blocos);
      print('  ${ajustar(categoria, 14)} ${formatarReais(total).padLeft(13)}  '
          '$barra ${percentual.toStringAsFixed(1).padLeft(5)}%');
    });
  }
  print(Cor.negrito('===================================================='));
}

/// Cadastra alguns exemplos para facilitar os testes e o vídeo.
void carregarDadosFicticios(GerenciadorFinanceiroService service) {
  const r = TipoMovimentacao.receita;
  const d = TipoMovimentacao.despesa;
  final exemplos = [
    ('Salário de dezembro', 3500.00, r, 'Salário'),
    ('Site para padaria', 800.00, r, 'Freelance'),
    ('Aluguel', 1200.00, d, 'Moradia'),
    ('Supermercado', 650.40, d, 'Alimentação'),
    ('Ifood sexta-feira', 72.90, d, 'Alimentação'),
    ('Passe de ônibus', 180.00, d, 'Transporte'),
    ('Cinema com amigos', 45.00, d, 'Lazer'),
    ('Curso de Dart', 99.90, d, 'Educação'),
  ];
  for (final (descricao, valor, tipo, categoria) in exemplos) {
    service.cadastrar(
        descricao: descricao, valor: valor, tipo: tipo, categoria: categoria);
  }
  print(Cor.verde('✔ ${exemplos.length} movimentações fictícias carregadas.'));
}

void imprimirTabela(List<Movimentacao> lista) {
  if (lista.isEmpty) {
    print(Cor.amarelo('Nenhuma movimentação encontrada.'));
    return;
  }
  final cabecalho = '${'ID'.padRight(4)} ${'Data'.padRight(10)} '
      '${'Tipo'.padRight(8)} ${'Descrição'.padRight(22)} '
      '${'Categoria'.padRight(13)} ${'Valor'.padLeft(13)}';
  print(Cor.negrito(cabecalho));
  print('─' * cabecalho.length);
  for (final m in lista) {
    final valor = formatarReais(m.ehDespesa ? -m.valor : m.valor).padLeft(13);
    print('${m.id.toString().padRight(4)} ${formatarData(m.data)} '
        '${m.tipo.rotulo.padRight(8)} ${ajustar(m.descricao, 22)} '
        '${ajustar(m.categoria, 13)} '
        '${m.ehReceita ? Cor.verde(valor) : Cor.vermelho(valor)}');
  }
  print('─' * cabecalho.length);
  print('${lista.length} movimentação(ões) listada(s).');
}

String _corDoSaldo(double saldo) {
  final texto = formatarReais(saldo);
  return saldo < 0 ? Cor.vermelho(texto) : Cor.verde(texto);
}
