CREATE DATABASE IF NOT EXISTS DB_TechMarica;
USE DB_TechMarica;

-- ==========================================
-- 1. DDL: CRIAÇÃO DAS TABELAS
-- ==========================================

CREATE TABLE Funcionarios (
    id_funcionario INT AUTO_INCREMENT PRIMARY KEY,
    nome_completo VARCHAR(100) NOT NULL,
    area_atuacao VARCHAR(50) NOT NULL,
    situacao ENUM('Ativo', 'Inativo') DEFAULT 'Ativo',
    data_admissao DATE NOT NULL
);

CREATE TABLE Maquinas (
    id_maquina INT AUTO_INCREMENT PRIMARY KEY,
    codigo_maquina VARCHAR(20) UNIQUE NOT NULL,
    nome_modelo VARCHAR(50) NOT NULL,
    tipo VARCHAR(50) NOT NULL
);

CREATE TABLE Produtos (
    id_produto INT AUTO_INCREMENT PRIMARY KEY,
    codigo_interno VARCHAR(20) UNIQUE NOT NULL,
    nome_comercial VARCHAR(100) NOT NULL,
    custo_producao DECIMAL(10, 2) NOT NULL,
    id_resp_tecnico INT,
    data_criacao_catalogo DATE NOT NULL,
    CONSTRAINT fk_prod_func FOREIGN KEY (id_resp_tecnico) REFERENCES Funcionarios(id_funcionario)
);

CREATE TABLE Ordens_Producao (
    id_ordem INT AUTO_INCREMENT PRIMARY KEY,
    id_produto INT NOT NULL,
    id_maquina INT NOT NULL,
    id_funcionario_autorizou INT NOT NULL,
    data_inicio DATETIME NOT NULL,
    data_conclusao DATETIME NULL,
    status_ordem VARCHAR(20) DEFAULT 'AGUARDANDO',
    CONSTRAINT fk_ordem_prod FOREIGN KEY (id_produto) REFERENCES Produtos(id_produto),
    CONSTRAINT fk_ordem_maq FOREIGN KEY (id_maquina) REFERENCES Maquinas(id_maquina),
    CONSTRAINT fk_ordem_func FOREIGN KEY (id_funcionario_autorizou) REFERENCES Funcionarios(id_funcionario)
);

-- ==========================================
-- 2. DML: INSERÇÃO DE DADOS
-- ==========================================

INSERT INTO Funcionarios (nome_completo, area_atuacao, situacao, data_admissao) VALUES
('Carlos Silva', 'Engenharia', 'Ativo', '2018-03-15'),
('Mariana Costa', 'Produção', 'Ativo', '2020-01-10'),
('Roberto Alves', 'Manutenção', 'Inativo', '2015-06-20'),
('Fernanda Lima', 'Controle de Qualidade', 'Ativo', '2021-09-05'),
('João Souza', 'Engenharia', 'Ativo', '2019-11-11');

INSERT INTO Maquinas (codigo_maquina, nome_modelo, tipo) VALUES
('MQ-001', 'Pick & Place Yamaha', 'Montagem SMT'),
('MQ-002', 'Forno de Refusão T962', 'Soldagem'),
('MQ-003', 'Braço Robótico Kuka', 'Montagem Final');

INSERT INTO Produtos (codigo_interno, nome_comercial, custo_producao, id_resp_tecnico, data_criacao_catalogo) VALUES
('SENSOR-01', 'Sensor de Umidade DHT11', 15.50, 1, '2019-01-10'),
('MOD-WIFI', 'Módulo ESP8266 Wi-Fi', 22.00, 5, '2020-05-15'),
('PLACA-MAIN', 'Placa Controladora IoT', 85.90, 1, '2021-02-20'),
('DISPLAY-LCD', 'Display LCD 16x2', 12.30, 4, '2018-11-05'),
('FONTE-5V', 'Fonte Chaveada 5V 2A', 18.75, 1, '2022-08-01');

INSERT INTO Ordens_Producao (id_produto, id_maquina, id_funcionario_autorizou, data_inicio, data_conclusao, status_ordem) VALUES
(1, 1, 2, '2023-10-01 08:00:00', '2023-10-01 12:00:00', 'FINALIZADA'),
(2, 2, 2, '2023-10-02 09:30:00', NULL, 'EM PRODUÇÃO'),
(3, 1, 5, '2023-10-03 14:00:00', NULL, 'AGUARDANDO'),
(1, 3, 2, '2023-10-04 10:00:00', '2023-10-04 16:00:00', 'FINALIZADA'),
(5, 2, 5, '2023-10-05 08:15:00', NULL, 'EM PRODUÇÃO');

-- ==========================================
-- 3. CONSULTAS (SELECT, JOINS, FUNÇÕES)
-- ==========================================

-- Listagem completa das ordens
SELECT 
    O.id_ordem, P.nome_comercial, M.nome_modelo, F.nome_completo, 
    DATE_FORMAT(O.data_inicio, '%d/%m/%Y %H:%i') AS Data_Inicio, O.status_ordem
FROM Ordens_Producao O
JOIN Produtos P ON O.id_produto = P.id_produto
JOIN Maquinas M ON O.id_maquina = M.id_maquina
JOIN Funcionarios F ON O.id_funcionario_autorizou = F.id_funcionario;

-- Funcionários inativos
SELECT * FROM Funcionarios WHERE situacao = 'Inativo';

-- Contagem de produtos por responsável
SELECT F.nome_completo, COUNT(P.id_produto) AS Qtd 
FROM Produtos P JOIN Funcionarios F ON P.id_resp_tecnico = F.id_funcionario 
GROUP BY F.nome_completo;

-- Produtos começando com 'S'
SELECT * FROM Produtos WHERE nome_comercial LIKE 'S%';

-- Idade do produto
SELECT nome_comercial, TIMESTAMPDIFF(YEAR, data_criacao_catalogo, CURDATE()) AS Anos_Catalogo FROM Produtos;

-- ==========================================
-- 4. VIEW
-- ==========================================

CREATE OR REPLACE VIEW vw_resumo_producao AS
SELECT 
    O.id_ordem, P.nome_comercial, M.codigo_maquina, F.nome_completo AS Autorizado_Por, 
    O.status_ordem,
    CASE WHEN O.data_conclusao IS NOT NULL THEN 'Concluído' ELSE 'Em Andamento' END AS Situacao
FROM Ordens_Producao O
JOIN Produtos P ON O.id_produto = P.id_produto
JOIN Maquinas M ON O.id_maquina = M.id_maquina
JOIN Funcionarios F ON O.id_funcionario_autorizou = F.id_funcionario;

-- ==========================================
-- 5. STORED PROCEDURE
-- ==========================================

DELIMITER $$
CREATE PROCEDURE sp_registrar_ordem (IN p_id_produto INT, IN p_id_func INT, IN p_id_maq INT)
BEGIN
    INSERT INTO Ordens_Producao (id_produto, id_maquina, id_funcionario_autorizou, data_inicio, status_ordem)
    VALUES (p_id_produto, p_id_maq, p_id_func, NOW(), 'EM PRODUÇÃO');
    SELECT 'Ordem registrada com sucesso' AS Mensagem;
END $$
DELIMITER ;

-- ==========================================
-- 6. TRIGGER
-- ==========================================

DELIMITER $$
CREATE TRIGGER trg_atualiza_status_conclusao
BEFORE UPDATE ON Ordens_Producao
FOR EACH ROW
BEGIN
    IF OLD.data_conclusao IS NULL AND NEW.data_conclusao IS NOT NULL THEN
        SET NEW.status_ordem = 'FINALIZADA';
    END IF;
END $$
DELIMITER ;