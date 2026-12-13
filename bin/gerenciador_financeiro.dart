import 'package:gerenciador_financeiro/gerenciador_financeiro.dart';

Future<void> main() async {
  final service = GerenciadorFinanceiroService();
  var executando = true;

  mostrarBoasVindas();

  // O menu continua rodando até o usuário escolher "0 - Sair".
  while (executando) {
    mostrarMenu();
    try {
      final opcao = lerTexto('Escolha uma opção: ');

      switch (opcao) {
        case '1':
          telaCadastrar(service, TipoMovimentacao.receita);
        case '2':
          telaCadastrar(service, TipoMovimentacao.despesa);
        case '3':
          telaListar(service);
        case '4':
          telaFiltrar(service);
        case '5':
          telaRemover(service);
        case '6':
          await telaResumo(service);
        case '7':
          carregarDadosFicticios(service);
        case '0':
          executando = false;
        default:
          print(Cor.vermelho('✖ Opção "$opcao" inválida. Digite um número de 0 a 7.'));
      }
    } on EntradaEncerradaException {
      // Entrada fechada (Ctrl+Z / Ctrl+D): encerra sem travar em loop.
      executando = false;
    } on FormatException catch (e) {
      print(Cor.vermelho('✖ Entrada inválida: ${e.message}'));
    } on ArgumentError catch (e) {
      print(Cor.vermelho('✖ ${e.message}'));
    } on MovimentacaoNaoEncontradaException catch (e) {
      print(Cor.vermelho('✖ $e'));
    } catch (e) {
      // Qualquer outro erro inesperado é mostrado sem derrubar o programa.
      print(Cor.vermelho('✖ Erro inesperado: $e'));
    }
  }

  print('');
  print(Cor.ciano('Obrigado por usar o $nomeDoApp! Até a próxima. 👋'));
}
