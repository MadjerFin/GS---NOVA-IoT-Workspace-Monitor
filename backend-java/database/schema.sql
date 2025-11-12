-- ============================================
-- NOVA IoT Workspace Monitor
-- Script de criação do banco de dados Oracle
-- ============================================

-- Deletar tabela se existir (cuidado em produção!)
DROP TABLE iot_workspace_dados CASCADE CONSTRAINTS;

-- Criar tabela principal
CREATE TABLE iot_workspace_dados (
    id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    usuario_id VARCHAR2(100) NOT NULL,
    timestamp NUMBER,
    presenca NUMBER(1) DEFAULT 0, -- 0 = false, 1 = true
    temperatura NUMBER(5,2),
    umidade NUMBER(5,2),
    luminosidade NUMBER(3),
    sessoes_foco NUMBER(5) DEFAULT 0,
    em_sessao NUMBER(1) DEFAULT 0, -- 0 = false, 1 = true
    timestamp_servidor TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    qualidade_ambiente VARCHAR2(50),
    produtividade_estimada NUMBER(10) DEFAULT 0,
    CONSTRAINT chk_presenca CHECK (presenca IN (0, 1)),
    CONSTRAINT chk_em_sessao CHECK (em_sessao IN (0, 1))
);

-- Comentários nas colunas
COMMENT ON TABLE iot_workspace_dados IS 'Dados coletados pelo ESP32 do workspace';
COMMENT ON COLUMN iot_workspace_dados.id IS 'ID único do registro';
COMMENT ON COLUMN iot_workspace_dados.usuario_id IS 'Identificador do usuário';
COMMENT ON COLUMN iot_workspace_dados.timestamp IS 'Timestamp do ESP32 (segundos desde boot)';
COMMENT ON COLUMN iot_workspace_dados.presenca IS 'Presença detectada (0=não, 1=sim)';
COMMENT ON COLUMN iot_workspace_dados.temperatura IS 'Temperatura em Celsius';
COMMENT ON COLUMN iot_workspace_dados.umidade IS 'Umidade relativa em %';
COMMENT ON COLUMN iot_workspace_dados.luminosidade IS 'Luminosidade em %';
COMMENT ON COLUMN iot_workspace_dados.sessoes_foco IS 'Número de sessões Pomodoro completadas';
COMMENT ON COLUMN iot_workspace_dados.em_sessao IS 'Em sessão de foco atualmente (0=não, 1=sim)';
COMMENT ON COLUMN iot_workspace_dados.timestamp_servidor IS 'Timestamp do servidor ao salvar';
COMMENT ON COLUMN iot_workspace_dados.qualidade_ambiente IS 'Classificação do ambiente (ideal, atencao, inadequado, critico)';
COMMENT ON COLUMN iot_workspace_dados.produtividade_estimada IS 'Produtividade em pontos (sessoes * 100)';

-- Criar índices para otimizar consultas
CREATE INDEX idx_usuario_timestamp ON iot_workspace_dados(usuario_id, timestamp_servidor DESC);
CREATE INDEX idx_usuario_presenca ON iot_workspace_dados(usuario_id, presenca);
CREATE INDEX idx_qualidade ON iot_workspace_dados(qualidade_ambiente);
CREATE INDEX idx_timestamp_servidor ON iot_workspace_dados(timestamp_servidor DESC);

-- Inserir dados de teste (opcional)
INSERT INTO iot_workspace_dados (
    usuario_id, timestamp, presenca, temperatura, umidade,
    luminosidade, sessoes_foco, em_sessao, qualidade_ambiente, produtividade_estimada
) VALUES (
    'user_demo_001', 12345, 1, 24.5, 60.0,
    75, 3, 1, 'ideal', 300
);

INSERT INTO iot_workspace_dados (
    usuario_id, timestamp, presenca, temperatura, umidade,
    luminosidade, sessoes_foco, em_sessao, qualidade_ambiente, produtividade_estimada
) VALUES (
    'user_demo_001', 12350, 1, 26.8, 72.0,
    45, 3, 1, 'atencao', 300
);

INSERT INTO iot_workspace_dados (
    usuario_id, timestamp, presenca, temperatura, umidade,
    luminosidade, sessoes_foco, em_sessao, qualidade_ambiente, produtividade_estimada
) VALUES (
    'user_demo_001', 12355, 0, 25.0, 65.0,
    50, 3, 0, 'ideal', 300
);

COMMIT;

-- Verificar dados inseridos
SELECT * FROM iot_workspace_dados ORDER BY timestamp_servidor DESC;

-- Estatísticas básicas
SELECT
    usuario_id,
    COUNT(*) as total_registros,
    MAX(sessoes_foco) as total_sessoes,
    ROUND(AVG(temperatura), 2) as temp_media,
    ROUND(AVG(umidade), 2) as umidade_media,
    ROUND(AVG(luminosidade), 2) as luz_media
FROM iot_workspace_dados
GROUP BY usuario_id;
