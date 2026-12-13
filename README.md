# 💰 Cofrinho Dart — Meu Gerenciador Financeiro

**Desafio 3 — Meu Gerenciador Financeiro**

- **Integrantes:** _[Nome do(a) integrante 1]_ e _[Nome do(a) integrante 2]_
- **Trilha:** _[Nome da trilha]_

## Descrição

O **Cofrinho Dart** é um gerenciador financeiro que roda no terminal, feito em
Dart puro. Ele permite registrar receitas e despesas, consultar e filtrar as
movimentações, remover registros e ver um resumo com o total de receitas, o
total de despesas, o saldo e quanto foi gasto em cada categoria (com
porcentagem e uma barrinha de progresso).

Os dados ficam guardados **em memória** enquanto o programa estiver aberto
(sem banco de dados, sem APIs externas e sem Flutter).

## Funcionalidades

| Opção | O que faz |
|-------|-----------|
| 1 | Cadastrar receita (descrição, valor e categoria) |
| 2 | Cadastrar despesa (descrição, valor e categoria) |
| 3 | Consultar todas as movimentações, com ID, data, tipo, categoria e valor |
| 4 | Filtrar por tipo (receita/despesa) ou por categoria |
| 5 | Remover uma movimentação pelo ID (com confirmação) |
| 6 | Resumo financeiro carregado de forma assíncrona |
| 7 | Carregar dados fictícios para testar rapidamente |
| 0 | Sair |

Validações e tratamento de erros:

- O valor precisa ser **numérico, positivo e finito** (aceita `1500`, `1500.50`,
  `1500,50` e `1.500,50`; recusa `abc`, `0`, `-5`, `NaN`, `1e400`...).
- Descrição e categoria **não podem ficar vazias**.
- Opções de menu inválidas e **IDs inexistentes** mostram uma mensagem de erro
  e o menu continua funcionando.
- Todos os valores aparecem em reais com duas casas decimais (`R$ 1.234,56`).
  O saldo pode ficar negativo (`-R$ 50,00`).
- O filtro por categoria ignora maiúsculas e acentos (`alimentacao` encontra
  `Alimentação`).

## Conceitos de Dart utilizados

- **Orientação a objetos:** classe `Movimentacao` (atributos + construtor com
  validação), enum `TipoMovimentacao`, classe `ResumoFinanceiro` e o serviço
  `GerenciadorFinanceiroService`, que concentra as regras financeiras.
- **Coleções:** `List<Movimentacao>` guarda as movimentações e um
  `Map<String, double>` agrupa as despesas por categoria.
- **Funções, condicionais e repetição:** `while` mantém o menu rodando, `switch`
  escolhe a opção, `for`/`where` fazem somas e filtros.
- **Assincronismo:** `carregarResumo()` é um `Future` que usa
  `await Future.delayed(...)` para simular o carregamento; o `main` é `async` e
  mostra "Carregando resumo financeiro..." antes do resultado.
- **Tratamento de erros:** `try/catch` no laço do menu captura
  `FormatException`, `ArgumentError` e a exceção personalizada
  `MovimentacaoNaoEncontradaException`, sem encerrar o programa.
- **Entrada do usuário:** `stdin.readLineSync()`.

## Estrutura do projeto

Criado com `dart create`, mantendo a estrutura gerada:

```
gerenciador_financeiro/
├── bin/
│   └── gerenciador_financeiro.dart      # main: laço do menu e try/catch
├── lib/
│   ├── gerenciador_financeiro.dart      # exporta tudo da biblioteca
│   ├── models/
│   │   ├── movimentacao.dart            # classe Movimentacao + enum de tipo
│   │   └── resumo_financeiro.dart       # dados do resumo
│   ├── services/
│   │   └── gerenciador_financeiro_service.dart  # regras financeiras
│   ├── ui/
│   │   └── telas.dart                   # telas do menu e impressão
│   └── utils/
│       ├── entrada.dart                 # leitura e validação da entrada
│       └── formatador.dart              # moeda em reais, datas e cores
├── test/
│   └── gerenciador_financeiro_test.dart # testes automatizados
└── pubspec.yaml
```

## Como executar

Pré-requisito: [Dart SDK](https://dart.dev/get-dart) 3.x instalado.

```bash
cd gerenciador_financeiro
dart pub get
dart run
```

Para rodar os testes automatizados:

```bash
dart test
```

> **Atenção (Windows):** se a pasta do projeto tiver acentos no caminho
> (ex.: `Área de Trabalho`), o `dart run` pode falhar com a mensagem
> *"package_config.json did not contain its own root package"*. Basta copiar a
> pasta para um caminho sem acentos, como `C:\projetos\gerenciador_financeiro`.

## Uso de Inteligência Artificial

_[Ajustem este texto com a experiência real de vocês.]_

Utilizamos o Claude (IA da Anthropic) como apoio para:

- sugerir a organização das pastas `lib/models`, `lib/services`, `lib/ui` e
  `lib/utils`;
- gerar uma primeira versão das classes, do menu e dos testes.

O que adaptamos: _[ex.: nome do app, categorias, mensagens, layout do resumo]_.

Como verificamos: lemos e entendemos cada arquivo, rodamos `dart analyze`
(sem problemas), `dart test` (todos os testes passando) e executamos o
programa várias vezes testando cadastro, listagem, filtros, remoção, resumo e
entradas inválidas (texto no valor, valor negativo, descrição vazia, ID
inexistente). Os testes automatizados encontraram um erro real — `NaN` e
infinito derrubavam o programa antes da validação — que foi corrigido.
