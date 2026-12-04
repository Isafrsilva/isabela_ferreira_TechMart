-- ==============================================================
-- HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
-- CANDIDATO(A): Isabela Ferreira da Silva
-- TURMA: 1° DEV | DATA: 09/12
-- ARQUIVO: 03_sprint3_automacao_dcl
-- ==============================================================

USE db_TechMart;

-- =============================================
-- Parte 3.1: Automação de Processos Comerciais
-- =============================================

DROP PROCEDURE IF EXISTS sp_aplicar_desconto_categoria;
-- 1. Campanha Promocional Automatizada
DELIMITER //

CREATE PROCEDURE sp_aplicar_desconto_categoria(
    IN p_id_categoria INT,
    IN p_percentual_desconto DECIMAL(5,2)
)
BEGIN
    DECLARE v_qtd_afetada INT DEFAULT 0;

    IF p_percentual_desconto <= 0 OR p_percentual_desconto > 50 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'ERRO: O desconto deve ser maior que 0% e no máximo 50%.';
    ELSE
        UPDATE produto
        SET preco_unitario = preco_unitario * (1 - (p_percentual_desconto / 100))
        WHERE id_categoria = p_id_categoria; -- Confira se na sua tabela é id_categoria ou id_categorias

        SET v_qtd_afetada = ROW_COUNT();

        INSERT INTO log_auditoria_operacoes (tipo_operacao, descricao, usuario_bd)
        VALUES (
            'PROCEDURE',
            CONCAT('Desconto de ', p_percentual_desconto, '% aplicado na categoria ID: ', p_id_categoria, '. Produtos atualizados: ', v_qtd_afetada),
            USER()
        );
    END IF;
END //

DELIMITER ;

-- 2. Classificador Automático de Clientes
DELIMITER //

CREATE FUNCTION fn_classificar_fidelidade_cliente(p_id_cliente INT)
RETURNS VARCHAR(30)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total_gasto DECIMAL(10,2) DEFAULT 0.00;
    DECLARE v_categoria VARCHAR(30);

    SELECT COALESCE(SUM(valor_total), 0.00)
    INTO v_total_gasto
    FROM pedidos
    WHERE id_cliente = p_id_cliente;

    IF v_total_gasto > 10000.00 THEN
        SET v_categoria = 'DIAMANTE';
    ELSEIF v_total_gasto >= 2000.00 THEN
        SET v_categoria = 'OURO';
    ELSEIF v_total_gasto >= 1.00 THEN
        SET v_categoria = 'PRATA';
    ELSE
        SET v_categoria = 'PROSPECT (SEM COMPRAS)';
    END IF;

    RETURN v_categoria;
END //

DELIMITER ;

-- ======================================================
-- Parte 3.2: Blindagem Reativa de estoque e faturamento
-- ======================================================

-- 1. Barreira Contra furo de estoque e preenchimento de preço
DELIMITER //

CREATE TRIGGER trg_validar_estoque_before_insert
BEFORE INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    DECLARE v_estoque_atual INT;
    DECLARE v_preco_tabela DECIMAL(10,2);

    SELECT quantidade_estoque, preco_unitario
    INTO v_estoque_atual, v_preco_tabela
    FROM produtos
    WHERE id_produto = NEW.id_produto;

    IF v_estoque_atual < NEW.quantidade THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'ERRO DE AUDITORIA: Estoque insuficiente para realizar a venda!';
    END IF;

    IF NEW.preco_unitario IS NULL OR NEW.preco_unitario <= 0 THEN
        SET NEW.preco_unitario = v_preco_tabela;
    END IF;
END //

DELIMITER ;

-- 2. Baixa de prateleira e atualização da conta
DELIMITER //

CREATE TRIGGER trg_atualizar_estoque_e_pedido_after_insert
AFTER INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    UPDATE produtos
    SET quantidade_estoque = quantidade_estoque - NEW.quantidade
    WHERE id_produto = NEW.id_produto;

    UPDATE pedidos
    SET valor_total = COALESCE(valor_total, 0) + (NEW.quantidade * NEW.preco_unitario)
    WHERE id_pedido = NEW.id_pedido;

    INSERT INTO log_auditoria_operacoes (tipo_operacao, descricao, usuario_bd)
    VALUES (
        'TRIGGER_INSERT',
        CONCAT('Baixa de ', NEW.quantidade, ' un. do produto ID ', NEW.id_produto, ' no pedido ID ', NEW.id_pedido),
        USER()
    );
END //

DELIMITER ;


-- ======================================================
-- Parte 3.3: Perfis de acesso e segurança da informação 
-- ======================================================

-- 1. Administrador do banco 
CREATE USER 'admin_dba'@'localhost' IDENTIFIED BY 'Dba@Tech2026';
GRANT ALL PRIVILEGES ON db_techmart.* TO 'admin_dba'@'localhost' WITH GRANT OPTION;

-- 2. Grente comercial 
CREATE USER 'gerente_comercial'@'localhost' IDENTIFIED BY 'Gerente@2026';
GRANT SELECT ON db_techmart.* TO 'gerente_comercial'@'localhost';
GRANT INSERT, UPDATE ON db_techmart.produto TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON PROCEDURE db_techmart.sp_aplicar_desconto_categoria TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON FUNCTION db_techmart.fn_classificar_fidelidade_cliente TO 'gerente_comercial'@'localhost';

-- 3. Operador de Caixa
CREATE USER 'operador_pdv'@'localhost' IDENTIFIED BY 'Pdv@2026';
GRANT SELECT ON db_techmart.produto TO 'operador_pdv'@'localhost';
GRANT SELECT ON db_techmart.clientes TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON db_techmart.pedidos TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON db_techmart.itens_pedido TO 'operador_pdv'@'localhost';

FLUSH PRIVILEGES;

-- 4. Ajuste de auditoria 
REVOKE INSERT, UPDATE ON db_techmart.produto FROM 'gerente_comercial'@'localhost';

FLUSH PRIVILEGES;
