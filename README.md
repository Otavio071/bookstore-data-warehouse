# 📚 Data Warehouse para Rede de Livrarias
🎥 **Vídeo de apresentação:** https://youtu.be/7UnJIWphj9Y?si=JS3-efci-1goTzOh
<img width="1456" height="824" alt="image" src="https://github.com/user-attachments/assets/6be03c92-81e7-4675-8483-e05599095cab" />


Modelagem dimensional (esquema estrela) e carga ETL em SQL para um Data Warehouse de vendas de uma rede de livrarias, em **PostgreSQL**.

Projeto em grupo da disciplina de **Engenharia de Dados** (Ciência da Computação, UFS).

## Visão geral

O projeto parte de um banco transacional (OLTP) com livrarias, livros, vendedores, compradores, vendas e histórico de preços, e o transforma em um Data Warehouse pensado para análise: faturamento por livraria e período, vendas por livro, desempenho de vendedores e perfil de compradores.

## Modelo dimensional

![Esquema estrela do DW](modelo-dw.png)

**Tabela fato**

- `fato_venda`: uma linha por **item de venda** (livro × venda). Medidas: `quantidade`, `valor_bruto`, `valor_desconto` e `valor_liquido`.

**Dimensões**

| Dimensão | Descrição |
|---|---|
| `dim_livro` | Dados do livro e seu preço. Mantém **histórico de preços** (uma linha por período de preço, com `data_inicio`, `data_fim` e `atual`). |
| `dim_vendedor` | Vendedores. A linha `sk_vendedor = 0` representa vendas sem vendedor. |
| `dim_comprador` | Compradores. |
| `dim_livraria` | Lojas da rede, com endereço. |
| `dim_tempo` | Data e hora da venda, com dia, mês, trimestre, ano e dia da semana. |

## Decisões de modelagem e ETL

- **Histórico de preços (SCD tipo 2):** cada mudança de preço de um livro gera uma nova linha em `dim_livro`. Ao carregar a fato, cada venda é ligada à versão do livro cujo período de preço cobre a data da venda, então o valor histórico fica preservado.
- **Vendas sem vendedor:** na origem o vendedor pode ser nulo. No DW, essas vendas apontam para `sk_vendedor = 0` ("Venda Direta / Sem Vendedor"), o que evita chaves nulas na tabela fato.
- **Chaves substitutas:** as dimensões usam chaves `sk_*` próprias do DW. A carga localiza cada registro pela chave natural (CPF para vendedor e comprador; nome, rua e cidade para a livraria; título, autores, condição e início do período de preço para o livro).
- **Ordem de carga:** dimensões primeiro, fato por último.
- **Reexecutável:** a carga usa `NOT EXISTS` nas dimensões e `ON CONFLICT DO NOTHING` na fato, então pode ser rodada mais de uma vez sem duplicar dados.

## Estrutura do repositório

```
.
├── README.md
├── modelo-dw.png                           # diagrama do esquema estrela
├── tarefa3_modelo_dw.sql                   # Tarefa 3: criação do schema dw_livraria
└── tarefa4_banco_origem_e_carga_dw.sql     # Tarefa 4: banco de origem, dados de exemplo e ETL
```

## Como executar

Requisitos: PostgreSQL e o pgAdmin (ou `psql`).

1. Execute o script da **Tarefa 3**, que cria o schema `dw_livraria` com as dimensões e a fato.
2. Na mesma base, execute o script da **Tarefa 4**. Ele:
   - recria o schema de origem `livraria_oltp` e insere os dados de exemplo (3 livrarias, 3 vendedores, 5 compradores, 5 livros, 10 vendas e 15 itens de venda);
   - carrega o DW (dimensões e depois a fato);
   - roda consultas de verificação no final.

## Verificação

O fim do script da Tarefa 4 traz consultas para conferir a carga:

1. contagem de linhas na origem e no DW (a fato deve ter o mesmo número de linhas que os itens de venda, 15 nos dados de exemplo);
2. histórico de preços na `dim_livro`;
3. vendas sem vendedor, ligadas a `sk_vendedor = 0`;
4. conferência entre o preço cobrado na venda e o preço da versão do livro no DW;
5. exemplo analítico: faturamento líquido por livraria e trimestre.

```sql
SELECT li.nome AS livraria, t.ano, t.trimestre, SUM(f.valor_liquido) AS faturamento
FROM dw_livraria.fato_venda f
JOIN dw_livraria.dim_livraria li ON li.sk_livraria = f.sk_livraria
JOIN dw_livraria.dim_tempo    t  ON t.sk_tempo     = f.sk_tempo
GROUP BY li.nome, t.ano, t.trimestre
ORDER BY t.ano, t.trimestre, li.nome;
```
## Autoria

| Parte | Responsável |
|---|---|
| Tabela desenhada | Bruno Henrique |
| Tarefa 3: modelo dimensional e criação do schema do DW | Felipe Ramos |
| Tarefa 4: banco de origem, dados de exemplo e carga (ETL) | Otávio Augusto Batista Santos Filho |

## Tecnologias

PostgreSQL · SQL (DDL/DML) · Modelagem dimensional · ETL · pgAdmin


