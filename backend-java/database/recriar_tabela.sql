-- ============================================
-- RECRIAR TABELA DO ZERO (APAGA TUDO)
-- Use este script se preferir recriar completamente
-- ============================================

-- Deletar tabela existente
DROP TABLE iot_workspace_dados CASCADE CONSTRAINTS;

-- Criar tabela do zero com estrutura nova
CREATE TABLE iot_workspace_dados (
    id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    usuario_id VARCHAR2(100) NOT NULL,
    timestamp NUMBER,
    presenca NUMBER(1) DEFAULT 0,
    temperatura NUMBER(5,2),
    umidade NUMBER(5,2),
    luminosidade NUMBER(3),
    qualidade_ambiente VARCHAR2(50),
    timestamp_servidor TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_presenca CHECK (presenca IN (0, 1)),
    CONSTRAINT chk_qualidade CHECK (qualidade_ambiente IN ('adequado', 'inadequado'))
);

-- Comentários
COMMENT ON TABLE iot_workspace_dados IS 'Dados IoT do workspace - FIAP 2025';
COMMENT ON COLUMN iot_workspace_dados.id IS 'ID único auto-incremento';
COMMENT ON COLUMN iot_workspace_dados.usuario_id IS 'ID do usuário (user_fiap_001)';
COMMENT ON COLUMN iot_workspace_dados.timestamp IS 'Timestamp ESP32 (millis/1000)';
COMMENT ON COLUMN iot_workspace_dados.presenca IS 'Presença detectada (0=não, 1=sim)';
COMMENT ON COLUMN iot_workspace_dados.temperatura IS 'Temperatura Celsius (ideal: 18-26)';
COMMENT ON COLUMN iot_workspace_dados.umidade IS 'Umidade % (ideal: 30-70)';
COMMENT ON COLUMN iot_workspace_dados.luminosidade IS 'Luminosidade % (ideal: 30-100)';
COMMENT ON COLUMN iot_workspace_dados.qualidade_ambiente IS 'adequado ou inadequado';
COMMENT ON COLUMN iot_workspace_dados.timestamp_servidor IS 'Timestamp do servidor';

-- Índices
CREATE INDEX idx_usuario_timestamp ON iot_workspace_dados(usuario_id, timestamp_servidor DESC);
CREATE INDEX idx_qualidade ON iot_workspace_dados(qualidade_ambiente);
CREATE INDEX idx_timestamp_servidor ON iot_workspace_dados(timestamp_servidor DESC);

COMMIT;

SELECT 'Tabela recriada com sucesso!' as status FROM dual;

-- Verificar estrutura
SELECT column_name, data_type, data_length, nullable
FROM user_tab_columns
WHERE table_name = 'IOT_WORKSPACE_DADOS'
ORDER BY column_id;
