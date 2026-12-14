CREATE DATABASE IF NOT EXISTS company_views CHARACTER SET utf8mb4;
USE company_views;

CREATE TABLE IF NOT EXISTS departamento (
    id INT UNSIGNED PRIMARY KEY,
    nome VARCHAR(100) NOT NULL
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS departamento_localidade (
    departamento_id INT UNSIGNED NOT NULL,
    cidade VARCHAR(100) NOT NULL,
    PRIMARY KEY (departamento_id, cidade),
    FOREIGN KEY (departamento_id) REFERENCES departamento (id)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS empregado (
    id INT UNSIGNED PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    departamento_id INT UNSIGNED NOT NULL,
    cidade VARCHAR(100) NOT NULL,
    login_mysql VARCHAR(32) CHARACTER SET ascii COLLATE ascii_bin UNIQUE,
    UNIQUE (departamento_id, id),
    FOREIGN KEY (departamento_id, cidade)
        REFERENCES departamento_localidade (departamento_id, cidade)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS gerencia (
    departamento_id INT UNSIGNED PRIMARY KEY,
    empregado_id INT UNSIGNED NOT NULL,
    FOREIGN KEY (departamento_id, empregado_id)
        REFERENCES empregado (departamento_id, id)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS projeto (
    id INT UNSIGNED PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    departamento_id INT UNSIGNED NOT NULL,
    FOREIGN KEY (departamento_id) REFERENCES departamento (id)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS alocacao_projeto (
    projeto_id INT UNSIGNED NOT NULL,
    empregado_id INT UNSIGNED NOT NULL,
    PRIMARY KEY (projeto_id, empregado_id),
    FOREIGN KEY (projeto_id) REFERENCES projeto (id),
    FOREIGN KEY (empregado_id) REFERENCES empregado (id)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS dependente (
    id INT UNSIGNED PRIMARY KEY,
    empregado_id INT UNSIGNED NOT NULL,
    nome VARCHAR(120) NOT NULL,
    FOREIGN KEY (empregado_id) REFERENCES empregado (id)
) ENGINE = InnoDB;

INSERT INTO departamento (id, nome) VALUES
    (1, 'Engenharia'), (2, 'Operações'), (3, 'Pesquisa')
ON DUPLICATE KEY UPDATE id = departamento.id;

INSERT INTO departamento_localidade (departamento_id, cidade) VALUES
    (1, 'São Paulo'), (1, 'Curitiba'), (2, 'Recife'), (3, 'Curitiba')
ON DUPLICATE KEY UPDATE departamento_id = departamento_localidade.departamento_id;

INSERT INTO empregado (id, nome, departamento_id, cidade, login_mysql) VALUES
    (101, 'Helena Lima', 1, 'São Paulo', NULL),
    (102, 'Rafael Alves', 1, 'Curitiba', 'company_empregado'),
    (103, 'Camila Costa', 1, 'São Paulo', NULL),
    (104, 'Bruno Santos', 2, 'Recife', NULL),
    (105, 'Joana Ribeiro', 2, 'Recife', NULL)
ON DUPLICATE KEY UPDATE id = empregado.id;

INSERT INTO gerencia (departamento_id, empregado_id) VALUES (1, 101), (2, 104)
ON DUPLICATE KEY UPDATE departamento_id = gerencia.departamento_id;

INSERT INTO projeto (id, nome, departamento_id) VALUES
    (11, 'Portal', 1), (12, 'Logística', 2), (13, 'Laboratório', 3)
ON DUPLICATE KEY UPDATE id = projeto.id;

INSERT INTO alocacao_projeto (projeto_id, empregado_id) VALUES
    (11, 101), (11, 102), (11, 104), (12, 104), (12, 105)
ON DUPLICATE KEY UPDATE projeto_id = alocacao_projeto.projeto_id;

INSERT INTO dependente (id, empregado_id, nome) VALUES
    (1, 101, 'Clara Lima'), (2, 101, 'Pedro Lima'), (3, 102, 'Lucas Alves')
ON DUPLICATE KEY UPDATE id = dependente.id;

-- 1. Empregados por departamento e localidade, inclusive filiais vazias.
CREATE OR REPLACE SQL SECURITY DEFINER VIEW vw_empregados_por_localidade AS
SELECT d.id AS departamento_id, d.nome AS departamento, l.cidade,
       COUNT(e.id) AS total_empregados
FROM departamento_localidade AS l
JOIN departamento AS d ON d.id = l.departamento_id
LEFT JOIN empregado AS e
    ON e.departamento_id = l.departamento_id AND e.cidade = l.cidade
GROUP BY d.id, d.nome, l.cidade;

-- 2. Departamentos e gerentes, inclusive departamentos sem gerente.
CREATE OR REPLACE SQL SECURITY DEFINER VIEW vw_departamentos_gerentes AS
SELECT d.id AS departamento_id, d.nome AS departamento,
       e.id AS gerente_id, e.nome AS gerente
FROM departamento AS d
LEFT JOIN gerencia AS g ON g.departamento_id = d.id
LEFT JOIN empregado AS e ON e.id = g.empregado_id;

-- 3. Total de empregados por projeto. A consulta consumidora define a ordem.
CREATE OR REPLACE SQL SECURITY DEFINER VIEW vw_projetos_por_empregados AS
SELECT p.id AS projeto_id, p.nome AS projeto,
       COUNT(a.empregado_id) AS total_empregados
FROM projeto AS p
LEFT JOIN alocacao_projeto AS a ON a.projeto_id = p.id
GROUP BY p.id, p.nome;

-- 4. Projetos com o departamento responsável e seu gerente.
CREATE OR REPLACE SQL SECURITY DEFINER VIEW vw_projetos_departamentos_gerentes AS
SELECT p.id AS projeto_id, p.nome AS projeto, dg.departamento_id,
       dg.departamento, dg.gerente_id, dg.gerente
FROM projeto AS p
JOIN vw_departamentos_gerentes AS dg ON dg.departamento_id = p.departamento_id;

-- 5. Empregados com dependentes e indicação se exercem gerência.
CREATE OR REPLACE SQL SECURITY DEFINER VIEW vw_empregados_com_dependentes AS
SELECT e.id AS empregado_id, e.nome AS empregado,
       COUNT(*) AS total_dependentes,
       CASE WHEN EXISTS (
           SELECT 1 FROM gerencia AS g WHERE g.empregado_id = e.id
       ) THEN 'Sim' ELSE 'Não' END AS eh_gerente
FROM empregado AS e
JOIN dependente AS dp ON dp.empregado_id = e.id
GROUP BY e.id, e.nome;

-- View gerencial complementar para listar todos os empregados.
CREATE OR REPLACE SQL SECURITY DEFINER VIEW vw_cadastro_empregados AS
SELECT e.id AS empregado_id, e.nome AS empregado, d.nome AS departamento, e.cidade
FROM empregado AS e
JOIN departamento AS d ON d.id = e.departamento_id;

-- USER() identifica o login da sessão mesmo em uma view SECURITY DEFINER.
CREATE OR REPLACE SQL SECURITY DEFINER VIEW vw_meu_perfil AS
SELECT e.id AS empregado_id, e.nome AS empregado
FROM empregado AS e
WHERE e.login_mysql = SUBSTRING_INDEX(USER(), '@', 1);
