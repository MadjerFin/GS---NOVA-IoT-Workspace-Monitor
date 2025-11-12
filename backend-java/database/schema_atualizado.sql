-- ============================================
-- NOVA IoT Workspace Monitor - SCHEMA ATUALIZADO
-- Script de criação do banco de dados Oracle
-- ============================================

-- Deletar tabela se existir (cuidado em produção!)
DROP TABLE iot_workspace_dados CASCADE CONSTRAINTS;

-- Criar tabela principal (simplificada)
CREATE TABLE iot_workspace_dados (
    id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    usuario_id VARCHAR2(100) NOT NULL,
    timestamp NUMBER,
    presenca NUMBER(1) DEFAULT 0, -- 0 = false, 1 = true
    temperatura NUMBER(5,2),
    umidade NUMBER(5,2),
    luminosidade NUMBER(3),
    qualidade_ambiente VARCHAR2(50),
    timestamp_servidor TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_presenca CHECK (presenca IN (0, 1)),
    CONSTRAINT chk_qualidade CHECK (qualidade_ambiente IN ('adequado', 'inadequado'))
);

-- Comentários nas colunas
COMMENT ON TABLE iot_workspace_dados IS 'Dados coletados pelo ESP32 do workspace';
COMMENT ON COLUMN iot_workspace_dados.id IS 'ID único do registro';
COMMENT ON COLUMN iot_workspace_dados.usuario_id IS 'Identificador do usuário (user_fiap_001)';
COMMENT ON COLUMN iot_workspace_dados.timestamp IS 'Timestamp do ESP32 (segundos desde boot)';
COMMENT ON COLUMN iot_workspace_dados.presenca IS 'Presença detectada (0=não, 1=sim)';
COMMENT ON COLUMN iot_workspace_dados.temperatura IS 'Temperatura em Celsius (ideal: 18-26)';
COMMENT ON COLUMN iot_workspace_dados.umidade IS 'Umidade relativa em % (ideal: 30-70)';
COMMENT ON COLUMN iot_workspace_dados.luminosidade IS 'Luminosidade em % (ideal: 30-100)';
COMMENT ON COLUMN iot_workspace_dados.qualidade_ambiente IS 'Qualidade do ambiente: adequado ou inadequado';
COMMENT ON COLUMN iot_workspace_dados.timestamp_servidor IS 'Timestamp do servidor ao salvar';

-- Criar índices para otimizar consultas
CREATE INDEX idx_usuario_timestamp ON iot_workspace_dados(usuario_id, timestamp_servidor DESC);
CREATE INDEX idx_usuario_presenca ON iot_workspace_dados(usuario_id, presenca);
CREATE INDEX idx_qualidade ON iot_workspace_dados(qualidade_ambiente);
CREATE INDEX idx_timestamp_servidor ON iot_workspace_dados(timestamp_servidor DESC);

-- Inserir dados de teste
INSERT INTO iot_workspace_dados (
    usuario_id, timestamp, presenca, temperatura, umidade,
    luminosidade, qualidade_ambiente
) VALUES (
    'user_fiap_001', 12345, 1, 24.5, 60.0, 75, 'adequado'
);

INSERT INTO iot_workspace_dados (
    usuario_id, timestamp, presenca, temperatura, umidade,
    luminosidade, qualidade_ambiente
) VALUES (
    'user_fiap_001', 12350, 1, 28.0, 75.0, 20, 'inadequado'
);

INSERT INTO iot_workspace_dados (
    usuario_id, timestamp, presenca, temperatura, umidade,
    luminosidade, qualidade_ambiente
) VALUES (
    'user_fiap_001', 12355, 0, 22.0, 55.0, 65, 'adequado'
);

COMMIT;

-- Verificar dados inseridos
SELECT * FROM iot_workspace_dados ORDER BY timestamp_servidor DESC;

-- Estatísticas básicas
SELECT
    usuario_id,
    COUNT(*) as total_registros,
    COUNT(CASE WHEN presenca = 1 THEN 1 END) as vezes_presente,
    COUNT(CASE WHEN qualidade_ambiente = 'adequado' THEN 1 END) as ambiente_adequado,
    COUNT(CASE WHEN qualidade_ambiente = 'inadequado' THEN 1 END) as ambiente_inadequado,
    ROUND(AVG(temperatura), 2) as temp_media,
    ROUND(AVG(umidade), 2) as umidade_media,
    ROUND(AVG(luminosidade), 2) as luz_media
FROM iot_workspace_dados
GROUP BY usuario_id;

-- Query útil: últimos 10 registros
SELECT
    TO_CHAR(timestamp_servidor, 'DD/MM/YYYY HH24:MI:SS') as data_hora,
    CASE WHEN presenca = 1 THEN 'Sim' ELSE 'Não' END as presente,
    temperatura || '°C' as temp,
    umidade || '%' as umid,
    luminosidade as luz,
    qualidade_ambiente
FROM iot_workspace_dados
WHERE usuario_id = 'user_fiap_001'
ORDER BY timestamp_servidor DESC
FETCH FIRST 10 ROWS ONLY;
