# Proposta: tupla Go `(valor, falha)` para domínio puro — `kortex_core`

## 1. Objetivo & Motivação

`IResult` selado é o contrato certo nas fronteiras (ports, commands, queries:
`switch` exaustivo, `fold`, telemetria). Mas **dentro de `domain/` puro** ele
cobra cerimônia desproporcional: `Success(x)`/`Failure(e)` em cada retorno,
`getOrThrow`/`getOrNullFailure` em cada leitura, para funções que só combinam
valor-ou-falha sem nenhum efeito colateral.

Evidência de campo: no app `vendas`, o agregado `Pedido` (`finalizar`,
`cancelar`, `adicionarItem`, `removerItem`, `_transicionar`) foi convertido de
`IResult<_, DomainFailure>` para tupla — diff líquido de **-12 linhas só no
agregado**, call-sites em commands reduzidos de 8 linhas para 3, testes de
domínio sem nenhum `getOrThrow`/`getOrNullFailure`. O código resultante lê
como Go (`final (pedido, falha) = pedido.finalizar();`), que é a referência
clássica do padrão "múltiplos retornos com erro".

## 2. Proposta

Adicionar a `kortex_core` (patterns, Dart puro):

```dart
/// Sucesso = `(valor, null)`; falha = `(null, falha)`. Só em `domain/` puro.
typedef Go<T, E> = (T?, E?);
```

Mais, no mesmo fence:

- `extension GoResultX<T, F> on IResult<T, F>` com `Go<T, F> toGo()` — ponte
  única de saída da fronteira para o domínio (`commands` traduzem na borda).
- Regra documentada (não enforcement): **`Go` nunca cruza fronteira**
  (port/command/query) — quem exportar tupla em assinatura pública de
  módulo recebe o mesmo tratamento de `dynamic` em review (rejeita).

Fora de escopo: mudar `IResult` (continua o contrato das fronteiras),
qualquer widget, qualquer I/O.

## 3. Contrato técnico (fence da implementação)

- API em inglês, prefixo `Kortex` onde houver símbolo novo (`Go` já é o nome;
  sem prefixo por ser typedef de linguagem, como `FutureOr`).
- `typedef` + extension em `lib/core/patterns/go_tuple.dart` (puro Dart, sem
  `flutter`), exportado no barrel de patterns; teste em `test/patterns/`.
- Sem dependência nova. Sem `dynamic`: `E` tipado (ex.:
  `Go<Pedido, DomainFailure>`).
- Diff Budget por UC: typedef + extension + testes + CHANGELOG.

## 4. Critérios (Gherkin — Red-Before-Green)

```gherkin
Esquema do Cenário: Conversão IResult <-> Go preserva o fio
  Dado um IResult <caso>
  Quando convertido com toGo()
  Então a tupla é <tupla>

  Exemplos:
    | caso                          | tupla          |
    | Success(7)                    | (7, null)      |
    | Failure(DomainFailure)        | (null, falha)  |
```

## 5. Riscos & Não-metas

- **O compilador não obriga checar `$2`.** Igual ao Go com `_`, mas sem a
  cultura de `if err != nil`. Mitigação: convenção documentada
  (desestruturação nomeada `final (v, falha) = ...`, nunca `$1`/`$2` soltos)
  + proposta futura de lint (`avoid_go_tuple_at_boundary`).
- Não é `Result` do Rust nem `Either` com métodos: sem `map`/`fold` na tupla
  de propósito — quem precisa de combinadores está em fronteira e deve usar
  `IResult`.
