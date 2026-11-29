# Proposta: campos de texto reativos sem `TextEditingController` em código de produto — `kortex_widgets`

## 1. Objetivo & Motivação

Hoje é impossível escrever um formulário 100% reativo sem `TextEditingController` em código de produto — e sem `StatefulWidget` para descartá-lo:

- `PillField` (e demais campos) aceitam `controller` opcional mas **não têm `onChanged`**; sem controller não há como ler o digitado.
- `KortexField`/`KortexForm` (`kortex_forms`) são **só estado** (valor, touched/dirty, erro) — não existe widget que ligue um `KortexField` a um `TextField`.
- Evidência de campo: no app `vendas`, a migração REFAT-KORTEX esbarrou nisto nos formulários de clientes — a saída foi mover os `TextEditingController` para dentro do `IKortexController` (posse + `dispose` no `onDispose`), o que elimina o `StatefulWidget` mas mantém objeto de widget no controller.
- Evidência de referência: o próprio app-modelo `service_track` mantém `StatefulWidget` + `TextEditingController` com `dispose()` nas form pages (`customer_form_page.dart`) — ou seja, **nem a referência escapa**; é gap do pacote, não das apps.

## 2. Proposta

Widgets de texto dirigidos a signal, `StatelessWidget` para fora, donos do próprio `TextEditingController` por dentro (encapsulado como o `TextField` faz com o que é dele):

- `KortexTextField(signal: KortexSignal<String>, ...)` — espelho funcional do `TextField` para o caso comum (decorations, formatters, keyboardType, obscure, onSubmitted passam direto).
- Integração opcional com `KortexField<String>`: `touched` no blur/submit, `error` exibido, `reset()` refletido no texto.
- Sincronia bidirecional: digitação → `signal.value = v` (em `kortexBatch` quando houver validação acoplada); escrita externa no sinal (`reset()`, dado que chega depois, `KortexComputed`) → `controller.text` atualizado **somente se diferente** (preserva cursor/seleção; nunca reescreve texto idêntito durante digitação — ver Riscos).

Fora de escopo nesta proposta: máscaras novas (casa: `src/br/`), `OtpPinField` (ver UC-12.16), revisão dos widgets existentes.

## 3. Contrato técnico (fence da implementação)

- API em inglês, prefixo `Kortex`; docs e mensagens de commit em pt-BR (padrão do repo).
- Uma fonte de verdade: o signal. O `TextEditingController` interno é detalhe de implementação, nunca exposto (sem getter, sem parâmetro `controller` — quem precisa de controle fino continua usando `TextField` + `KortexWatch` manual).
- `dispose()` do controller interno no `dispose()` do `State` interno; acesso pós-dispose segue `INV-01` (`StateError`).
- Sem dependência nova: só `flutter` + `kortex` (+ `kortex_forms` no eixo de integração, sem acoplar o widget base a ele — integração via `KortexField` opcional, não obrigatória).
- Leitura de sinal somente via `.value`/`.peek()`; sem `call()` (INV-08/sintaxe única).
- Diff Budget por UC: 1 widget = `lib/` + barrel + teste + README/CHANGELOG (guardrail da EPIC12 §4).

## 4. Critérios (Gherkin — Red-Before-Green)

```gherkin
Esquema do Cenário: Campo reativo sem controller em produto
  Dado um KortexTextField ligado a <sinal>
  Quando <evento>
  Então <resultado>

  Exemplos:
    | sinal                          | evento                                        | resultado                                              |
    | KortexSignal('')               | usuário digita "ana"                          | signal.value == 'ana', sem controller em produto       |
    | KortexSignal('Maria')          | primeiro frame                                | TextField exibe 'Maria' sem cursor deslocado           |
    | signal com valor externo novo  | reset() após submit                           | texto reflete o reset, cursor preservado se idêntico   |
    | KortexField com validator      | blur com texto inválido                       | touched == true, erro exibido, sem setState em produto |
    | widget descartado (pop)        | dispose                                       | sem exceção em zona, sem leak (teste de descarte)      |
```

Prova negativa obrigatória por cenário (1 positivo + 2 negativos, padrão EPIC12): digitação durante escrita externa concorrente não perde caractere; `pop` no meio do frame de sync não excepciona.

## 5. Encaixe no roadmap

- Candidato natural: **UC-12.17** (onda P1 da EPIC12, atrás de `UC-12.05 FormErrorSummary` como dependência de integração) ou constituent da EPIC14 se a Fase A+B for release antes.
- Pré-requisito sugerido: `onChanged` no `PillField`/`SearchPanel` existentes como passo intermediário barato (compatível, sem quebra) — ou ir direto ao widget novo se o desenho preferir não mexer nos legados.
- Consumidores validados na origem: `vendas` (formulário de clientes/produtos — hoje com controllers no `IKortexController`) e `service_track` (`customer_form_page.dart` — hoje `StatefulWidget` + controllers locais). Ambos viram prova de adoção.

## 6. Riscos e mitigações

| Risco | Impacto | Mitigação |
| --- | --- | --- |
| Cursor pula em escrita externa | Digitação quebrada (pior que o problema) | Só reescrever `controller.text` se `!= signal.value`; preservar `selection`; teste com IME simulado |
| Conflito com `inputFormatters` + máscara | Loop formatação↔sinal | Formatters rodam no `TextField` interno antes do `onChanged`; sinal recebe o texto já formatado |
| `autofill`/paste em lote | Evento único grande | Tratado como escrita normal (é um `onChanged` só); teste dedicado de paste |
| Teste flaky de cursor/frames | CI instável | Asserts determinísticos de `controller.text`/`selection` no widget interno via `tester`, sem depender de timing de frame (lição da POC) |
| Escopo incha (virar "form builder") | EPIC12 Fase C incha | Fence: só texto; `KortexForm` coordena, não o widget |

## 7. Decisão solicitada

1. Aprovar o desenho (signal + controller interno encapsulado) vs alternativa (só adicionar `onChanged` nos widgets existentes e documentar o padrão).
2. Fatiar como `UC-12.17` (EPIC12) ou mover para EPIC14.
3. Definir se `PillField`/`SearchPanel` ganham `onChanged` como passo intermediário.
