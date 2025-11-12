package com.nova.iot.repository;

import com.nova.iot.model.IoTData;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

/**
 * Repositório para acesso aos dados IoT no banco Oracle
 */
@Repository
public interface IoTDataRepository extends JpaRepository<IoTData, Long> {

    /**
     * Buscar todos os dados de um usuário
     */
    List<IoTData> findByUsuarioId(String usuarioId);

    /**
     * Buscar dados de um usuário ordenados por data (mais recentes primeiro)
     */
    List<IoTData> findByUsuarioIdOrderByTimestampServidorDesc(String usuarioId);

    /**
     * Buscar últimos N registros de um usuário
     */
    @Query(value = "SELECT * FROM iot_workspace_dados WHERE usuario_id = :usuarioId ORDER BY timestamp_servidor DESC FETCH FIRST :limit ROWS ONLY", nativeQuery = true)
    List<IoTData> findTopNByUsuarioId(@Param("usuarioId") String usuarioId, @Param("limit") int limit);

    /**
     * Buscar registros onde usuário estava presente
     */
    List<IoTData> findByUsuarioIdAndPresencaTrue(String usuarioId);

    /**
     * Buscar registros por período
     */
    @Query("SELECT i FROM IoTData i WHERE i.usuarioId = :usuarioId AND i.timestampServidor BETWEEN :inicio AND :fim ORDER BY i.timestampServidor DESC")
    List<IoTData> findByUsuarioIdAndPeriodo(
            @Param("usuarioId") String usuarioId,
            @Param("inicio") LocalDateTime inicio,
            @Param("fim") LocalDateTime fim
    );

    /**
     * Calcular média de temperatura de um usuário
     */
    @Query("SELECT AVG(i.temperatura) FROM IoTData i WHERE i.usuarioId = :usuarioId AND i.temperatura IS NOT NULL")
    Double avgTemperaturaByUsuarioId(@Param("usuarioId") String usuarioId);

    /**
     * Calcular média de luminosidade de um usuário
     */
    @Query("SELECT AVG(i.luminosidade) FROM IoTData i WHERE i.usuarioId = :usuarioId AND i.luminosidade IS NOT NULL")
    Double avgLuminosidadeByUsuarioId(@Param("usuarioId") String usuarioId);

    /**
     * Buscar registros com qualidade ambiente inadequada
     */
    List<IoTData> findByUsuarioIdAndQualidadeAmbienteIn(String usuarioId, List<String> qualidades);

    /**
     * Contar total de registros por usuário
     */
    long countByUsuarioId(String usuarioId);
}
