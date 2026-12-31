# Com que antecedência é possível identificar os artigos que terminarão no topo?

[English](README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md)

[Primeira linha de pesquisa · wom-research](../../README.pt-BR.md#topics) › [Tema 3 · Citações e avaliação da pesquisa](../../INDEX.pt-BR.md#topic-3)

Saber quantos líderes finais foram identificados cedo deixa em aberto a comparação de acurácia. Também importa quantos artigos entraram na seleção inicial. Verificamos se trajetórias sintéticas que respeitam os totais anuais e a sobreposição dos grupos superiores reproduzem a correlação de postos de todos os artigos.

## R-G · Os 20% superiores e os acertos

Seguimos Stern (2014), pp. 3–4 e 8–9, tabelas 11 e 12. As coortes de 2006 incluem 8715 artigos de economia em 184 periódicos e 2983 de ciência política em 79 periódicos. Mantemos as exigências de indicadores dos periódicos e o tipo documental artigo. Excluímos revisões e a coorte de 1999. As citações acumuladas em 2006–2012 incluem o primeiro ano.

Dos D líderes de 2012, K estavam entre os E iniciais. A proporção publicada é K/D. O ganho em acertos em relação a classificar todos fora do grupo superior é 2K−E. Desempatamos as citações por uma ordem fixa de periódicos fictícios e incluímos todos os que continuarem empatados. Arredondamos os tamanhos nominais dos grupos dos 1, 2, 5, 10 e 20% superiores para inteiros e as proporções para três casas decimais, com metades para cima. Mantemos os tamanhos finais nominais e usamos o menor K compatível.

Preservamos as contagens acumuladas não decrescentes por artigo, os totais anuais e 60 proporções. Três casos variam as citações perto do corte dos 20% superiores de 2006. Outros três distribuem citações entre alguns líderes. Em economia, D=1743 e K=889 dão diferenças de +35, 0, −1 artigos. Em ciência política, D=597 e K=302 dão +7, 0, −1. Em economia, para 2009, 37586/95771 resulta em 39.2% após arredondamento e a tabela 1 registra 39.5%. Mantivemos os totais. A causa é desconhecida.

## R-F · Atribuições fixas e duas passagens

Atribuímos postos médios aos empates de citações e calculamos a correlação de Pearson entre postos. Para seis séries sintéticas por área comparamos cada ano de 2006–2011 com 2012. Há 12 valores de referência publicados. Para 2007, em economia e ciência política respectivamente, a tabela 1 da p. 4 indica 0.729 e 0.723 e o texto da p. 5 indica 0.723 e 0.724. As atribuições originais coincidem em 0/72 nas duas leituras. O intervalo do valor publicado p é [p−0.0005, p+0.0005).

## R-P · Pareamento de dois anos por vez

Mantemos cada distribuição de frequências e impedimos quedas. Ordenar as duas listas no mesmo sentido maximiza a correlação. Para minimizá-la, percorremos as contagens finais da menor para a maior e escolhemos a maior contagem inicial admissível. Se antes foi atribuída uma menor, a troca de parceiros mantém a admissibilidade e não aumenta o produto escalar.

Com postos médios o máximo fica abaixo do intervalo em 36 casos de 2006, 2010 e 2011. Os dois mínimos da ciência política em 2007, 0.723990995865 e 0.723553827515, ficam acima do intervalo da tabela e dentro do intervalo do texto. Construções separadas alcançam 34/72 valores da tabela ou 36/72 do texto. Elas não garantem uma trajetória que satisfaça vários anos ou preserve também as proporções superiores.

Os 46 pareamentos identificados por trajetória, ano e valor de referência usam 30 entradas distintas. As 34 coincidências com a tabela 1 correspondem a 18 entradas. As 36 coincidências com os valores de 2007 do texto correspondem a 20. [Quantas vezes contamos a mesma entrada?](../input-checks/README.pt-BR.md#ranks)

## R-B · Empates e limites inferiores

Em ordem crescente usamos o posto médio, a primeira posição empatada, a última posição empatada e o posto denso. Os máximos ficam aquém do intervalo em 36, 48, 12, 12 casos respectivamente. Os mínimos o ultrapassam em 2, 12, 0, 0 casos para a tabela e 0, 12, 0, 0 para o texto. Inverter ambas as ordenações troca a primeira e a última posição. Só verificamos construções individuais para os postos médios.

Os z artigos sem citações iniciais empatam. Para os postos médios finais centrados, B é a soma dos quadrados e C e Q são a soma e a soma dos quadrados dos z valores inferiores. Usar a média nesse bloco preserva o produto escalar máximo. Com estas distribuições finais sintéticas fixas, o limite de Cauchy–Schwarz abaixo exige pelo menos 244 artigos citados de economia e 92 de ciência política em 2006. A condição por si só não basta. Desconhecemos as atribuições reais e a função usada pelo autor nos empates.

`ρ ≤ √((B−Q+C²/z)/B)   (B>0, z>0)`

## Reprodução e alcance

Execute na raiz do repositório com a biblioteca padrão do Python 3.10 ou superior. Usamos ponto decimal. Quedas e mudanças nas frequências marginais são rejeitadas. Cada linha indica contagem inicial, contagem final e número de artigos. A verificação empírica exige trajetórias por artigo e a regra de desempate do autor.

O Python verifica todos os exemplos e entradas inválidas. O Node.js 18 ou superior confere com as mesmas séries sintéticas as comparações originais de postos, os pareamentos e as exclusões por pontuação.

```sh
python -B references/citation-ranks/check.py
node references/citation-ranks/crosscheck.cjs
```

Saída esperada (Python) — `R-G +35/+7 0 -1 | R-F 0/72 | R-P [34, 36] | R-B … | tiny 276`

[panels.py](panels.py) · [extrema.py](extrema.py) · [inputs.json](inputs.json) · [histories.json](histories.json) · [pairs.json](pairs.json) · [check.py](check.py) · [crosscheck.cjs](crosscheck.cjs)

## Fontes

Stern, D. I. (2014). [High-Ranked Social Science Journal Articles Can Be Identified from Early Citation Information](https://doi.org/10.1371/journal.pone.0112520). *PLOS ONE*, 9(11), e112520.

R1.0 · [Alegações](claims.json) · [Esquema](schema.json) · [Registro](../../RESEARCH.md#pt-br-18) · [Condições](../../LICENSING.md#pt-br)
