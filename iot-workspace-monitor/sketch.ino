// NOVA IoT - FIAP 2025
#include <WiFi.h>
#include <PubSubClient.h>
#include <DHT.h>
#include <ArduinoJson.h>

const char* ssid = "Wokwi-GUEST";
const char* password = "";
const char* mqtt_server = "test.mosquitto.org";
const char* mqtt_topic = "fiap/nova/workspace/dados";

#define DHT_PIN 4
#define PIR_PIN 5
#define LDR_PIN 34
#define LED_RED 25
#define LED_YELLOW 26
#define LED_GREEN 27
#define BUZZER_PIN 13

DHT dht(DHT_PIN, DHT22);
WiFiClient espClient;
PubSubClient client(espClient);

unsigned long lastMsg = 0;
unsigned long lastPir = 0;
int ciclos = 0;
bool ativo = false;

void setup() {
  Serial.begin(115200);
  pinMode(PIR_PIN, INPUT_PULLUP);  // Botão com pull-up interno
  pinMode(LDR_PIN, INPUT);
  pinMode(LED_RED, OUTPUT);
  pinMode(LED_YELLOW, OUTPUT);
  pinMode(LED_GREEN, OUTPUT);
  pinMode(BUZZER_PIN, OUTPUT);
  dht.begin();
  delay(500);

  Serial.println("\n========================================");
  Serial.println("  VALORES IDEAIS:");
  Serial.println("========================================");
  Serial.println("  Temperatura: 18-26C");
  Serial.println("  Umidade: 30-70%");
  Serial.println("  Luminosidade: 30-100");
  Serial.println("========================================\n");

  WiFi.begin(ssid, password);
  Serial.print("WiFi");
  int t = 0;
  while (WiFi.status() != WL_CONNECTED && t < 30) {
    delay(500);
    Serial.print(".");
    t++;
  }

  if (WiFi.status() == WL_CONNECTED) {
    Serial.println(" OK");
    client.setServer(mqtt_server, 1883);
  } else {
    Serial.println(" ERRO");
  }
}

void loop() {
  if (!client.connected()) client.connect("nova-esp32");
  client.loop();

  // Botão toggle - detecta apenas pressionamento
  static bool btnAnt = HIGH;
  bool btn = digitalRead(PIR_PIN);

  // Detecta apenas pressionamento (HIGH->LOW com pull-up)
  if (btn == LOW && btnAnt == HIGH && (millis() - lastPir > 300)) {
    lastPir = millis();
    ativo = !ativo;

    if (ativo) {
      Serial.println("\n>>> PRESENCA ATIVADA <<<");
      Serial.println("Clique no botao verde novamente para desativar\n");
      ciclos = 0;
    } else {
      Serial.println("\n>>> PRESENCA DESATIVADA <<<\n");
      digitalWrite(LED_RED, LOW);
      digitalWrite(LED_YELLOW, LOW);
      digitalWrite(LED_GREEN, LOW);
      ciclos = 0;
    }
  }

  btnAnt = btn;

  // Enviar a cada 3s
  if (millis() - lastMsg > 3000) {
    lastMsg = millis();

    float t = dht.readTemperature();
    float u = dht.readHumidity();
    int l = map(analogRead(LDR_PIN), 0, 4095, 1, 100);

    if (isnan(t)) t = 24.0;
    if (isnan(u)) u = 60.0;

    if (ativo) ciclos++;
    else ciclos = 0;

    // Pausa 5 ciclos
    if (ciclos == 5) {
      Serial.println("\n========================================");
      Serial.println("  HORA DE PAUSAR!");
      Serial.println("  Voce trabalhou por 15 segundos");
      Serial.println("========================================\n");
      digitalWrite(LED_YELLOW, HIGH);
      for (int i = 0; i < 3; i++) {
        digitalWrite(BUZZER_PIN, HIGH);
        delay(100);
        digitalWrite(BUZZER_PIN, LOW);
        delay(100);
      }
      ciclos = 0;
    }

    // Verificar qualidade do ambiente (apenas para LEDs locais)
    bool ambienteOk = (t >= 18 && t <= 26 && u >= 30 && u <= 70 && l >= 30 && l <= 100);

    // LEDs - indicação visual
    digitalWrite(LED_RED, LOW);
    digitalWrite(LED_GREEN, LOW);

    if (!ambienteOk) {
      // Ambiente inadequado - LED vermelho
      digitalWrite(LED_RED, HIGH);
    } else if (ativo) {
      // Ambiente OK e usuário presente - LED verde
      digitalWrite(LED_GREEN, HIGH);
    }

    // MQTT - envia dados brutos (Node-RED fará a análise)
    StaticJsonDocument<200> doc;
    doc["usuario_id"] = "user_fiap_001";
    doc["timestamp"] = millis() / 1000;
    doc["presenca"] = ativo;
    doc["temperatura"] = (float)((int)(t * 10)) / 10.0;
    doc["umidade"] = (float)((int)(u * 10)) / 10.0;
    doc["luminosidade"] = l;

    char buf[200];
    serializeJson(doc, buf);

    if (client.publish(mqtt_topic, buf)) {
      Serial.print("Enviado [");
      Serial.print(millis()/1000);
      Serial.print("s] - Ciclo: ");
      Serial.print(ciclos);
      Serial.print("/5 | Temp: ");
      Serial.print(t, 1);
      Serial.print("C | Umid: ");
      Serial.print(u, 1);
      Serial.print("% | Lum: ");
      Serial.println(l);
    }
  }
}
