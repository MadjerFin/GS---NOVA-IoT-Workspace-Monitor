# 📚 GUIA ESSENCIAL - NOVA IoT Workspace Monitor

## 🎯 ARQUIVOS NECESSÁRIOS DO PROJETO

### 📁 Estrutura Mínima:
```
GS/
├── backend-java/          # Backend Spring Boot + Oracle
│   ├── src/
│   ├── pom.xml
│   └── RUN.bat           # ⚡ Execute este para rodar o backend
│
└── iot-workspace-monitor/ # ESP32 + Node-RED
    ├── sketch.ino         # ⚡ Código do ESP32 (cole no Wokwi)
    ├── wokwi-diagram.json # ⚡ Circuito do Wokwi
    ├── wokwi-libraries.txt
    └── node-red-flow.json # ⚡ Fluxo do Node-RED
```

---

## 🚀 COMO USAR (3 PASSOS)

### **PASSO 1: Iniciar Backend Java**
```bash
cd backend-java
RUN.bat
```
**Aguarde ver:** `Started NovaIotApplication in X seconds`

---

### **PASSO 2: Iniciar Node-RED**
```bash
node-red
```
1. Abra: http://localhost:1880
2. Menu (☰) → Import
3. Cole o conteúdo de `node-red-flow.json`
4. Clique **Deploy**

---

### **PASSO 3: Wokwi (ESP32)

### Wokwi.com (com WiFi)
1. Acesse: https://wokwi.com/
2. Cole o código de `sketch.ino`
3. Clique em "diagram.json" → Cole conteúdo de `diagram.json`
4. Use "libraries.txt" já existente ou cole conteúdo de `wokwi-libraries.txt`
5. Clique ▶️ **Start Simulation**

**Se WiFi não conectar:** Tente 2-3 vezes (problema comum do Wokwi)


---

## 🎮 FUNCIONALIDADES IMPLEMENTADAS

### **1. Botão (Sensor de Presença)**
- **Clique 1x no PIR:** Ativa presença (LED verde acende)
- **Clique 2x no PIR:** Desativa presença (LED verde apaga)

### **2. DHT22 (Temperatura e Umidade)**
- **Slider superior:** Temperatura (18-26°C é ideal)
- **Slider inferior:** Umidade (30-70% é ideal)

### **3. LDR (Luminosidade)**
- **Slider:** Luminosidade (30-100 é ideal)

### **4. LEDs (Indicadores)**
- 🔴 **LED VERMELHO:** Ambiente inadequado
- 🟡 **LED AMARELO:** Hora de pausar (após 5 ciclos de 3s)
- 🟢 **LED VERDE:** Produzindo OK

### **5. Buzzer**
- Toca após **5 ciclos de 3 segundos** (15s total)
- Indica hora de pausar

---

## 📊 VALORES IDEAIS

```
Temperatura: 18-26°C
Umidade: 30-70%
Luminosidade: 30-100
```

Esses valores aparecem no Serial Monitor ao iniciar o Wokwi.

---

## 🔍 VERIFICAR SE ESTÁ FUNCIONANDO

### **1. Backend Java**
Console deve mostrar:
```
📥 Dados IoT recebidos:
   Usuário: user_fiap_001
   Temperatura: 24.5°C
📊 Dados salvos | Usuário: user_fiap_001 | Qualidade: ideal
```

### **2. Node-RED Debug**
http://localhost:1880 → Aba Debug → Deve mostrar:
```
✅ Resposta Backend: "Dados IoT salvos com sucesso!"
```

### **3. Wokwi Serial Monitor**
```
[3s] Enviado - Ciclos: 1/5 - Temp:24.0°C Umid:60.0% Lum:50
[6s] Enviado - Ciclos: 2/5 - Temp:24.0°C Umid:60.0% Lum:50
...
```

### **4. Oracle Database**
```sql
SELECT usuario_id, temperatura, umidade, luminosidade, qualidade_ambiente
FROM iot_workspace_dados
ORDER BY timestamp_servidor DESC
FETCH FIRST 5 ROWS ONLY;
```

---

## ⚠️ PROBLEMAS COMUNS

### **Problema 1: WiFi não conecta no Wokwi**
**Solução:** Use o simulador Node-RED (mais confiável)
- Importe `node-red-flow-COM-SIMULACAO.json`
- Dados chegam automaticamente


### **Problema 2: Qualidade sempre "inadequada"**
**Causa:** Sensores com valores padrão baixos
**Solução:** Ajuste os sliders no Wokwi:
- DHT22: Temp 24°C, Umid 60%
- LDR: Luminosidade ~70

---

## 🎯 ORDEM DE EXECUÇÃO

```
1. RUN.bat (Backend Java)      ← Aguarde iniciar
2. node-red                      ← Importe flow e Deploy
3. Wokwi ou Simulador            ← Dados começam a chegar
```

---

## 📁 ARQUIVOS ESSENCIAIS

| Arquivo | Localização | Uso |
|---------|-------------|-----|
| `sketch.ino` | iot-workspace-monitor/ | Código ESP32 (Wokwi) |
| `wokwi-diagram.json` | iot-workspace-monitor/ | Circuito (3 LEDs) |
| `wokwi-libraries.txt` | iot-workspace-monitor/ | Bibliotecas Arduino |
| `node-red-flow.json` | iot-workspace-monitor/ | Fluxo principal |
| `RUN.bat` | backend-java/ | Iniciar backend |

---

## 🎉 PRONTO PARA APRESENTAÇÃO!

**Sistema completo com:**
- ✅ ESP32 com 3 LEDs (vermelho, amarelo, verde)
- ✅ Botão on/off
- ✅ Luminosidade 1-100
- ✅ Pausa após 5 ciclos de 3s
- ✅ Valores ideais exibidos
- ✅ Single user (user_fiap_001)
- ✅ Node-RED
- ✅ Backend salvando no Oracle
