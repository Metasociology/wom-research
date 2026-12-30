# Quantas vezes contamos a mesma entrada?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

Várias trajetórias simuladas podem usar o mesmo pareamento. Por isso, o número de chamadas pode superar o de entradas distintas. Duas implementações podem coincidir nos valores e divergir quanto às entradas aceitas. As três verificações se limitam aos exemplos simulados já existentes.

[Registro da pesquisa e contribuições da IA](../../RESEARCH.md#pt-br-input-checks) · [results.json](results.json) · [results.schema.json](results.schema.json)

<a name="ranks"></a>

## Postos médios e pareamentos separados

Os 46 pareamentos identificados por trajetória, ano e valor de referência usam 30 entradas distintas. As 34 coincidências com a tabela 1 correspondem a 18 entradas. As 36 coincidências com os valores de 2007 do texto correspondem a 20.

Os empates recebem o posto médio. Duas entradas coincidem quando os dois valores de referência e a sequência de trios de citações iniciais, citações finais e número de artigos são iguais. Verifica-se se os totais marginais anuais são preservados e se as citações acumuladas nunca diminuem. Comparam-se inteiros para verificar se a correlação entre postos centrados cai no intervalo de arredondamento. Algumas entradas atendem às duas leituras. As 72 entradas fixas distintas dão 0/72 em ambas. Nos pareamentos separados, 34/72 e 36/72 continuam a indicar o número de comparações atingíveis. As 30 entradas não constituem amostras independentes. Não se verificou se uma única trajetória satisfaz vários anos ao mesmo tempo.

[Postos de citações e fonte](../citation-ranks/README.pt-BR.md) · [histories.json](../citation-ranks/histories.json) · [pairs.json](../citation-ranks/pairs.json)

## Quando a resposta sobre mudança na saúde é uma lista ou um objeto

A passagem de 779 para 780 meses marca o limite de 65 anos. Mesmo após as demais verificações, o código Python anterior gerava 63 exceções para cada resposta final `[]`, `[1]` e `{}`. Em 28.224 chamadas, o número de exceções caiu de 189 para 0. Os 28.035 resultados anteriores foram mantidos. Nos outros 189 casos, aplicaram-se as regras anteriores aos quatro primeiros campos e o quinto ficou indeterminado. O terceiro e o quarto também ficam indeterminados se as entradas não forem booleanas. A grade combina 6×14×7×3×16 opções para cinco argumentos. O programa reconstrói a decisão anterior nessa grade. Também conferimos diretamente o código público anterior. Os 192 exemplos de limites, incluindo listas de pessoas, são contados à parte.

[Entradas de saúde](../health-networks/README.pt-BR.md#input-boundaries) · [H25_cut](../health-networks/rules/c/rules.py)

## Concordância de valores e critérios de rejeição

Nos 111 exemplos originais de 24 regras de redes sociais, as implementações coincidiram em 87 resultados e 24 rejeições. Foram feitas 150 tentativas por exemplo, somando −1, 1, 2, −3 ou 7 a um inteiro selecionado. Valores booleanos foram excluídos. Das 16.650 tentativas, 3.300 repetiram a entrada por falta de um inteiro elegível.

Em 8.615 chamadas os resultados coincidiram e em 7.434 ambas as implementações rejeitaram a entrada. Houve 0 chamadas com retorno exclusivo do Python. As 601 chamadas em que o SQLite retornou um valor e o Python rejeitou a entrada representam 101 das 2.303 combinações distintas de regra e argumentos. As consultas permitem reproduzir a diferença. O retorno de um valor não garante a validade da entrada. A concordância das outras 20 regras se limita a esses casos. Por exemplo, com um limiar de participação de −1, o Python rejeita a entrada e o SQLite retorna as proporções dos grupos.

|Regra|Tentativas|Só SQLite|Entradas distintas desse grupo|Condições de rejeição no Python e frequências|
|---|---:|---:|---:|---|
|R13|600|356|47|Comportamento 176 e relato 180 fora de {0, 1}|
|C02|750|144|14|Contagens negativas de colegas 70 e roteiristas 67, anos decorridos negativos 7|
|C10|750|12|3|Limiar de participação negativo 12|
|C16|750|89|37|Contatos 10 e escores de sintomas 11 negativos, solidão fora de 1–4 em 68 casos|

[Teoria](../social-capital/studies/claims/theory/README.pt-BR.md) · [Redes](../social-capital/studies/claims/networks/README.pt-BR.md) · [Saúde](../social-capital/studies/claims/health/README.pt-BR.md) · [Contagens das 24 regras](network_counts.tsv) · [diagnostic.sql](diagnostic.sql)

## Reprodução e fontes

Execute na raiz do repositório. Verificado com Python 3.12.10 e SQLite 3.49.1. A ordem de entrada segue os arquivos de theory, networks e health, com semente 9. Comparam-se os objetos na ordem dos campos e os booleanos como 0 ou 1. A tolerância numérica absoluta é de 10⁻¹¹. Não foram usados registros individuais nem se reestimaram modelos.

```sh
python -I -B references/input-checks/check.py
```

[check.py](check.py) · [Registro da pesquisa e contribuições da IA](../../RESEARCH.md#pt-br-input-checks) · [LICENSING.md](../../LICENSING.md#pt-br)
