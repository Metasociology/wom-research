# O custo de deixar passar uma citação muda a escolha do modelo?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[Primeira linha de pesquisa · wom-research](../../README.pt-BR.md#topics) › [Tema 3 · Citações e avaliação da pesquisa](../../INDEX.pt-BR.md#topic-3)

Mesmo quando uma omissão custa metade de um falso positivo, as métricas publicadas deixam em aberto qual é o melhor modelo. Na votação entre seis modelos, também importa em quais frases os erros coincidem.

## V-L · Decisões diferentes com as mesmas métricas publicadas

Usamos a p. 4541 e as seis linhas de ACL-cite na tabela 2 da p. 4542 de Gosangi et al. (2021). Após a divisão por documento, os modelos preveem rótulos extraídos de marcas de citação em 542081 frases de teste. O rótulo não estabelece a obrigação acadêmica de citar. Excluímos outros conjuntos de dados, estudos anteriores e agregados por seção. A soma das partições fica 2 documentos e 358 frases abaixo da tabela 3. A causa é desconhecida. Mantivemos o tamanho publicado do teste.

A ordem é SC, SPC, os SSM de 4, 8 e 16 frases e o SSM de 16 com títulos de seção (H, p. 4543). Com rótulos comuns, limitamos o número de positivos m a 60932–61041. Enumeramos matrizes de confusão inteiras dentro de ±0.0005, incluindo os extremos, da precisão, da revocação e da F1 da classe positiva e da F1 ponderada pela frequência real de cada classe. Não examinamos valores fora desse intervalo.

Se um falso positivo custa 1 e uma omissão custa x≥0, a perda é FP+x·FN. H tem mais verdadeiros positivos que cada concorrente i. A perda de H é estritamente menor se e somente se x ultrapassa T abaixo. Ao variar as matrizes com m comum, a vitória estrita é possível se e somente se x > 797/1706 e garantida se e somente se x > 896/1621. Empates nos limites ficam de fora. Com m=60945 e x=1/2 a perda do modelo de quatro frases menos a de H pode ser +111/2 ou −171/2.

`F1_weighted = (m·F1₊ + (542081−m)·F1₋)/542081`

`T = maxᵢ (FP_H − FPᵢ)/(TP_H − TPᵢ)`

## V-K · Quantos votos bastam?

Fixamos os verdadeiros e falsos positivos de cada modelo no exemplo de +111/2. Em cada classe real de n frases, cᵢ conta as previsões positivas do modelo i. As duas desigualdades abaixo são necessárias e suficientes para que exatamente y frases recebam pelo menos k votos. Atribuímos ao grupo vencedor o máximo possível de votos de cada modelo e o restante ao outro grupo. Preencher posições consecutivas em círculo em cada grupo mantém a diferença entre os totais por frase em no máximo um.

A perda de H é 39083/2. Com pelo menos 4 votos os extremos da perda são 2650 e 73705/2. Com pelo menos 3 são 0 e 70451/2. Só a segunda regra aceita o empate em três a três.

`Σ min(cᵢ,y) ≥ k·y`

`Σ max(cᵢ−y,0) ≤ (k−1)(n−y)`

## V-J · Todas as tabelas conjuntas de cinco modelos bastam?

Dois exemplos sintéticos coincidem em cada classe real para qualquer subconjunto de até cinco modelos. Às frases positivas acrescentamos uma ocorrência de cada padrão de seis bits com um número ímpar de uns em um caso e par no outro. Omitir qualquer bit elimina a diferença. Os seis modelos identificam em conjunto 21851 e 21852 positivos reais. Com pelo menos 4 votos há 21857 e 21867 verdadeiros positivos e 0 falsos positivos nos dois casos. A perda da votação menos a de H é +5/2 e −5/2. As previsões conjuntas e os custos reais são desconhecidos. Não treinamos novamente os modelos nem estimamos o efeito causal do contexto.

## Reprodução e alcance

Execute na raiz do repositório com a biblioteca padrão do Python 3.10 ou superior. Usamos ponto decimal. Contagens fora do intervalo e valores não inteiros são rejeitados. O desempenho real exige previsões conjuntas por frase.

O Python verifica todos os exemplos e entradas inválidas. O Node.js 18 ou superior confere separadamente os limites de custo, os intervalos de votação e as duas tabelas conjuntas.

```sh
python -B references/citation-votes/check.py
node references/citation-votes/crosscheck.cjs
```

Saída esperada (Python) — `V-L 797/1706 896/1621 | V-K 4 and 3 | V-J +5/2 -5/2 | tiny 1059`

[loss.py](loss.py) · [vote.py](vote.py) · [overlap.py](overlap.py) · [results.json](results.json) · [check.py](check.py) · [crosscheck.cjs](crosscheck.cjs)

## Fontes

Gosangi, R., Arora, R., Gheisarieha, M., Mahata, D., & Zhang, H. (2021). [On the Use of Context for Predicting Citation Worthiness of Sentences in Scholarly Articles](https://doi.org/10.18653/v1/2021.naacl-main.359). *NAACL-HLT*, 4539–4545. [ACL-cite](https://doi.org/10.5281/zenodo.4651554) (p. 4541, n. 5).

V1.0 · [Alegações](claims.json) · [Esquema](schema.json) · [Registro](../../RESEARCH.md#pt-br-17) · [Condições](../../LICENSING.md#pt-br)
