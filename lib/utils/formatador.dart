import 'dart:io';

/// Formata um número como moeda brasileira: 1234.5 -> "R$ 1.234,50".
/// Valores negativos ficam como "-R$ 50,00".
String formatarReais(double valor) {
  final negativo = valor < 0;
  final partes = valor.abs().toStringAsFixed(2).split('.');
  final inteiro = partes[0];
  final centavos = partes[1];

  final buffer = StringBuffer();
  for (var i = 0; i < inteiro.length; i++) {
    final restantes = inteiro.length - i;
    buffer.write(inteiro[i]);
    if (restantes > 1 && restantes % 3 == 1) buffer.write('.');
  }
  return '${negativo ? '-' : ''}R\$ $buffer,$centavos';
}

/// Formata a data como dd/mm/aaaa.
String formatarData(DateTime data) {
  String doisDigitos(int n) => n.toString().padLeft(2, '0');
  return '${doisDigitos(data.day)}/${doisDigitos(data.month)}/${data.year}';
}

/// Cores ANSI para deixar o terminal mais legível. Se o terminal não
/// suportar cores, o texto sai sem formatação.
class Cor {
  static final bool _ativo = stdout.supportsAnsiEscapes;

  static String _aplicar(String codigo, String texto) =>
      _ativo ? '\x1B[${codigo}m$texto\x1B[0m' : texto;

  static String verde(String t) => _aplicar('32', t);
  static String vermelho(String t) => _aplicar('31', t);
  static String amarelo(String t) => _aplicar('33', t);
  static String ciano(String t) => _aplicar('36', t);
  static String negrito(String t) => _aplicar('1', t);
  static String cinza(String t) => _aplicar('90', t);
}

/// Corta textos longos para caberem nas colunas da tabela.
String ajustar(String texto, int largura) {
  if (texto.length <= largura) return texto.padRight(largura);
  return '${texto.substring(0, largura - 1)}…';
}
