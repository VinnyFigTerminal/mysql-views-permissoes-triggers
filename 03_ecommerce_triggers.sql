CREATE DATABASE IF NOT EXISTS ecommerce_triggers CHARACTER SET utf8mb4;
USE ecommerce_triggers;

CREATE TABLE IF NOT EXISTS conta_usuario (
    id INT UNSIGNED PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    email VARCHAR(254) NOT NULL UNIQUE,
    criada_em DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS conta_usuario_excluida (
    arquivo_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    conta_id INT UNSIGNED NOT NULL,
    nome VARCHAR(120) NOT NULL,
    email VARCHAR(254) NOT NULL,
    criada_em DATETIME(6) NOT NULL,
    excluida_em DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    excluida_por VARCHAR(288) NOT NULL
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS colaborador (
    id INT UNSIGNED PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    salario_base DECIMAL(12, 2) NOT NULL,
    CHECK (salario_base >= 0)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS historico_salario (
    historico_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    colaborador_id INT UNSIGNED NOT NULL,
    salario_anterior DECIMAL(12, 2) NOT NULL,
    salario_novo DECIMAL(12, 2) NOT NULL,
    alterado_em DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    alterado_por VARCHAR(288) NOT NULL
) ENGINE = InnoDB;

DROP TRIGGER IF EXISTS trg_conta_usuario_before_delete;
DROP TRIGGER IF EXISTS trg_colaborador_before_update;

DELIMITER $$
CREATE TRIGGER trg_conta_usuario_before_delete
BEFORE DELETE ON conta_usuario
FOR EACH ROW
BEGIN
    INSERT INTO conta_usuario_excluida (conta_id, nome, email, criada_em, excluida_por)
    VALUES (OLD.id, OLD.nome, OLD.email, OLD.criada_em, USER());
END$$

CREATE TRIGGER trg_colaborador_before_update
BEFORE UPDATE ON colaborador
FOR EACH ROW
BEGIN
    IF NOT (NEW.salario_base <=> OLD.salario_base) THEN
        INSERT INTO historico_salario (colaborador_id, salario_anterior, salario_novo, alterado_por)
        VALUES (OLD.id, OLD.salario_base, NEW.salario_base, USER());
    END IF;
END$$
DELIMITER ;

-- Demonstração de exclusão, contratação e reajuste. O ROLLBACK reverte os dados.
START TRANSACTION;
INSERT INTO conta_usuario (id, nome, email)
VALUES (9001, 'Pessoa de Teste', 'conta.teste@example.com');
DELETE FROM conta_usuario WHERE id = 9001;
SELECT conta_id, nome, email, excluida_em, excluida_por
FROM conta_usuario_excluida WHERE conta_id = 9001;

INSERT INTO colaborador (id, nome, salario_base)
VALUES (9001, 'Colaborador de Teste', 3500.00);
UPDATE colaborador SET salario_base = 3850.00 WHERE id = 9001;
UPDATE colaborador SET nome = 'Colaborador Atualizado' WHERE id = 9001;
SELECT colaborador_id, salario_anterior, salario_novo, alterado_em, alterado_por
FROM historico_salario WHERE colaborador_id = 9001;
ROLLBACK;
