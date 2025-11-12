package com.nova.iot.controller;

import com.nova.iot.model.IoTData;
import com.nova.iot.service.IoTDataService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Controller REST para endpoints de dados IoT
 */
@RestController
@RequestMapping("/api/iot")
@CrossOrigin(origins = "*") // Permitir requisições do Node-RED e Dashboard
public class IoTController {

    @Autowired
    private IoTDataService service;

    /**
     * Health check da API
     * GET /api/iot/status
     */
    @GetMapping("/status")
    public ResponseEntity<Map<String, Object>> status() {
        Map<String, Object> response = new HashMap<>();
        response.put("status", "online");
        response.put("servico", "NOVA IoT Workspace Monitor");
        response.put("versao", "1.0.0");
        response.put("timestamp", LocalDateTime.now().toString());
        return ResponseEntity.ok(response);
    }

    /**
     * Receber dados do ESP32 via Node-RED
     * POST /api/iot/dados
     *
     * Body exemplo:
     * {
     *   "usuarioId": "user_demo_001",
     *   "timestamp": 12345,
     *   "presenca": true,
     *   "temperatura": 24.5,
     *   "umidade": 60.0,
     *   "luminosidade": 75,
     *   "sessoesFoco": 3,
     *   "emSessao": true
     * }
     */
    @PostMapping("/dados")
    public ResponseEntity<Map<String, Object>> receberDados(@RequestBody IoTData data) {
        try {
            System.out.println("\n📥 Dados IoT recebidos:");
            System.out.println("   Usuário: " + data.getUsuarioId());
            System.out.println("   Presença: " + data.getPresenca());
            System.out.println("   Temperatura: " + data.getTemperatura() + "°C");
            System.out.println("   Umidade: " + data.getUmidade() + "%");
            System.out.println("   Luminosidade: " + data.getLuminosidade() + "%");
            System.out.println("   Qualidade: " + data.getQualidadeAmbiente());

            // Salvar no banco
            IoTData saved = service.salvarDados(data);

            // Gerar recomendações
            List<String> recomendacoes = service.gerarRecomendacoes(saved);

            // Resposta
            Map<String, Object> response = new HashMap<>();
            response.put("status", "sucesso");
            response.put("mensagem", "Dados recebidos e salvos com sucesso!");
            response.put("id", saved.getId());
            response.put("qualidade_ambiente", saved.getQualidadeAmbiente());
            response.put("recomendacoes", recomendacoes);
            response.put("timestamp_servidor", saved.getTimestampServidor());

            return ResponseEntity.status(HttpStatus.CREATED).body(response);

        } catch (Exception e) {
            System.err.println("❌ Erro ao salvar dados IoT: " + e.getMessage());
            e.printStackTrace();

            Map<String, Object> error = new HashMap<>();
            error.put("status", "erro");
            error.put("mensagem", "Erro ao processar dados: " + e.getMessage());

            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(error);
        }
    }

    /**
     * Buscar todos os dados de um usuário
     * GET /api/iot/dados/usuario/{usuarioId}
     */
    @GetMapping("/dados/usuario/{usuarioId}")
    public ResponseEntity<?> buscarDadosUsuario(@PathVariable String usuarioId) {
        try {
            List<IoTData> dados = service.buscarPorUsuario(usuarioId);

            Map<String, Object> response = new HashMap<>();
            response.put("usuario_id", usuarioId);
            response.put("total", dados.size());
            response.put("dados", dados);

            return ResponseEntity.ok(response);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("erro", e.getMessage()));
        }
    }

    /**
     * Buscar últimos N registros de um usuário
     * GET /api/iot/dados/ultimos/{usuarioId}?limit=20
     */
    @GetMapping("/dados/ultimos/{usuarioId}")
    public ResponseEntity<?> buscarUltimos(
            @PathVariable String usuarioId,
            @RequestParam(defaultValue = "20") int limit) {
        try {
            List<IoTData> dados = service.buscarUltimosRegistros(usuarioId, limit);

            Map<String, Object> response = new HashMap<>();
            response.put("usuario_id", usuarioId);
            response.put("limite", limit);
            response.put("total_retornado", dados.size());
            response.put("dados", dados);

            return ResponseEntity.ok(response);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("erro", e.getMessage()));
        }
    }

    /**
     * Buscar dados por período
     * GET /api/iot/dados/periodo/{usuarioId}?inicio=2025-01-01T00:00:00&fim=2025-01-31T23:59:59
     */
    @GetMapping("/dados/periodo/{usuarioId}")
    public ResponseEntity<?> buscarPorPeriodo(
            @PathVariable String usuarioId,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) LocalDateTime inicio,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) LocalDateTime fim) {
        try {
            List<IoTData> dados = service.buscarPorPeriodo(usuarioId, inicio, fim);

            Map<String, Object> response = new HashMap<>();
            response.put("usuario_id", usuarioId);
            response.put("inicio", inicio);
            response.put("fim", fim);
            response.put("total", dados.size());
            response.put("dados", dados);

            return ResponseEntity.ok(response);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("erro", e.getMessage()));
        }
    }

    /**
     * Obter estatísticas de um usuário
     * GET /api/iot/estatisticas/{usuarioId}
     */
    @GetMapping("/estatisticas/{usuarioId}")
    public ResponseEntity<?> obterEstatisticas(@PathVariable String usuarioId) {
        try {
            Map<String, Object> stats = service.obterEstatisticas(usuarioId);

            Map<String, Object> response = new HashMap<>();
            response.put("usuario_id", usuarioId);
            response.put("estatisticas", stats);

            return ResponseEntity.ok(response);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("erro", e.getMessage()));
        }
    }

    /**
     * Buscar alertas de ambiente inadequado
     * GET /api/iot/alertas/{usuarioId}
     */
    @GetMapping("/alertas/{usuarioId}")
    public ResponseEntity<?> buscarAlertas(@PathVariable String usuarioId) {
        try {
            List<IoTData> alertas = service.buscarAlertas(usuarioId);

            Map<String, Object> response = new HashMap<>();
            response.put("usuario_id", usuarioId);
            response.put("total_alertas", alertas.size());
            response.put("alertas", alertas);

            return ResponseEntity.ok(response);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("erro", e.getMessage()));
        }
    }

    /**
     * Buscar último registro de um usuário
     * GET /api/iot/ultimo/{usuarioId}
     */
    @GetMapping("/ultimo/{usuarioId}")
    public ResponseEntity<?> buscarUltimo(@PathVariable String usuarioId) {
        try {
            List<IoTData> dados = service.buscarUltimosRegistros(usuarioId, 1);

            if (dados.isEmpty()) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body(Map.of("mensagem", "Nenhum dado encontrado para o usuário " + usuarioId));
            }

            IoTData ultimo = dados.get(0);
            List<String> recomendacoes = service.gerarRecomendacoes(ultimo);

            Map<String, Object> response = new HashMap<>();
            response.put("usuario_id", usuarioId);
            response.put("dados", ultimo);
            response.put("recomendacoes", recomendacoes);

            return ResponseEntity.ok(response);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("erro", e.getMessage()));
        }
    }
}
