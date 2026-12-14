USE company_views;

SELECT * FROM vw_empregados_por_localidade
ORDER BY departamento_id, cidade;

SELECT * FROM vw_departamentos_gerentes
ORDER BY departamento_id;

SELECT * FROM vw_projetos_por_empregados
ORDER BY total_empregados DESC, projeto_id;

SELECT * FROM vw_projetos_departamentos_gerentes
ORDER BY projeto_id;

SELECT * FROM vw_empregados_com_dependentes
ORDER BY empregado_id;
