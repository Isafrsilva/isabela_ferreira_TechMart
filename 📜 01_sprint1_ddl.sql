-- ==============================================================
-- HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
-- CANDIDATO(A): Isabela Ferreira da Silva
-- TURMA: 1° DEV | DATA: 09/12
-- ARQUIVO: 01_sprint1_ddl.sql
-- ==============================================================

CREATE DATABASE IF NOT EXISTS db_TechMart;
USE db_TechMart;

-- 1: Atuação Geográfica

CREATE TABLE IF NOT EXISTS regiao  (
    id_regiao INT PRIMARY KEY AUTO_INCREMENT,
    nome_regiao VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS filial (
    id_filial INT PRIMARY KEY AUTO_INCREMENT,
    nome_filial VARCHAR(50) NOT NULL UNIQUE,
    cidade VARCHAR(50),
    id_regiao INT, 
	FOREIGN KEY (id_regiao) REFERENCES regiao(id_regiao)
);

-- 2: Estrutura de pessoas e liderança

CREATE TABLE IF NOT EXISTS departamentos (
id_departamentos INT PRIMARY KEY AUTO_INCREMENT,
nome_departamentos VARCHAR(50) NOT NULL UNIQUE 
);

CREATE TABLE colaboradores (
    id_colaboradores INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(50) NOT NULL UNIQUE,
    email_cooperativo VARCHAR(50),
    cargo VARCHAR(50),
    salario DECIMAL(10, 2),
    id_filial INT,
    id_departamentos INT,
    id_supervisor INT,
    FOREIGN KEY (id_filial) REFERENCES filial(id_filial),
    FOREIGN KEY (id_departamentos) REFERENCES departamentos(id_departamentos),
    FOREIGN KEY (id_supervisor) REFERENCES colaboradores(id_colaboradores)
);

  -- 3: Carteira de Clientes
   CREATE TABLE IF NOT EXISTS clientes (
    id_clientes INT PRIMARY KEY AUTO_INCREMENT, 
    nome VARCHAR(100) NOT NULL UNIQUE,
    tipo_cliente VARCHAR(20),
    documento VARCHAR(20),
    cidade_cliente VARCHAR(20)
    );
   
   -- 4: Catálogo e mercadorias
   
   CREATE TABLE IF NOT EXISTS categorias (
    id_categorias INT PRIMARY KEY AUTO_INCREMENT, 
    nome_categorias VARCHAR(50) NOT NULL UNIQUE
    );

CREATE TABLE IF NOT EXISTS produto (
    id_produto INT PRIMARY KEY AUTO_INCREMENT, 
    nome_produto VARCHAR(50) NOT NULL UNIQUE,
    preco_unitario DECIMAL(10, 2),
    id_categorias INT, 
    estoque INT, 
    FOREIGN KEY (id_categorias) REFERENCES categorias(id_categorias)
    );

    -- 5: Operação de Vendas
CREATE TABLE IF NOT EXISTS pedidos (
    id_pedido INT PRIMARY KEY AUTO_INCREMENT,
    data_pedido DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_clientes INT NULL,
    id_filial INT NOT NULL,
    id_colaboradores INT NOT NULL,
    valor_total DECIMAL(10, 2),
    FOREIGN KEY (id_clientes) REFERENCES clientes(id_clientes),
    FOREIGN KEY (id_filial) REFERENCES filial(id_filial),
    FOREIGN KEY (id_colaboradores) REFERENCES colaboradores(id_colaboradores)
);

CREATE TABLE IF NOT EXISTS itens_pedido (
    id_item_pedido INT PRIMARY KEY AUTO_INCREMENT,
    id_pedido INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido),
    FOREIGN KEY (id_produto) REFERENCES produto(id_produto)
);

-- 6: Rastreabilidade do Sistema
CREATE TABLE IF NOT EXISTS log_auditoria_operacoes (
    id_log INT PRIMARY KEY AUTO_INCREMENT,
    data_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tipo_operacao VARCHAR(50) NOT NULL,
    descricao TEXT NOT NULL,
    usuario_banco VARCHAR(100) NOT NULL
);

    

   
    





    
    
    

   
    




