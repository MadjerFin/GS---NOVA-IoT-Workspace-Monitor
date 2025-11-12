package com.nova.iot.model;

import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * Entidade que representa os dados coletados pelo ESP32
 * Mapeada para a tabela iot_workspace_dados no Oracle
 */
@Entity
@Table(name = "iot_workspace_dados")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class IoTData {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @JsonProperty("usuario_id")
    @Column(name = "usuario_id", nullable = false, length = 100)
    private String usuarioId;

    @JsonProperty("timestamp")
    @Column(name = "timestamp")
    private Long timestamp;

    @JsonProperty("presenca")
    @Column(name = "presenca")
    private Boolean presenca;

    @JsonProperty("temperatura")
    @Column(name = "temperatura")
    private Double temperatura;

    @JsonProperty("umidade")
    @Column(name = "umidade")
    private Double umidade;

    @JsonProperty("luminosidade")
    @Column(name = "luminosidade")
    private Integer luminosidade;

    @JsonProperty("qualidade_ambiente")
    @Column(name = "qualidade_ambiente", length = 50)
    private String qualidadeAmbiente;

    @Column(name = "timestamp_servidor")
    private LocalDateTime timestampServidor;

    /**
     * Método executado antes de persistir a entidade
     * Define timestamp do servidor automaticamente
     */
    @PrePersist
    protected void onCreate() {
        if (timestampServidor == null) {
            timestampServidor = LocalDateTime.now();
        }
    }
}
