package com.nova.iot.service;

import com.nova.iot.model.IoTData;
import com.nova.iot.repository.IoTDataRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Serviço de lógica de negócio para dados IoT
 */
@Service
public class IoTDataService {

    @Autowired
    private IoTDataRepository repository;

    /**
     * Salvar novos dados recebidos do ESP32
     */
    public IoTData salvarDados(IoTData data) {
        // Qualidade já vem do ESP32, não precisa recalcular

        // Salvar no banco
        IoTData saved = repository.save(data);

        System.out.println("📊 Dados salvos | Usuário: " + saved.getUsuarioId() +
                " | Temp: " + saved.getTemperatura() + "°C" +
                " | Qualidade: " + saved.getQualidadeAmbiente());

        return saved;
    }

    /**
     * Buscar todos os dados de um usuário
     */
    public List<IoTData> buscarPorUsuario(String usuarioId) {
        return repository.findByUsuarioId(usuarioId);
    }

    /**
     * Buscar últimos N registros de um usuário
     */
    public List<IoTData> buscarUltimosRegistros(String usuarioId, int limit) {
        return repository.findTopNByUsuarioId(usuarioId, limit);
    }

    /**
     * Buscar dados por período
     */
    public List<IoTData> buscarPorPeriodo(String usuarioId, LocalDateTime inicio, LocalDateTime fim) {
        return repository.findByUsuarioIdAndPeriodo(usuarioId, inicio, fim);
    }

    /**
     * Obter estatísticas do usuário
     */
    public Map<String, Object> obterEstatisticas(String usuarioId) {
        Map<String, Object> stats = new HashMap<>();

        // Total de registros
        long totalRegistros = repository.countByUsuarioId(usuarioId);
        stats.put("total_registros", totalRegistros);

        // Médias ambientais
        Double avgTemp = repository.avgTemperaturaByUsuarioId(usuarioId);
        Double avgLuz = repository.avgLuminosidadeByUsuarioId(usuarioId);

        stats.put("temperatura_media", avgTemp != null ? Math.round(avgTemp * 10.0) / 10.0 : 0);
        stats.put("luminosidade_media", avgLuz != null ? Math.round(avgLuz * 10.0) / 10.0 : 0);

        return stats;
    }

    /**
     * Buscar alertas de ambiente inadequado
     */
    public List<IoTData> buscarAlertas(String usuarioId) {
        return repository.findByUsuarioIdAndQualidadeAmbienteIn(
                usuarioId,
                Arrays.asList("atencao", "inadequado", "critico")
        );
    }

    /**
     * Classificar qualidade do ambiente baseado nos dados
     */
    private String classificarAmbiente(IoTData data) {
        if (data.getTemperatura() == null || data.getUmidade() == null || data.getLuminosidade() == null) {
            return "desconhecido";
        }

        int problemas = 0;
        int criticos = 0;

        // Verificar temperatura
        if (data.getTemperatura() < 18 || data.getTemperatura() > 26) {
            problemas++;
            if (data.getTemperatura() < 15 || data.getTemperatura() > 30) {
                criticos++;
            }
        }

        // Verificar umidade
        if (data.getUmidade() < 30 || data.getUmidade() > 70) {
            problemas++;
            if (data.getUmidade() < 20 || data.getUmidade() > 80) {
                criticos++;
            }
        }

        // Verificar luminosidade
        if (data.getLuminosidade() < 30 || data.getLuminosidade() > 80) {
            problemas++;
            if (data.getLuminosidade() < 10) {
                criticos++;
            }
        }

        // Classificar
        if (criticos > 0) {
            return "critico";
        } else if (problemas >= 2) {
            return "inadequado";
        } else if (problemas == 1) {
            return "atencao";
        } else {
            return "ideal";
        }
    }

    /**
     * Gerar recomendações baseadas nos dados
     */
    public List<String> gerarRecomendacoes(IoTData data) {
        List<String> recomendacoes = new java.util.ArrayList<>();

        if (data.getTemperatura() != null) {
            if (data.getTemperatura() > 26) {
                recomendacoes.add("🌡️ Temperatura elevada. Considere ligar o ar-condicionado ou ventilador.");
            } else if (data.getTemperatura() < 18) {
                recomendacoes.add("🌡️ Temperatura baixa. Considere usar aquecedor ou agasalho.");
            }
        }

        if (data.getUmidade() != null) {
            if (data.getUmidade() > 70) {
                recomendacoes.add("💧 Umidade alta. Ventile o ambiente.");
            } else if (data.getUmidade() < 30) {
                recomendacoes.add("💧 Umidade baixa. Use umidificador ou coloque recipiente com água.");
            }
        }

        if (data.getLuminosidade() != null && data.getLuminosidade() < 30) {
            recomendacoes.add("💡 Luminosidade baixa. Aumente a iluminação para evitar cansaço visual.");
        }

        if (recomendacoes.isEmpty()) {
            recomendacoes.add("✅ Ambiente ideal para trabalho! Continue assim.");
        }

        return recomendacoes;
    }
}
