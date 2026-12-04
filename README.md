# 🏢 TechMart Corporate Systems — Banco de Dados Corporativo

Projeto completo de modelagem, implantação, inteligência de negócio, automação e segurança de banco de dados relacional (**MySQL**) desenvolvido para centralizar e blindar a operação da rede nacional **TechMart Corporate Systems**.

---

## 📖 Contexto Empresarial (O Problema Resolvido)

A **TechMart Corporate Systems** é uma rede nacional de tecnologia e equipamentos corporativos em rápida expansão. Anteriormente, cada filial controlava suas vendas, estoque e equipe em **planilhas isoladas**, gerando graves gargalos operacionais para a diretoria:
* ❌ **Furo de estoque:** Produtos eram vendidos sem saldo disponível na prateleira.
* ❌ **Dados duplicados:** Clientes e categorias eram cadastrados repetidamente sem padronização.
* ❌ **Falta de rastreabilidade gerencial:** Impossibilidade de cruzar quem vendeu o quê, em qual filial e qual era a hierarquia de supervisão da equipe.
* ❌ **Vulnerabilidade e falta de contingência:** Qualquer funcionário conseguia alterar preços sem deixar rastros de auditoria, além da ausência de rotina de backup em caso de falha no servidor.

Para solucionar esse cenário, foi projetado e implantado o banco de dados corporativo **`db_techmart`** ao longo de **3 Sprints de Trabalho**.

---

## 📁 Estrutura do Repositório

| Arquivo | Descrição |
| :--- | :--- |
| `01_sprint1_ddl.sql` | Criação do banco `db_techmart`, tabelas normalizadas (3FN), chaves primárias/estrangeiras e regras de integridade. |
| `02_sprint2_dml_dql.sql` | Carga inicial de dados operacionais e 10 consultas estratégicas de Business Intelligence (DQL). |
| `03_sprint3_automacao_dcl.sql` | Stored Procedures, Functions, Triggers de estoque/faturamento e controle de acesso (DCL). |
| `04_backup_db_techmart_full.sql` | Backup lógico completo (estrutura + dados + rotinas) para contingência e recuperação de desastres. |

---

## 🏗️ Sprint 1: Estruturação e Modelagem (DDL)

Modelagem relacional estruturada na **Terceira Forma Normal (3FN)**, eliminando planilhas isoladas e garantindo integridade referencial e prevenção de duplicidades.

### Entidades Principais (`db_techmart`):
* **Geografia (`regioes`, `filiais`):** Organização das unidades físicas por regiões de atuação, com restrições de unicidade (`UNIQUE`) para nomes de lojas e regiões.
* **Recursos Humanos (`departamentos`, `colaboradores`):** Controle de lotação por filial e departamento (permitindo trainees em rotação sem departamento fixo) e **autorrelacionamento hierárquico** (`id_supervisor`) para mapear a cadeia de liderança.
* **Clientes (`clientes`):** Cadastro unificado para **Pessoa Física (PF)** e **Pessoa Jurídica (PJ)** com validação de documento único (`CPF`/`CNPJ`).
* **Catálogo (`categorias`, `produtos`):** Gestão de mercadorias com preço unitário e controle de saldo em estoque (iniciando em `0` por padrão).
* **Operação de Vendas (`pedidos`, `itens_pedido`):** Registro de vendas por filial e vendedor (suportando vendas anônimas de balcão sem cliente identificado) e detalhamento dos itens com preço praticado no momento da compra.
* **Auditoria (`log_auditoria_operacoes`):** Trilha de auditoria automática registrando data/hora, tipo de operação, descrição do evento e usuário executor.

---

## 📥 Sprint 2: Carga de Dados e Inteligência de Negócio (DML & DQL)

### Parte 2.1 — Carga Inicial
População controlada do banco respeitando a hierarquia de chaves estrangeiras (regiões, filiais, departamentos, colaboradores, clientes PF/PJ, catálogo de produtos e histórico de pedidos).

### Parte 2.2 — Relatórios Executivos (10 Consultas Estratégicas)
Desenvolvimento de queries analíticas para apoiar a tomada de decisão da diretoria:
1. **Desempenho das Lojas:** Ranking de faturamento total, volume de pedidos e ticket médio por filial (`GROUP BY`, `ORDER BY`).
2. **Capital Parado em Estoque:** Identificação de categorias com mais de R$ 25.000,00 imobilizados em mercadorias (`HAVING`).
3. **Auditoria de Vendas Identificadas:** Cruzamento completo entre pedidos, clientes PF/PJ, filiais e vendedores (`INNER JOIN`).
4. **Custo de Pessoal por Área:** Folha salarial e headcount de todos os setores, incluindo departamentos recém-criados sem equipe (`LEFT JOIN`).
5. **Revisão do Catálogo de Categorias:** Listagem de produtos e categorias garantindo a exibição de categorias vazias utilizando `RIGHT JOIN`.
6. **Mapa de Liderança:** Organograma completo cruzando colaboradores e seus respectivos supervisores imediatos (`SELF JOIN`).
7. **Salários Acima do Padrão:** Filtro de colaboradores com remuneração superior à média salarial da empresa (`Subquery`).
8. **Campanha de Marketing (Ativos vs. Inativos):** Segmentação de clientes com histórico de compras (`EXISTS`) e clientes sem pedidos para reativação (`NOT EXISTS`).
9. **Mapeamento Geográfico Unificado:** Consolidação de cidades de atuação entre clientes e filiais (`UNION`).
10. **Premiação de Vendedores Destaque:** Cálculo de performance individual comparada à média da equipe comercial utilizando **CTE (`WITH`)**.

---

## ⚙️ Sprint 3: Automação, Segurança e Contingência (DCL & Rotinas)

### Parte 3.1 — Automação Comercial
* **Procedure `sp_aplicar_desconto_categoria`:** Aplica reajustes promocionais em massa por categoria com trava de segurança (bloqueia descontos `<= 0%` ou `> 50%` via `SIGNAL SQLSTATE`) e registra a ação no log de auditoria.
* **Function `fn_classificar_fidelidade_cliente`:** Classifica automaticamente o nível de relacionamento do cliente com base no histórico de compras (`DIAMANTE`, `OURO`, `PRATA` ou `PROSPECT`).

### Parte 3.2 — Blindagem Reativa de Estoque e Faturamento (Triggers)
* **`BEFORE INSERT` em `itens_pedido`:** Bloqueia vendas acima do saldo disponível em prateleira (eliminando o furo de estoque) e preenche automaticamente o preço oficial do catálogo caso seja omitido.
* **`AFTER INSERT` em `itens_pedido`:** Realiza a baixa automática no estoque do produto, recalcula o valor total do pedido e registra o evento na auditoria.
* **`AFTER DELETE` em `itens_pedido`:** Estorna automaticamente as unidades devolvidas ao estoque, abate o valor do pedido e grava o estorno na auditoria.

### Parte 3.3 — Segurança da Informação e Controle de Acesso (DCL)
Implementação do princípio do menor privilégio com criação de perfis específicos e revogação de acessos diretos:
* **`admin_dba@localhost`:** Controle administrativo total (`ALL PRIVILEGES WITH GRANT OPTION`).
* **`gerente_comercial@localhost`:** Acesso de leitura global e execução de rotinas promocionais/fidelidade (com permissão de `UPDATE` direto em `produtos` revogada após auditoria via `REVOKE`).
* **`operador_pdv@localhost`:** Acesso restrito à frente de caixa (`SELECT` em clientes/produtos e `SELECT/INSERT` em pedidos e itens).

### Parte 3.4 — Contingência
* Exportação completa da estrutura, dados, rotinas e gatilhos no arquivo `04_backup_db_techmart_full.sql`.

---

## 🛠️ Tecnologias Utilizadas
* **Banco de Dados:** MySQL 8.0+
* **Ferramentas:** MySQL Workbench / VS Code / Git & GitHub

--- 
 
 ## 👩‍💻 Autoria

Desenvolvido por **Isabela Ferreira** — Curso Técnico em Desenvolvimento de Sistemas (2º Semestre - LIMA).