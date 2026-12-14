# Views, permissões e gatilhos em MySQL

Projeto em MySQL 8.4 com dois cenários independentes. O banco **Company** usa views para consultas gerenciais e restringe o acesso conforme a conta. O banco **E-commerce** arquiva contas antes da exclusão e registra alterações de salário-base.

## Como executar

Em uma instância de demonstração, abra os arquivos no MySQL Workbench ou execute os comandos abaixo no Bash ou no Prompt de Comando. Use uma conta administradora com permissões para criar bancos, views, contas e gatilhos.

```bash
mysql --default-character-set=utf8mb4 -u root -p < 01_company_views.sql
mysql --default-character-set=utf8mb4 -u root -p < 02_permissoes.sql
mysql --default-character-set=utf8mb4 -u root -p < 03_ecommerce_triggers.sql
mysql --default-character-set=utf8mb4 -u root -p < 04_consultas_company.sql
```

Na primeira execução de `02_permissoes.sql`, guarde as senhas aleatórias exibidas pelo MySQL. O script usa contas locais de demonstração e não gera uma nova senha se elas já existirem. Em uma instância que já contenha essas contas, confira seus privilégios com `SHOW GRANTS` antes de reutilizá-las.

## Company

| View | Resultado |
| --- | --- |
| `vw_empregados_por_localidade` | Conta as pessoas por departamento e cidade de trabalho. Cada pessoa pertence a uma única localidade do seu departamento. Localidades sem empregados aparecem com zero. |
| `vw_departamentos_gerentes` | Lista os departamentos e seus gerentes. Uma gerência ainda não definida aparece como `NULL`. |
| `vw_projetos_por_empregados` | Conta os empregados alocados em cada projeto, inclusive projetos vazios. As alocações são únicas por projeto e pessoa. |
| `vw_projetos_departamentos_gerentes` | Mostra cada projeto, o departamento responsável e seu gerente. |
| `vw_empregados_com_dependentes` | Lista somente empregados com dependentes, com a quantidade de dependentes e a indicação de gerência. |

O arquivo [04_consultas_company.sql](04_consultas_company.sql) consulta as cinco views. A classificação dos projetos é feita no `SELECT` final com `ORDER BY total_empregados DESC, projeto_id`. Na amostra, **Portal** tem 3 pessoas, **Logística** tem 2 e **Laboratório** tem 0.

### Permissões

| Conta | Permissões |
| --- | --- |
| `company_gerente@localhost` | Leitura das cinco views gerenciais e de `vw_cadastro_empregados`, que reúne os empregados com o respectivo departamento e cidade. |
| `company_empregado@localhost` | Leitura de `vw_meu_perfil`, que exibe apenas o ID e o nome do empregado associado ao login atual. |

O [script de permissões](02_permissoes.sql) concede `SELECT` view por view. As duas contas ficam sem permissões de escrita e sem acesso direto às tabelas. As views usam `SQL SECURITY DEFINER` para consultar as tabelas com os privilégios de quem criou a view. O filtro de `vw_meu_perfil` usa `USER()` para identificar o login da sessão. [Controle de acesso a objetos armazenados no MySQL](https://dev.mysql.com/doc/refman/8.4/en/stored-objects-security.html)

Entre como `company_empregado` para verificar o isolamento:

```sql
SELECT * FROM company_views.vw_meu_perfil;
-- Retorna 102, Rafael Alves.
SELECT * FROM company_views.vw_departamentos_gerentes;
-- Retorna erro de acesso.
```

## E-commerce

- **`trg_conta_usuario_before_delete`** copia ID, nome, e-mail e data de criação para `conta_usuario_excluida` antes de cada `DELETE`. O arquivo registra a data e a conta MySQL responsável pela ação e permanece disponível após a exclusão da conta original.
- **`trg_colaborador_before_update`** registra salário anterior, salário novo e autor da alteração em `historico_salario` quando o campo `salario_base` muda. A contratação insere o salário inicial em `colaborador`. Alterações em outros campos deixam o histórico salarial intacto.

O [script de gatilhos](03_ecommerce_triggers.sql) inclui uma demonstração com exclusão de conta, contratação e reajuste de **3.500,00** para **3.850,00**. Os exemplos reservam o ID `9001` e fazem `ROLLBACK` ao final. O InnoDB reverte tanto os dados de origem quanto os registros de auditoria se a transação for desfeita. Para arquivar uma conta, use `DELETE`, pois `TRUNCATE TABLE` não dispara esse gatilho. [Sintaxe e exemplos de gatilhos no MySQL](https://dev.mysql.com/doc/refman/8.4/en/trigger-syntax.html)
