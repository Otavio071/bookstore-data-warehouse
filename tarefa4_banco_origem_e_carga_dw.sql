-- =====================================================================
-- TAREFA 4: Banco de origem (transacional) + dados de exemplo + carga no DW
-- Pré-requisito: rodar antes o script da Tarefa 3 (schema dw_livraria).
-- Rodar no pgAdmin (Query Tool), na mesma base onde está o dw_livraria.
-- =====================================================================


-- =====================================================================
-- PARTE 1: BANCO DE ORIGEM (OLTP) - schema livraria_oltp
-- =====================================================================
DROP SCHEMA IF EXISTS livraria_oltp CASCADE;
CREATE SCHEMA livraria_oltp;
SET search_path TO livraria_oltp;

CREATE TABLE livraria (
    id_livraria   INT PRIMARY KEY,
    nome          VARCHAR(150) NOT NULL,
    rua           VARCHAR(150) NOT NULL,
    numero        INT,
    bairro        VARCHAR(100) NOT NULL,
    cidade        VARCHAR(100) NOT NULL,
    complemento   VARCHAR(100)
);

CREATE TABLE vendedor (
    id_vendedor   INT PRIMARY KEY,
    nome          VARCHAR(150) NOT NULL,
    cpf           VARCHAR(14)  NOT NULL UNIQUE,
    idade         INT CHECK (idade >= 0)
);

CREATE TABLE comprador (
    id_comprador  INT PRIMARY KEY,
    nome          VARCHAR(150) NOT NULL,
    cpf           VARCHAR(14)  NOT NULL UNIQUE,
    idade         INT CHECK (idade >= 0)
);

CREATE TABLE livro (
    id_livro        INT PRIMARY KEY,
    titulo          VARCHAR(200) NOT NULL,
    autores         VARCHAR(250) NOT NULL,
    editora         VARCHAR(100) NOT NULL,
    ano_publicacao  INT NOT NULL,
    condicao        VARCHAR(20)  NOT NULL CHECK (condicao IN ('Novo', 'Usado'))
);

-- Histórico de preço: cada linha é um período em que o livro teve aquele preço
-- (data_fim NULL = preço vigente)
CREATE TABLE historico_preco (
    id_livro     INT NOT NULL REFERENCES livro (id_livro),
    preco        DECIMAL(10, 2) NOT NULL CHECK (preco >= 0),
    data_inicio  DATE NOT NULL,
    data_fim     DATE,
    PRIMARY KEY (id_livro, data_inicio)
);

-- id_vendedor NULL = venda sem vendedor (venda direta)
CREATE TABLE venda (
    id_venda      INT PRIMARY KEY,
    data_hora     TIMESTAMP NOT NULL,
    id_livraria   INT NOT NULL REFERENCES livraria (id_livraria),
    id_comprador  INT NOT NULL REFERENCES comprador (id_comprador),
    id_vendedor   INT REFERENCES vendedor (id_vendedor)
);

CREATE TABLE item_venda (
    id_venda        INT NOT NULL REFERENCES venda (id_venda),
    id_livro        INT NOT NULL REFERENCES livro (id_livro),
    quantidade      INT NOT NULL CHECK (quantidade > 0),
    preco_unitario  DECIMAL(10, 2) NOT NULL CHECK (preco_unitario >= 0),
    desconto        DECIMAL(10, 2) NOT NULL DEFAULT 0.00 CHECK (desconto >= 0),
    PRIMARY KEY (id_venda, id_livro)
);


-- =====================================================================
-- PARTE 2: DADOS DE EXEMPLO
-- =====================================================================
INSERT INTO livraria VALUES
 (1, 'Livraria Central', 'Rua João Pessoa',       120,  'Centro',            'Aracaju',       NULL),
 (2, 'Livraria Praia',   'Av. Santos Dumont',     800,  'Atalaia',           'Aracaju',       'Loja 12'),
 (3, 'Livraria Campus',  'Av. Marechal Rondon',   1000, 'Jardim Rosa Elze',  'São Cristóvão', NULL);

INSERT INTO vendedor VALUES
 (1, 'Mariana Lopes',  '111.222.333-44', 28),
 (2, 'Carlos Menezes', '222.333.444-55', 35),
 (3, 'Juliana Prado',  '333.444.555-66', 41);

INSERT INTO comprador VALUES
 (1, 'Ana Beatriz Souza', '444.555.666-77', 22),
 (2, 'Pedro Henrique',    '555.666.777-88', 31),
 (3, 'Larissa Andrade',   '666.777.888-99', 27),
 (4, 'Rafael Costa',      '777.888.999-00', 45),
 (5, 'Camila Ferreira',   '888.999.000-11', 19);

INSERT INTO livro VALUES
 (1, 'Dom Casmurro',          'Machado de Assis',        'Penguin-Companhia',   2019, 'Novo'),
 (2, 'Sapiens',               'Yuval Noah Harari',       'L&PM',                2015, 'Novo'),
 (3, 'Clean Code',            'Robert C. Martin',        'Alta Books',          2009, 'Novo'),
 (4, 'O Pequeno Príncipe',    'Antoine de Saint-Exupéry','Agir',                2015, 'Usado'),
 (5, 'Grande Sertão: Veredas','João Guimarães Rosa',     'Companhia das Letras',2019, 'Novo');

-- Livros 1, 3 e 5 tiveram mudança de preço (histórico)
INSERT INTO historico_preco (id_livro, preco, data_inicio, data_fim) VALUES
 (1,  39.90, '2026-01-01', '2026-05-31'),
 (1,  44.90, '2026-06-01', NULL),
 (2,  54.90, '2026-01-01', NULL),
 (3, 119.90, '2026-01-01', '2026-08-14'),
 (3,  99.90, '2026-08-15', NULL),
 (4,  15.00, '2026-01-01', NULL),
 (5,  79.90, '2026-01-01', '2026-08-31'),
 (5,  84.90, '2026-09-01', NULL);

-- Vendas 2, 6 e 9 são sem vendedor (id_vendedor NULL)
INSERT INTO venda (id_venda, data_hora, id_livraria, id_comprador, id_vendedor) VALUES
 (1,  '2026-03-10 10:15:00', 1, 1, 1),
 (2,  '2026-04-22 14:30:00', 2, 2, NULL),
 (3,  '2026-06-05 09:45:00', 1, 3, 2),
 (4,  '2026-07-18 16:20:00', 3, 4, 3),
 (5,  '2026-08-10 11:00:00', 2, 5, 1),
 (6,  '2026-08-20 15:10:00', 1, 1, NULL),
 (7,  '2026-09-03 17:40:00', 3, 2, 2),
 (8,  '2026-09-25 13:25:00', 2, 3, 3),
 (9,  '2026-10-12 10:05:00', 1, 4, NULL),
 (10, '2026-11-05 18:30:00', 3, 5, 1);

INSERT INTO item_venda (id_venda, id_livro, quantidade, preco_unitario, desconto) VALUES
 (1,  1, 1,  39.90,  0.00),
 (1,  2, 1,  54.90,  5.00),
 (2,  3, 1, 119.90,  0.00),
 (3,  1, 2,  44.90,  4.49),
 (3,  4, 1,  15.00,  0.00),
 (4,  2, 1,  54.90,  0.00),
 (5,  3, 1, 119.90, 10.00),
 (6,  3, 1,  99.90,  0.00),
 (6,  5, 1,  79.90,  0.00),
 (7,  5, 1,  84.90,  0.00),
 (7,  1, 1,  44.90,  0.00),
 (8,  4, 2,  15.00,  0.00),
 (9,  3, 1,  99.90,  9.99),
 (10, 2, 2,  54.90, 10.98),
 (10, 5, 1,  84.90,  0.00);


-- =====================================================================
-- PARTE 3: CARGA (ETL) DO OLTP PARA O DW
-- Ordem: dimensões primeiro, fato por último.
-- Pode ser rodada mais de uma vez sem duplicar dados.
-- =====================================================================
SET search_path TO dw_livraria;

-- 3.1 DIM_LIVRARIA
INSERT INTO dim_livraria (nome, rua, numero, bairro, cidade, complemento)
SELECT l.nome, l.rua, l.numero, l.bairro, l.cidade, l.complemento
FROM livraria_oltp.livraria l
WHERE NOT EXISTS (
    SELECT 1 FROM dim_livraria d
    WHERE d.nome = l.nome AND d.rua = l.rua AND d.cidade = l.cidade
);

-- 3.2 DIM_VENDEDOR (a linha sk_vendedor = 0 já existe: "Venda Direta / Sem Vendedor")
INSERT INTO dim_vendedor (nome, cpf, idade)
SELECT v.nome, v.cpf, v.idade
FROM livraria_oltp.vendedor v
WHERE NOT EXISTS (SELECT 1 FROM dim_vendedor d WHERE d.cpf = v.cpf);

-- 3.3 DIM_COMPRADOR
INSERT INTO dim_comprador (nome, cpf, idade)
SELECT c.nome, c.cpf, c.idade
FROM livraria_oltp.comprador c
WHERE NOT EXISTS (SELECT 1 FROM dim_comprador d WHERE d.cpf = c.cpf);

-- 3.4 DIM_LIVRO (uma linha por livro por período de preço = histórico)
INSERT INTO dim_livro (titulo, autores, editora, ano_publicacao, condicao,
                       preco, data_inicio, data_fim, atual)
SELECT l.titulo, l.autores, l.editora, l.ano_publicacao, l.condicao,
       h.preco, h.data_inicio, h.data_fim, (h.data_fim IS NULL)
FROM livraria_oltp.livro l
JOIN livraria_oltp.historico_preco h ON h.id_livro = l.id_livro
WHERE NOT EXISTS (
    SELECT 1 FROM dim_livro d
    WHERE d.titulo = l.titulo
      AND d.autores = l.autores
      AND d.condicao = l.condicao
      AND d.data_inicio = h.data_inicio
);

-- 3.5 DIM_TEMPO (uma linha por data/hora de venda)
INSERT INTO dim_tempo (data_completa, hora, dia, mes, trimestre, ano, dia_semana)
SELECT DISTINCT
    v.data_hora::date,
    v.data_hora::time,
    EXTRACT(DAY     FROM v.data_hora)::int,
    EXTRACT(MONTH   FROM v.data_hora)::int,
    EXTRACT(QUARTER FROM v.data_hora)::int,
    EXTRACT(YEAR    FROM v.data_hora)::int,
    CASE EXTRACT(DOW FROM v.data_hora)::int
        WHEN 0 THEN 'Domingo'
        WHEN 1 THEN 'Segunda-feira'
        WHEN 2 THEN 'Terça-feira'
        WHEN 3 THEN 'Quarta-feira'
        WHEN 4 THEN 'Quinta-feira'
        WHEN 5 THEN 'Sexta-feira'
        WHEN 6 THEN 'Sábado'
    END
FROM livraria_oltp.venda v
WHERE NOT EXISTS (
    SELECT 1 FROM dim_tempo t
    WHERE t.data_completa = v.data_hora::date AND t.hora = v.data_hora::time
);

-- 3.6 FATO_VENDA
--  - vendedor NULL na origem vira sk_vendedor = 0
--  - o livro é buscado na versão de preço vigente na data da venda
INSERT INTO fato_venda (sk_livro, sk_vendedor, sk_comprador, sk_livraria, sk_tempo,
                        quantidade, valor_bruto, valor_desconto, valor_liquido)
SELECT
    dl.sk_livro,
    COALESCE(dv.sk_vendedor, 0),
    dc.sk_comprador,
    dli.sk_livraria,
    dt.sk_tempo,
    i.quantidade,
    i.quantidade * i.preco_unitario,
    i.desconto,
    i.quantidade * i.preco_unitario - i.desconto
FROM livraria_oltp.item_venda i
JOIN livraria_oltp.venda v       ON v.id_venda = i.id_venda
JOIN livraria_oltp.livro l       ON l.id_livro = i.id_livro
JOIN livraria_oltp.comprador c   ON c.id_comprador = v.id_comprador
JOIN livraria_oltp.livraria lv   ON lv.id_livraria = v.id_livraria
LEFT JOIN livraria_oltp.vendedor ve ON ve.id_vendedor = v.id_vendedor
JOIN dim_livro dl ON dl.titulo = l.titulo
                 AND dl.autores = l.autores
                 AND dl.condicao = l.condicao
                 AND v.data_hora::date >= dl.data_inicio
                 AND (dl.data_fim IS NULL OR v.data_hora::date <= dl.data_fim)
JOIN dim_comprador dc   ON dc.cpf = c.cpf
JOIN dim_livraria  dli  ON dli.nome = lv.nome AND dli.rua = lv.rua AND dli.cidade = lv.cidade
LEFT JOIN dim_vendedor dv ON dv.cpf = ve.cpf
JOIN dim_tempo dt ON dt.data_completa = v.data_hora::date AND dt.hora = v.data_hora::time
ON CONFLICT DO NOTHING;


-- =====================================================================
-- PARTE 4: VERIFICAÇÃO (para mostrar no vídeo)
-- =====================================================================

-- 4.1 Contagem: origem x DW (itens de venda devem ser iguais às linhas da fato = 15)
SELECT 'OLTP item_venda' AS tabela, COUNT(*) AS linhas FROM livraria_oltp.item_venda
UNION ALL SELECT 'DW fato_venda',   COUNT(*) FROM dw_livraria.fato_venda
UNION ALL SELECT 'DW dim_livro',    COUNT(*) FROM dw_livraria.dim_livro
UNION ALL SELECT 'DW dim_vendedor', COUNT(*) FROM dw_livraria.dim_vendedor
UNION ALL SELECT 'DW dim_comprador',COUNT(*) FROM dw_livraria.dim_comprador
UNION ALL SELECT 'DW dim_livraria', COUNT(*) FROM dw_livraria.dim_livraria
UNION ALL SELECT 'DW dim_tempo',    COUNT(*) FROM dw_livraria.dim_tempo;

-- 4.2 Histórico de preço na dimensão livro (mostra o SCD tipo 2)
SELECT sk_livro, titulo, preco, data_inicio, data_fim, atual
FROM dw_livraria.dim_livro
ORDER BY titulo, data_inicio;

-- 4.3 Vendas sem vendedor (devem aparecer com sk_vendedor = 0)
SELECT t.data_completa, l.titulo, v.nome AS vendedor, f.valor_liquido
FROM dw_livraria.fato_venda f
JOIN dw_livraria.dim_vendedor v ON v.sk_vendedor = f.sk_vendedor
JOIN dw_livraria.dim_livro    l ON l.sk_livro    = f.sk_livro
JOIN dw_livraria.dim_tempo    t ON t.sk_tempo    = f.sk_tempo
WHERE f.sk_vendedor = 0
ORDER BY t.data_completa;

-- 4.4 Conferência: o preço cobrado na venda bate com o preço da versão do livro?
SELECT t.data_completa, l.titulo, l.preco AS preco_dw,
       f.valor_bruto / f.quantidade AS preco_cobrado
FROM dw_livraria.fato_venda f
JOIN dw_livraria.dim_livro l ON l.sk_livro = f.sk_livro
JOIN dw_livraria.dim_tempo t ON t.sk_tempo = f.sk_tempo
ORDER BY t.data_completa, l.titulo;

-- 4.5 Exemplo de consulta analítica: faturamento líquido por livraria e trimestre
SELECT li.nome AS livraria, t.ano, t.trimestre, SUM(f.valor_liquido) AS faturamento
FROM dw_livraria.fato_venda f
JOIN dw_livraria.dim_livraria li ON li.sk_livraria = f.sk_livraria
JOIN dw_livraria.dim_tempo    t  ON t.sk_tempo     = f.sk_tempo
GROUP BY li.nome, t.ano, t.trimestre
ORDER BY t.ano, t.trimestre, li.nome;
