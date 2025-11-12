-- ============================================
-- QUERIES ÚTEIS - NOVA IoT Workspace Monitor
-- ============================================

-- 1. Ver todos os dados de um usuário
SELECT * FROM iot_workspace_dados
WHERE usuario_id = 'user_demo_001'
ORDER BY timestamp_servidor DESC;

-- 2. Últimos 20 registros
SELECT * FROM iot_workspace_dados
WHERE usuario_id = 'user_demo_001'
ORDER BY timestamp_servidor DESC
FETCH FIRST 20 ROWS ONLY;

-- 3. Estatísticas gerais de um usuário
SELECT
    usuario_id,
    COUNT(*) as total_registros,
    MAX(sessoes_foco) as total_sessoes,
    ROUND(AVG(temperatura), 2) as temp_media,
    ROUND(AVG(umidade), 2) as umidade_media,
    ROUND(AVG(luminosidade), 2) as luz_media,
    SUM(CASE WHEN presenca = 1 THEN 1 ELSE 0 END) as registros_com_presenca
FROM iot_workspace_dados
WHERE usuario_id = 'user_demo_001'
GROUP BY usuario_id;

-- 4. Registros com alertas (ambiente inadequado)
SELECT * FROM iot_workspace_dados
WHERE usuario_id = 'user_demo_001'
  AND qualidade_ambiente IN ('atencao', 'inadequado', 'critico')
ORDER BY timestamp_servidor DESC;

-- 5. Dados por período
SELECT * FROM iot_workspace_dados
WHERE usuario_id = 'user_demo_001'
  AND timestamp_servidor BETWEEN
      TO_TIMESTAMP('2025-01-01 00:00:00', 'YYYY-MM-DD HH24:MI:SS')
      AND TO_TIMESTAMP('2025-01-31 23:59:59', 'YYYY-MM-DD HH24:MI:SS')
ORDER BY timestamp_servidor DESC;

-- 6. Média de temperatura por hora do dia
SELECT
    TO_CHAR(timestamp_servidor, 'HH24') as hora,
    ROUND(AVG(temperatura), 2) as temp_media,
    ROUND(AVG(umidade), 2) as umidade_media,
    ROUND(AVG(luminosidade), 2) as luz_media
FROM iot_workspace_dados
WHERE usuario_id = 'user_demo_001'
GROUP BY TO_CHAR(timestamp_servidor, 'HH24')
ORDER BY hora;

-- 7. Contagem por qualidade de ambiente
SELECT
    qualidade_ambiente,
    COUNT(*) as quantidade,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) as percentual
FROM iot_workspace_dados
WHERE usuario_id = 'user_demo_001'
GROUP BY qualidade_ambiente
ORDER BY quantidade DESC;

-- 8. Registros onde usuário estava trabalhando (presença + em sessão)
SELECT * FROM iot_workspace_dados
WHERE usuario_id = 'user_demo_001'
  AND presenca = 1
  AND em_sessao = 1
ORDER BY timestamp_servidor DESC;

-- 9. Evolução de sessões ao longo do tempo
SELECT
    TO_CHAR(timestamp_servidor, 'YYYY-MM-DD') as data,
    MAX(sessoes_foco) as sessoes_do_dia
FROM iot_workspace_dados
WHERE usuario_id = 'user_demo_001'
GROUP BY TO_CHAR(timestamp_servidor, 'YYYY-MM-DD')
ORDER BY data DESC;

-- 10. Temperatura máxima e mínima por dia
SELECT
    TO_CHAR(timestamp_servidor, 'YYYY-MM-DD') as data,
    ROUND(MIN(temperatura), 2) as temp_min,
    ROUND(MAX(temperatura), 2) as temp_max,
    ROUND(AVG(temperatura), 2) as temp_media
FROM iot_workspace_dados
WHERE usuario_id = 'user_demo_001'
  AND temperatura IS NOT NULL
GROUP BY TO_CHAR(timestamp_servidor, 'YYYY-MM-DD')
ORDER BY data DESC;

-- 11. Últimas 24 horas de dados
SELECT * FROM iot_workspace_dados
WHERE usuario_id = 'user_demo_001'
  AND timestamp_servidor >= SYSTIMESTAMP - INTERVAL '24' HOUR
ORDER BY timestamp_servidor DESC;

-- 12. Deletar dados antigos (mais de 30 dias)
-- CUIDADO: Execute apenas se necessário!
DELETE FROM iot_workspace_dados
WHERE timestamp_servidor < SYSTIMESTAMP - INTERVAL '30' DAY;

-- 13. Limpar todos os dados de teste (CUIDADO!)
-- DELETE FROM iot_workspace_dados WHERE usuario_id = 'user_demo_001';
-- COMMIT;

-- 14. Ver estrutura da tabela
DESC iot_workspace_dados;

-- 15. Contar total de registros
SELECT COUNT(*) as total_registros FROM iot_workspace_dados;
