package com.nova.iot;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class NovaIotApplication {

    public static void main(String[] args) {
        SpringApplication.run(NovaIotApplication.class, args);
        System.out.println("\n✅ NOVA IoT Backend iniciado com sucesso!");
        System.out.println("📊 API disponível em: http://localhost:8080");
        System.out.println("🔌 Aguardando dados do ESP32...\n");
    }
}
