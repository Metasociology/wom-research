# Processos compatíveis com as mesmas observações

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[Primeira linha de pesquisa · wom-research](../../../../README.pt-BR.md#topics) › [Tema 1 · Mensuração e inferência em redes sociais](../../../../INDEX.pt-BR.md#topic-1)

[← Mensuração e inferência em redes sociais](../../README.pt-BR.md)

Usamos exemplos fictícios para testar como as hipóteses afetam as conclusões.

<a name="f04"></a>

## [F04](../../CATALOGUE.md#f04)

O resumo sobre obtenção de status ocupacional abrange 399 homens com emprego. Imagine outra lista do mesmo tamanho. Sem conhecer a sobreposição, contamos entre 399 e 798 pessoas distintas. Tamanhos iguais não demonstram identidade nem independência das amostras.

<a name="r28"></a>

## [R28](../../CATALOGUE.md#r28) · O que veio primeiro, fazer uma amizade ou se sentir à vontade para falar?

Schulte e seus colegas estudaram pessoas que moravam juntas e trabalhavam em projetos comunitários nos Estados Unidos. O tema desse estudo nos inspirou a criar o seguinte exemplo hipotético. [Schulte, Cohen & Klein (2012)](https://doi.org/10.1287/orsc.1100.0582)

Imagine que, em duas ocasiões, façamos as mesmas duas perguntas a uma pessoa do grupo. Você considera alguém do grupo seu amigo? Você sente que pode admitir um erro ou discordar dos colegas sem que isso lhe traga prejuízos? A segunda pergunta ilustra o que entendemos por segurança psicológica.

Anotamos as respostas nessa ordem, usando 0 para “não” e 1 para “sim”. Na primeira pesquisa, as duas respostas foram negativas, `(0, 0)`. Na segunda, ambas foram afirmativas, `(1, 1)`. Se cada resposta mudou uma única vez e em momentos distintos, há duas sequências possíveis.

- `(0, 0) → (1, 0) → (1, 1)` A pessoa já tinha feito uma amizade, mas ainda hesitava em falar.
- `(0, 0) → (0, 1) → (1, 1)` A pessoa já se sentia à vontade para falar, mas ainda não tinha feito amizade com ninguém do grupo.

As pesquisas só mostram o início e o fim. Falta o registro intermediário que permitiria saber em que ordem as mudanças ocorreram. Mesmo que soubéssemos qual veio primeiro, isso não bastaria para demonstrar que uma causou a outra.

<a name="r29"></a>

## [R29](../../CATALOGUE.md#r29)

Uma unidade de renda pode reunir várias pessoas. Para cada unidade, calcula-se sua participação na renda conjunta de cada par que ela forma com as demais unidades. Calcula-se a média dessas participações e eleva-se ao quadrado a diferença entre essa média e 0,5. A média desses quadrados entre todas as unidades é Q. A seção sobre a distribuição da renda domiciliar explicita que Q = 0,25 quando uma única unidade recebe toda a renda.

**Exemplo hipotético** · Para as rendas (10, 20, 40), Q é aproximadamente 0,03630 e permanece igual quando todas as rendas dobram. Para (0, 0, 10), Q = 0,25. Se pelo menos uma unidade tiver renda positiva, a participação média de cada unidade sem renda será 0 tanto ao se excluírem os pares que resultam em 0/0 quanto ao se atribuir participação 0 a ambas as unidades desses pares. Quando todas as rendas são 0, este exemplo deixa Q indefinido. O índice por si só não permite determinar se houve troca de cuidados por moradia.

<a name="r30"></a>

## [R30](../../CATALOGUE.md#r30)

O resumo relata melhora na previsão da competência social ao incluir a motivação além dos traços de personalidade. Para as mesmas três pessoas passamos de erros fictícios (1,−1,1) a (0,0,2.5). A soma dos erros absolutos cai de 3 para 2,5 e a dos erros quadráticos sobe de 3 para 6,25. Escolhemos esses critérios para o exemplo.

### [Python](check.py) · [JavaScript](claims.mjs)

Compare as duas implementações com os mesmos valores esperados. Execute o comando nesta pasta.

```sh
python -B check.py
```

[OpenAI Codex · `gpt-6.3-astra` · `ultra` · Escopo da revisão e participação da IA](../../../../RESEARCH.md#pt-br)

[Etapas de revisão do conjunto da versão 05](../../../../RESEARCH.md#pt-br-05) · Anthropic Claude Code · `claude-fable-5-2` · `max` (conferência inicial), `medium` (interrupção e registro do andamento) · `claude-opus-5-6` · `high` (conferência complementar e parecer final)
