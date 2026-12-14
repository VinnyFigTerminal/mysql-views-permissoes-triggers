-- Execute após 01_company_views.sql com uma conta administradora.
-- O MySQL gera as senhas e as devolve no resultado da criação das contas.
CREATE USER IF NOT EXISTS 'company_gerente'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
CREATE USER IF NOT EXISTS 'company_empregado'@'localhost' IDENTIFIED BY RANDOM PASSWORD;

GRANT SELECT ON company_views.vw_empregados_por_localidade TO 'company_gerente'@'localhost';
GRANT SELECT ON company_views.vw_departamentos_gerentes TO 'company_gerente'@'localhost';
GRANT SELECT ON company_views.vw_projetos_por_empregados TO 'company_gerente'@'localhost';
GRANT SELECT ON company_views.vw_projetos_departamentos_gerentes TO 'company_gerente'@'localhost';
GRANT SELECT ON company_views.vw_empregados_com_dependentes TO 'company_gerente'@'localhost';
GRANT SELECT ON company_views.vw_cadastro_empregados TO 'company_gerente'@'localhost';

GRANT SELECT ON company_views.vw_meu_perfil TO 'company_empregado'@'localhost';
