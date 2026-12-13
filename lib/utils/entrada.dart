import 'dart:io';

/// Lançada quando a entrada padrão é encerrada (Ctrl+Z / Ctrl+D).
class EntradaEncerradaException implements Exception {}

/// Mostra uma pergunta e lê uma linha com `stdin.readLineSync()`.
String lerTexto(String pergunta) {
  stdout.write(pergunta);
  final linha = stdin.readLineSync();
  if (linha == null) throw EntradaEncerradaException();
  // Remove o caractere invisível BOM que alguns terminais enviam.
  return linha.replaceAll('﻿', '').trim();
}

/// Lê um texto obrigatório. Lança [FormatException] se vier vazio.
String lerTextoObrigatorio(String pergunta, String nomeDoCampo) {
  final texto = lerTexto(pergunta);
  if (texto.isEmpty) {
    throw FormatException('$nomeDoCampo não pode ficar vazio(a).');
  }
  return texto;
}

/// Lê um valor em reais. Aceita "1500", "1500.50", "1500,50" e "1.500,50".
/// Lança [FormatException] se não for numérico, positivo e finito.
double lerValor(String pergunta) {
  final texto = lerTexto(pergunta).replaceAll('R\$', '').replaceAll(' ', '');
  if (texto.isEmpty) throw FormatException('O valor não pode ficar vazio.');

  // Se tiver vírgula, ela é o separador decimal e os pontos são milhares.
  final normalizado =
      texto.contains(',') ? texto.replaceAll('.', '').replaceAll(',', '.') : texto;

  final valor = double.tryParse(normalizado);
  if (valor == null) {
    throw FormatException('"$texto" não é um número válido.');
  }
  if (valor.isNaN || valor.isInfinite) {
    throw FormatException('O valor precisa ser um número finito.');
  }
  if (valor <= 0) {
    throw FormatException('O valor precisa ser maior que zero.');
  }
  return valor;
}

/// Lê um número inteiro (usado para IDs e opções de menu).
int lerInteiro(String pergunta) {
  final texto = lerTexto(pergunta);
  final numero = int.tryParse(texto);
  if (numero == null) {
    throw FormatException('"$texto" não é um número inteiro válido.');
  }
  return numero;
}

/// Pergunta de sim/não. Retorna true para "s" ou "sim".
bool confirmar(String pergunta) {
  final resposta = lerTexto('$pergunta (s/n): ').toLowerCase();
  return resposta == 's' || resposta == 'sim';
}
