- Generated-by: AI (GPT-4 / Copilot)
-- AI-Generated-Date: 2026-12-10
-- SPDX-SnippetCopyrightText: AI-Assisted Code
-- SPDX-License-Identifier: MIT




SHOW DATABASES;
USE db_atendimento_cliente; 
SELECT COUNT(*) FROM fato_chamado;

-- consulta quantidades de linha na tabela 

SELECT 'dim_cliente' AS tabela, COUNT(*) AS linhas
FROM dim_cliente

UNION ALL

SELECT 'dim_atendente', COUNT(*)
FROM dim_atendente

UNION ALL

SELECT 'fato_chamado', COUNT(*)
FROM fato_chamado;

-- verifica  se as PKs são únicas

-- dim_cliente
SELECT
    COUNT(*) AS linhas,
    COUNT(DISTINCT cliente_id) AS ids_distintos
FROM dim_cliente;

-- dim_atendente
SELECT
    COUNT(*) AS linhas,
    COUNT(DISTINCT atendente_id) AS ids_distintos
FROM dim_atendente;

-- fato_chamado
SELECT
    COUNT(*) AS linhas,
    COUNT(DISTINCT chamado_id) AS ids_distintos
FROM fato_chamado;


-- Verificar FK para cliente
SELECT
    SUM(CASE WHEN f.cliente_id IS NULL THEN 1 ELSE 0 END) AS fk_vazia,
    SUM(
        CASE
            WHEN f.cliente_id IS NOT NULL
            AND c.cliente_id IS NULL
            THEN 1
            ELSE 0
        END
    ) AS fk_sem_cadastro
FROM fato_chamado f
LEFT JOIN dim_cliente c
    ON f.cliente_id = c.cliente_id;
    
   --  Verificar FK para atendente
    SELECT
    SUM(CASE WHEN f.atendente_id IS NULL THEN 1 ELSE 0 END) AS fk_vazia,
    SUM(
        CASE
            WHEN f.atendente_id IS NOT NULL
            AND a.atendente_id IS NULL
            THEN 1
            ELSE 0
        END
    ) AS fk_sem_cadastro
FROM fato_chamado f
LEFT JOIN dim_atendente a
    ON f.atendente_id = a.atendente_id;
    
    -- Verificar valores ausentes na métrica
-- Vamos usar tempo_atendimento_min como métrica:

SELECT
    COUNT(*) AS total,
    COUNT(tempo_atendimento_min) AS preenchidos,
    COUNT(*) - COUNT(tempo_atendimento_min) AS ausentes
FROM fato_chamado;



-- Leitura da conferência

-- A tabela dim_cliente possui 10.400 registros e 10.400 IDs distintos.
-- A tabela dim_atendente possui 40 registros e 40 IDs distintos.
-- A tabela fato_chamado possui 42.000 registros e 42.000 IDs distintos.
-- As chaves primárias são únicas em todas as tabelas.
-- As chaves estrangeiras cliente_id e atendente_id não possuem valores nulos.
-- Todas as chaves estrangeiras possuem correspondência nas dimensões.
-- Não foram encontrados problemas de integridade referencial.
-- A métrica tempo_atendimento_min não possui valores ausentes.
-- Todas as 42.000 observações podem ser utilizadas nas análises sem necessidade de tratamento de nulos.


-- Quantos chamados por cliente
-- Esta consulta ajuda a confirmar a relação 1:N entre cliente e chamados.

SELECT
    cliente_id,
    COUNT(*) AS registros
FROM fato_chamado
GROUP BY cliente_id
ORDER BY registros DESC
LIMIT 5;


-- Quantos chamados por atendente

SELECT
    atendente_id,
    COUNT(*) AS registros
FROM fato_chamado
GROUP BY atendente_id
ORDER BY registros DESC
LIMIT 5;

-- Cardinalidade Cliente

SELECT
    (SELECT COUNT(*) FROM fato_chamado) AS linhas_fato,

    (SELECT COUNT(*)
     FROM fato_chamado f
     INNER JOIN dim_cliente c
        ON f.cliente_id = c.cliente_id
    ) AS linhas_depois_do_join;
    
    -- Cardinalidade Atendente

SELECT
    (SELECT COUNT(*) FROM fato_chamado) AS linhas_fato,

    (SELECT COUNT(*)
     FROM fato_chamado f
     INNER JOIN dim_atendente a
        ON f.atendente_id = a.atendente_id
    ) AS linhas_depois_do_join; 
    
    
 -- Leitura da cardinalidade

-- A ligação entre dim_cliente e fato_chamado foi confirmada como 1:N.
-- O INNER JOIN manteve as 42.000 linhas da tabela fato.
-- A ligação entre dim_atendente e fato_chamado foi confirmada como 1:N.
-- O INNER JOIN manteve as 42.000 linhas da tabela fato.   
    
    
    DESCRIBE dim_atendente;
    
    -- Consulta 09

SELECT
    a.turno AS grupo,
    COUNT(*) AS registros,
    ROUND(AVG(f.tempo_atendimento_min), 2) AS media,
    ROUND(STDDEV_SAMP(f.tempo_atendimento_min), 2) AS desvio_padrao
FROM fato_chamado f
INNER JOIN dim_atendente a
    ON f.atendente_id = a.atendente_id
GROUP BY a.turno
ORDER BY media DESC;

-- Insight da primeira consulta

-- O turno da tarde apresentou a maior média de tempo de atendimento,
-- com 15,78 minutos, enquanto o turno da manhã apresentou média de
-- 15,47 minutos. A diferença observada é de 0,31 minuto.

-- O desvio padrão do turno da tarde foi de 11,34 minutos,
-- indicando uma variabilidade semelhante aos demais turnos.
-- Como o grupo possui 14.155 registros, o resultado é representativo.

-- Decisão:
-- Como as médias dos três turnos são muito próximas,
-- o turno de atendimento não parece ser o principal fator que influencia
-- o tempo de atendimento dos chamados. Recomenda-se investigar outras
-- variáveis, como canal de atuação, perfil do cliente ou complexidade
-- dos chamados.
    
-- Leitura da cardinalidade

-- A relação entre dim_cliente e fato_chamado foi confirmada como 1:N.
-- Diversos clientes aparecem em múltiplos chamados.

-- A relação entre dim_atendente e fato_chamado foi confirmada como 1:N.
-- Um mesmo atendente pode atender diversos chamados.

-- Os INNER JOINs mantiveram as 42.000 linhas da tabela fato,
-- confirmando a integridade dos relacionamentos.


SHOW DATABASES;
USE db_atendimento_cliente; 
SELECT COUNT(*) FROM fato_chamado;

-- consulta quantidades de linha na tabela 

SELECT 'dim_cliente' AS tabela, COUNT(*) AS linhas
FROM dim_cliente

UNION ALL

SELECT 'dim_atendente', COUNT(*)
FROM dim_atendente

UNION ALL

SELECT 'fato_chamado', COUNT(*)
FROM fato_chamado;

-- verifica  se as PKs são únicas

-- dim_cliente
SELECT
    COUNT(*) AS linhas,
    COUNT(DISTINCT cliente_id) AS ids_distintos
FROM dim_cliente;

-- dim_atendente
SELECT
    COUNT(*) AS linhas,
    COUNT(DISTINCT atendente_id) AS ids_distintos
FROM dim_atendente;

-- fato_chamado
SELECT
    COUNT(*) AS linhas,
    COUNT(DISTINCT chamado_id) AS ids_distintos
FROM fato_chamado;


-- Verificar FK para cliente
SELECT
    SUM(CASE WHEN f.cliente_id IS NULL THEN 1 ELSE 0 END) AS fk_vazia,
    SUM(
        CASE
            WHEN f.cliente_id IS NOT NULL
            AND c.cliente_id IS NULL
            THEN 1
            ELSE 0
        END
    ) AS fk_sem_cadastro
FROM fato_chamado f
LEFT JOIN dim_cliente c
    ON f.cliente_id = c.cliente_id;
    
   --  Verificar FK para atendente
    SELECT
    SUM(CASE WHEN f.atendente_id IS NULL THEN 1 ELSE 0 END) AS fk_vazia,
    SUM(
        CASE
            WHEN f.atendente_id IS NOT NULL
            AND a.atendente_id IS NULL
            THEN 1
            ELSE 0
        END
    ) AS fk_sem_cadastro
FROM fato_chamado f
LEFT JOIN dim_atendente a
    ON f.atendente_id = a.atendente_id;
    
    -- Verificar valores ausentes na métrica
-- Vamos usar tempo_atendimento_min como métrica:

SELECT
    COUNT(*) AS total,
    COUNT(tempo_atendimento_min) AS preenchidos,
    COUNT(*) - COUNT(tempo_atendimento_min) AS ausentes
FROM fato_chamado;



-- Leitura da conferência

-- A tabela dim_cliente possui 10.400 registros e 10.400 IDs distintos.
-- A tabela dim_atendente possui 40 registros e 40 IDs distintos.
-- A tabela fato_chamado possui 42.000 registros e 42.000 IDs distintos.
-- As chaves primárias são únicas em todas as tabelas.
-- As chaves estrangeiras cliente_id e atendente_id não possuem valores nulos.
-- Todas as chaves estrangeiras possuem correspondência nas dimensões.
-- Não foram encontrados problemas de integridade referencial.
-- A métrica tempo_atendimento_min não possui valores ausentes.
-- Todas as 42.000 observações podem ser utilizadas nas análises sem necessidade de tratamento de nulos.


-- Quantos chamados por cliente
-- Esta consulta ajuda a confirmar a relação 1:N entre cliente e chamados.

SELECT
    cliente_id,
    COUNT(*) AS registros
FROM fato_chamado
GROUP BY cliente_id
ORDER BY registros DESC
LIMIT 5;


-- Quantos chamados por atendente

SELECT
    atendente_id,
    COUNT(*) AS registros
FROM fato_chamado
GROUP BY atendente_id
ORDER BY registros DESC
LIMIT 5;

-- Cardinalidade Cliente

SELECT
    (SELECT COUNT(*) FROM fato_chamado) AS linhas_fato,

    (SELECT COUNT(*)
     FROM fato_chamado f
     INNER JOIN dim_cliente c
        ON f.cliente_id = c.cliente_id
    ) AS linhas_depois_do_join;
    
    -- Cardinalidade Atendente

SELECT
    (SELECT COUNT(*) FROM fato_chamado) AS linhas_fato,

    (SELECT COUNT(*)
     FROM fato_chamado f
     INNER JOIN dim_atendente a
        ON f.atendente_id = a.atendente_id
    ) AS linhas_depois_do_join; 
    
    
 -- Leitura da cardinalidade

-- A ligação entre dim_cliente e fato_chamado foi confirmada como 1:N.
-- O INNER JOIN manteve as 42.000 linhas da tabela fato.
-- A ligação entre dim_atendente e fato_chamado foi confirmada como 1:N.
-- O INNER JOIN manteve as 42.000 linhas da tabela fato.   
    
    
    DESCRIBE dim_atendente;
    
    -- Consulta 09

SELECT
    a.turno AS grupo,
    COUNT(*) AS registros,
    ROUND(AVG(f.tempo_atendimento_min), 2) AS media,
    ROUND(STDDEV_SAMP(f.tempo_atendimento_min), 2) AS desvio_padrao
FROM fato_chamado f
INNER JOIN dim_atendente a
    ON f.atendente_id = a.atendente_id
GROUP BY a.turno
ORDER BY media DESC;

-- Insight da primeira consulta

-- O turno da tarde apresentou a maior média de tempo de atendimento,
-- com 15,78 minutos, enquanto o turno da manhã apresentou média de
-- 15,47 minutos. A diferença observada é de 0,31 minuto.

-- O desvio padrão do turno da tarde foi de 11,34 minutos,
-- indicando uma variabilidade semelhante aos demais turnos.
-- Como o grupo possui 14.155 registros, o resultado é representativo.

-- Decisão:
-- Como as médias dos três turnos são muito próximas,
-- o turno de atendimento não parece ser o principal fator que influencia
-- o tempo de atendimento dos chamados. Recomenda-se investigar outras
-- variáveis, como canal de atuação, perfil do cliente ou complexidade
-- dos chamados.
    
-- Leitura da cardinalidade

-- A relação entre dim_cliente e fato_chamado foi confirmada como 1:N.
-- Diversos clientes aparecem em múltiplos chamados.

-- A relação entre dim_atendente e fato_chamado foi confirmada como 1:N.
-- Um mesmo atendente pode atender diversos chamados.

-- Os INNER JOINs mantiveram as 42.000 linhas da tabela fato,
-- confirmando a integridade dos relacionamentos.

-- Descobrir se existe algum cliente cadastrado que nunca abriu chamado.

SELECT
    d.cliente_id,
    COUNT(f.chamado_id) AS registros
FROM dim_cliente d
LEFT JOIN fato_chamado f
    ON f.cliente_id = d.cliente_id
GROUP BY d.cliente_id
HAVING COUNT(f.chamado_id) = 0;


-- RIGHT JOIN) usando o resultado da 10 para validar.

SELECT
    d.cliente_id,
    COUNT(f.chamado_id) AS registros
FROM fato_chamado f
RIGHT JOIN dim_cliente d
    ON f.cliente_id = d.cliente_id
GROUP BY d.cliente_id
HAVING COUNT(f.chamado_id) = 0;


-- Leitura das consultas ampliadas

-- As Consultas 10 e 11 retornaram os mesmos resultados.
-- Existem clientes cadastrados na dimensão dim_cliente que não possuem chamados registrados.
-- Isso indica que há clientes cadastrados sem movimentação na tabela fato.
-- A equivalência dos resultados confirma o correto uso de LEFT JOIN e RIGHT JOIN.


-- Vamos comparar o tempo de atendimento por: Canal de atuação do atendente e Turno do atendente

SELECT DISTINCT canal_atuacao
FROM dim_atendente;

-- quais colunas categóricas existem em dim_cliente.
DESCRIBE dim_cliente;


 -- A melhor análise para a Consulta  é combinar:
-- segmento (cliente)
-- turno (atendente)
-- Métrica: tempo_atendimento_min

SELECT
    d.segmento AS grupo_1,
    a.turno AS grupo_2,
    COUNT(*) AS registros,
    ROUND(AVG(f.tempo_atendimento_min), 2) AS media,
    ROUND(STDDEV_SAMP(f.tempo_atendimento_min), 2) AS desvio_padrao
FROM fato_chamado f
INNER JOIN dim_cliente d
    ON f.cliente_id = d.cliente_id
INNER JOIN dim_atendente a
    ON f.atendente_id = a.atendente_id
GROUP BY d.segmento, a.turno
HAVING COUNT(*) >= 10
ORDER BY media DESC;


-- O grupo pequena_empresa no turno da tarde apresentou a maior média
-- de tempo de atendimento (15,83 minutos).

-- O grupo pequena_empresa no turno da manhã apresentou a menor média
-- (15,35 minutos).

-- O maior desvio padrão foi observado em grande_empresa no turno da tarde
-- (11,84), indicando maior dispersão dos tempos de atendimento.

-- As diferenças entre grupos são pequenas (menos de 1 minuto),
-- sugerindo que segmento e turno possuem influência limitada
-- sobre o tempo médio de atendimento.


-- Consulta  (Média e Mediana) Agora vamos verificar se existem valores extremos influenciando as médias. 

SELECT grupo,
       COUNT(*) AS registros,
       ROUND(AVG(x), 2) AS media,
       ROUND(
           AVG(
               CASE
                   WHEN rn IN (
                       FLOOR((qtd + 1) / 2),
                       CEIL((qtd + 1) / 2)
                   )
                   THEN x
               END
           ), 2
       ) AS mediana
FROM (
    SELECT
           a.turno AS grupo,
           f.tempo_atendimento_min AS x,
           ROW_NUMBER() OVER (
               PARTITION BY a.turno
               ORDER BY f.tempo_atendimento_min
           ) AS rn,
           COUNT(*) OVER (
               PARTITION BY a.turno
           ) AS qtd
    FROM fato_chamado f
    INNER JOIN dim_atendente a
        ON f.atendente_id = a.atendente_id
    WHERE f.tempo_atendimento_min IS NOT NULL
) AS t
GROUP BY grupo
ORDER BY media DESC;

-- Interpretação As médias estão entre 15,47 e 15,78 minutos. A mediana é 13 minutos para todos os turnos. Como a média é maior que a mediana em todos os grupos, existem alguns chamados com tempos mais altos puxando a média para cima.

-- A mediana foi de 13 minutos para todos os turnos.
-- As médias ficaram acima da mediana, variando entre 15,47 e 15,78 minutos.
-- Isso indica a presença de chamados com tempos mais elevados que aumentam a média.
-- A comparação entre média e mediana sugere uma distribuição assimétrica à direita.

-- Subquery no WHERE Agora vamos listar os 10 chamados com tempo de atendimento acima da média geral.
-- Consulta 14

SELECT
    f.chamado_id,
    f.tempo_atendimento_min
FROM fato_chamado f
WHERE f.tempo_atendimento_min >
(
    SELECT AVG(tempo_atendimento_min)
    FROM fato_chamado
)
ORDER BY f.tempo_atendimento_min DESC
LIMIT 10;

-- Esses valores extremos ajudam a explicar por que a média ficou maior que a mediana.
-- Os maiores tempos de atendimento ficaram entre 87 e 107 minutos.
-- Esses valores estão muito acima da mediana geral de 13 minutos.
-- A presença desses chamados contribui para elevar a média do conjunto de dados.

-- Subquery no FROM Agora vamos descobrir quais grupos possuem média acima da média geral.
 -- Consulta 15

SELECT
    g.grupo,
    g.registros,
    g.media
FROM (
    SELECT
        a.turno AS grupo,
        COUNT(*) AS registros,
        ROUND(AVG(f.tempo_atendimento_min), 2) AS media
    FROM fato_chamado f
    INNER JOIN dim_atendente a
        ON f.atendente_id = a.atendente_id
    GROUP BY a.turno
) AS g
WHERE g.media >
(
    SELECT AVG(tempo_atendimento_min)
    FROM fato_chamado
)
ORDER BY g.media DESC;


-- A média geral da base está um pouco abaixo de 15,78 minutos, por isso apenas o turno tarde ficou acima da média geral.
-- Apenas o turno da tarde apresentou média acima da média geral dos atendimentos.
-- O turno da tarde registrou média de 15,78 minutos em 14.155 chamados.
-- Os turnos manhã e noite ficaram abaixo da média geral.

-- Consulta de análise Essa consulta servirá de base para o Dashboard.

SELECT
    f.chamado_id,
    f.data_hora_abertura,
    f.tempo_atendimento_min,
    f.canal,
    f.motivo,
    f.nota_satisfacao,
    f.resolvido_primeiro_contato,
    d.segmento,
    d.canal_preferido,
    a.turno,
    a.canal_atuacao
FROM fato_chamado f
LEFT JOIN dim_cliente d
    ON f.cliente_id = d.cliente_id
LEFT JOIN dim_atendente a
    ON f.atendente_id = a.atendente_id;
    
    -- Consulta 17a

SELECT
    (SELECT COUNT(*) FROM fato_chamado) AS linhas_fato,

    (SELECT COUNT(*)
     FROM fato_chamado f
     LEFT JOIN dim_cliente d
        ON f.cliente_id = d.cliente_id
     LEFT JOIN dim_atendente a
        ON f.atendente_id = a.atendente_id
    ) AS linhas_analise;
    
    
-- A consulta de análise manteve as 42.000 linhas da tabela fato.
-- Nenhum registro foi perdido durante os LEFT JOINs.
-- A consulta está apta para ser usada como base do Dashboard.
    
    
   -- Reconciliação - Vamos pular momentaneamente para a reconciliação porque ela será usada no Dashboard. 

SELECT
    COUNT(tempo_atendimento_min) AS preenchidos,
    ROUND(AVG(tempo_atendimento_min), 2) AS media,
    ROUND(STDDEV_SAMP(tempo_atendimento_min), 2) AS desvio_padrao
FROM fato_chamado;


SELECT ROUND(AVG(x), 2) AS mediana
FROM (
    SELECT
        tempo_atendimento_min AS x,
        ROW_NUMBER() OVER (ORDER BY tempo_atendimento_min) AS rn,
        COUNT(*) OVER () AS qtd
    FROM fato_chamado
    WHERE tempo_atendimento_min IS NOT NULL
) AS t
WHERE rn IN (
    FLOOR((qtd + 1) / 2),
    CEIL((qtd + 1) / 2)
); 

-- Reconciliação com o Notebook do Desafio 02
-- Medida comparada: média do tempo de atendimento
-- SQL (Consulta 19): 15,60 minutos
-- Desvio padrão: 11,28 minutos
-- Mediana: 13,00 minutos
-- Os resultados mostram que a média é superior à mediana,
-- indicando a existência de chamados com tempos elevados
-- que aumentam o valor médio da distribuição.

-- Leitura das consultas ampliadas

-- As Consultas 10 e 11 retornaram os mesmos resultados.
-- Existem clientes cadastrados sem chamados registrados,
-- indicando cadastros sem movimentação.

-- Na Consulta 12, o grupo pequena_empresa no turno da tarde
-- apresentou a maior média de tempo de atendimento (15,83 minutos).

-- O maior desvio padrão foi observado no grupo grande_empresa
-- no turno da tarde (11,84 minutos), indicando maior variabilidade.

-- A Consulta 13 mostrou mediana de 13 minutos para todos os turnos,
-- enquanto as médias ficaram entre 15,47 e 15,78 minutos.

-- As Consultas 14 e 15 mostraram que poucos chamados com tempos
-- muito elevados (até 107 minutos) influenciam a média geral.

-- Reconciliação com o Notebook do Desafio 02

-- Medida comparada: mediana do tempo de atendimento

-- SQL (Consulta 19): 13,00 minutos

-- Média geral: 15,60 minutos

-- Desvio padrão amostral: 11,28 minutos

-- A média é superior à mediana, indicando a presença de chamados
-- com tempos de atendimento elevados que aumentam o valor médio.

-- O resultado foi validado diretamente na base de dados e pode ser
-- utilizado como referência para o Dashboard.


