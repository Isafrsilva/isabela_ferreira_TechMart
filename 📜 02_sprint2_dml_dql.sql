-- ==============================================================
-- HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
-- CANDIDATO(A): Isabela Ferreira da Silva
-- TURMA: 1° DEV | DATA: 09/12
-- ARQUIVO: 02_sprint1_ddl.sql
-- ==============================================================

USE db_TechMart;

-- 2. INSERÇÃO DOS DADOS (DML)

INSERT INTO regiao (id_regiao, nome_regiao) VALUES
(1, 'Sudeste'),
(2, 'Sul'),
(3, 'Nordeste');

select * from regiao;

INSERT INTO filial (id_filial, nome_filial, cidade, id_regiao) VALUES
(10, 'TechMart SP Paulista', 'São Paulo', 1),
(20, 'TechMart RJ Copacabana', 'Rio de Janeiro', 1),
(30, 'TechMart PR Curitiba', 'Curitiba', 2),
(40, 'TechMart PE Recife', 'Recife', 3);

select * from filial;

INSERT INTO departamentos (id_departamentos, nome_departamentos) VALUES
(1, 'TI & Inovação'),
(2, 'Comercial & Vendas'),
(3, 'Recursos Humanos'),
(4, 'Logística & Suprimentos');

select * from departamentos;

INSERT INTO colaboradores (id_colaboradores, nome, email_cooperativo, cargo, salario, id_filial, id_departamentos, id_supervisor) VALUES
(1, 'Fernando Silva', 'fernando@techmart.com', 'Diretor Geral', 12000.00, 10, 2, NULL),
(2, 'Roberto Costa', 'roberto@techmart.com', 'Líder de TI', 8500.00, 10, 1, 1),
(3, 'Mariana Souza', 'mariana@techmart.com', 'Analista de Sistemas', 5800.00, 10, 1, 2),
(4, 'Lucas Oliveira', 'lucas@techmart.com', 'Executivo de Vendas', 4200.00, 10, 2, 1),
(5, 'Camilla Rocha', 'camilla@techmart.com', 'Gerente Regional', 9000.00, 20, 2, 1),
(6, 'Gabriel Santos', 'gabriel@techmart.com', 'Vendedor Pleno', 3400.00, 20, 2, 5),
(7, 'Patrícia Melo', 'patricia@techmart.com', 'Analista de RH', 4600.00, 30, 3, 5),
(8, 'Diego Ferreira', 'diego@techmart.com', 'Trainee Corporativo', 2100.00, 40, NULL, 3);

select * from colaboradores;

INSERT INTO clientes (id_clientes, nome, documento, tipo_cliente, cidade_cliente) VALUES
(101, 'Alpha Tech Solutions SA', '11.222.333/0001-01', 'PJ', 'São Paulo'),
(102, 'Ana Beatriz Nogueira', '123.456.789-00', 'PF', 'São Paulo'),
(103, 'Carlos Eduardo Lopes', '234.567.890-11', 'PF', 'Rio de Janeiro'),
(104, 'SulVarejo Comércio LTDA', '44.555.666/0001-99', 'PJ', 'Curitiba'),
(105, 'Fernanda Vasconcelos', '345.678.901-22', 'PF', 'Belo Horizonte'),
(106, 'Nordeste Digital ME', '77.888.999/0001-55', 'PJ', 'Recife');

select * from clientes;

INSERT INTO categorias (id_categorias, nome_categorias) VALUES
(1, 'Hardware & Notebooks'),
(2, 'Periféricos & Acessórios'),
(3, 'Redes & Servidores'),
(4, 'Mobiliário Corporativo');

select * from categorias;

INSERT INTO produto (id_produto, nome_produto, preco_unitario, estoque, id_categoriaS) VALUES
(1001, 'Notebook Pro Workstation', 6000.00, 20, 1),
(1002, 'SSD NVMe 1TB Ultra', 500.00, 40, 1),
(1003, 'Mouse Vertical Ergonômico', 200.00, 60, 2),
(1004, 'Teclado Mecânico RGB', 400.00, 35, 2),
(1005, 'Switch Gigabit 24 Portas', 1500.00, 12, 3),
(1006, 'Roteador Wi-Fi 6 Mesh', 800.00, 25, 3);

select * from produto;

INSERT INTO pedidos (id_pedido, data_pedido, id_clientes, id_filial, id_colaboradores, valor_total) VALUES
(5001, '2026-10-01', 101, 10, 4, 13000.00),
(5002, '2026-10-03', 102, 10, 4, 600.00),
(5003, '2026-10-05', 103, 20, 6, 3000.00),
(5004, '2026-10-10', 104, 30, 7, 1600.00),
(5005, '2026-10-12', 101, 10, 4, 1500.00),
(5006, '2026-10-15', NULL, 20, 6, 400.00);

select * from pedidos;

INSERT INTO itens_pedido (id_pedido, id_produto, quantidade, preco_unitario) VALUES
(5001, 1001, 2, 6000.00),
(5001, 1002, 2, 500.00),
(5002, 1003, 1, 200.00),
(5002, 1004, 1, 400.00),
(5003, 1005, 2, 1500.00),
(5004, 1006, 2, 800.00),
(5005, 1002, 3, 500.00),
(5006, 1003, 2, 200.00);

select * from itens_pedido;

-- ============================================================================
-- AS 10 DEMANDAS DE RELATÓRIOS DA DIRETORIA (DQL)
-- ============================================================================

-- 1. Desempenho das Lojas:
SELECT
    f.nome_filial AS filial,
    COUNT(p.id_pedido) AS total_pedidos,
    SUM(p.valor_total) AS faturamento_total,
    AVG(p.valor_total) AS ticket_medio
FROM filial f
INNER JOIN pedidos p ON f.id_filial = p.id_filial
GROUP BY f.id_filial, f.nome_filial
ORDER BY faturamento_total DESC;

-- 2. Capital Parado em Estoque:
SELECT
    c.nome_categorias AS categoria,
    COUNT(pr.id_produto) AS qtd_produtos_diferentes,
    SUM(pr.preco_unitario * pr.estoque) AS valor_total_estoque
FROM categorias c
INNER JOIN produto pr ON c.id_categorias = pr.id_categorias
GROUP BY c.id_categorias, c.nome_categorias
HAVING SUM(pr.preco_unitario * pr.estoque) > 25000.00;

-- 3. Auditoria de Vendas Identificadas:
SELECT
    p.id_pedido AS numero_pedido,
    p.data_pedido,
    cl.nome AS cliente,
    cl.tipo_cliente AS tipo_pessoa,
    f.nome_filial AS filial,
    co.nome AS vendedor,
    p.valor_total
FROM pedidos p
INNER JOIN clientes cl ON p.id_clientes = cl.id_clientes
INNER JOIN filial f ON p.id_filial = f.id_filial
INNER JOIN colaboradores co ON p.id_colaboradores = co.id_colaboradores;


-- 4. Custo de Pessoal por Área:
SELECT
    d.nome_departamentos AS setor,
    COUNT(c.id_colaboradores) AS qtd_funcionarios,
    COALESCE(SUM(c.salario), 0) AS custo_folha_salarial
FROM departamentos d
LEFT JOIN colaboradores c ON d.id_departamentos = c.id_departamentos
GROUP BY d.id_departamentos, d.nome_departamentos;

-- 5. Revisão do Catálogo de Categorias:
SELECT
    c.nome_categorias AS categoria,
    p.nome_produto AS produto,
    p.preco_unitario
FROM produto p
RIGHT JOIN categorias c ON p.id_categorias = c.id_categorias;


-- 6. Mapa de Liderança:
SELECT
    c.nome AS colaborador,
    c.cargo AS cargo_colaborador,
    c.salario,
    s.nome AS supervisor,
    s.cargo AS cargo_supervisor
FROM colaboradores c
LEFT JOIN colaboradores s ON c.id_supervisor = s.id_colaboradores;

-- 7. Salários Acima do Padrão da Empresa
SELECT
    c.nome AS colaborador,
    c.cargo,
    c.salario,
    f.nome_filial AS filial
FROM colaboradores c
INNER JOIN filial f ON c.id_filial = f.id_filial
WHERE c.salario > (SELECT AVG(salario) FROM colaboradores);


-- 8a. Campanha de Marketing: 
SELECT
    c.id_clientes,
    c.nome,
    c.cidade_cliente
FROM clientes c
WHERE EXISTS (
    SELECT 1
    FROM pedidos p
    WHERE p.id_clientes = c.id_clientes
);

-- 8b. Campanha de Marketing:
SELECT
    c.id_clientes,
    c.nome,
    c.cidade_cliente
FROM clientes c
WHERE NOT EXISTS (
    SELECT 1
    FROM pedidos p
    WHERE p.id_clientes = c.id_clientes
);

-- 9. Mapeamento Geográfico Unificado
SELECT
    nome,
    cidade_cliente AS cidade,
    'Cliente' AS origem
FROM clientes
UNION ALL
SELECT
nome_filial AS nome,
cidade,
'Filial' AS origem
FROM filial;

-- 10. Premiação de Vendedores Destaque
WITH VendasPorVendedor AS (
    SELECT
	c.id_colaboradores,
	c.nome AS vendedor,
	SUM(p.valor_total) AS total_vendido
    FROM colaboradores c
    INNER JOIN pedidos p ON c.id_colaboradores = p.id_colaboradores
    GROUP BY c.id_colaboradores, c.nome
)
SELECT
    vendedor,
    total_vendido
FROM VendasPorVendedor
WHERE total_vendido > (SELECT AVG(total_vendido) FROM VendasPorVendedor);
