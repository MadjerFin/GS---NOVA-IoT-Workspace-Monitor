-- ============================================
-- LIMPAR E ATUALIZAR BANCO DE DADOS
-- Execute este script para remover dados antigos
-- e preparar o banco para o novo formato
-- ============================================

-- PASSO 1: Limpar TODOS os dados antigos
DELETE FROM iot_workspace_dados;
COMMIT;

-- PASSO 2: Remover colunas desnecessárias
-- (Ignora erro se coluna não existir)
BEGIN
    EXECUTE IMMEDIATE 'ALTER TABLE iot_workspace_dados DROP COLUMN sessoes_foco';
EXCEPTION
    WHEN OTHERS THEN NULL;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'ALTER TABLE iot_workspace_dados DROP COLUMN em_sessao';
EXCEPTION
    WHEN OTHERS THEN NULL;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'ALTER TABLE iot_workspace_dados DROP COLUMN produtividade_estimada';
EXCEPTION
    WHEN OTHERS THEN NULL;
END;
/

-- PASSO 3: Atualizar constraint de qualidade_ambiente
-- (Remove constraint antiga se existir)
BEGIN
    EXECUTE IMMEDIATE 'ALTER TABLE iot_workspace_dados DROP CONSTRAINT chk_qualidade';
EXCEPTION
    WHEN OTHERS THEN NULL;
END;
/

-- Adicionar nova constraint
ALTER TABLE iot_workspace_dados ADD CONSTRAINT chk_qualidade
    CHECK (qualidade_ambiente IN ('adequado', 'inadequado'));

-- PASSO 4: Verificar estrutura final
SELECT column_name, data_type, data_length, nullable
FROM user_tab_columns
WHERE table_name = 'IOT_WORKSPACE_DADOS'
ORDER BY column_id;

-- PASSO 5: Confirmar que não há dados
SELECT COUNT(*) as total_registros FROM iot_workspace_dados;

COMMIT;

-- ============================================
-- ESTRUTURA FINAL ESPERADA:
-- ============================================
-- ID                    NUMBER (auto-increment)
-- USUARIO_ID            VARCHAR2(100)
-- TIMESTAMP             NUMBER
-- PRESENCA              NUMBER(1)
-- TEMPERATURA           NUMBER(5,2)
-- UMIDADE               NUMBER(5,2)
-- LUMINOSIDADE          NUMBER(3)
-- QUALIDADE_AMBIENTE    VARCHAR2(50) - 'adequado' ou 'inadequado'
-- TIMESTAMP_SERVIDOR    TIMESTAMP
-- ============================================

SELECT 'Banco atualizado e limpo com sucesso!' as status FROM dual;
