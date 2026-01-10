# IoT-App Monitoring Platform

Platform monitoring berbasis Grafana Open Source dengan integrasi InfluxDB dan MQTT.

## Arsitektur
- **MQTT Broker (NanoMQ)**: Node penangkap data dari sensor/device.
- **InfluxDB**: Database deret waktu (Time Series) untuk penyimpanan data sensor.
- **Grafana**: Visualisasi data dan dashboard monitoring.

## Folder Structure
- `grafana/`: Kode sumber lengkap Grafana.
- `iot-provisioning/`: Konfigurasi otomatis datasource dan dashboard.
- `docker-compose.yml`: Orkestrasi layanan (Grafana, InfluxDB, NanoMQ).

## Cara Menjalankan secara Lokal

### 1. Persiapan Environment
Salin file `.env.example` menjadi `.env`:
```bash
cp .env.example .env
```

### 2. Build dan Jalankan Container
Jalankan perintah berikut untuk mengecilkan (build) image dan menjalankan service:
```bash
docker compose up -d --build
```

> **Note**: Proses build awal mungkin memakan waktu karena melibatkan kompilasi Go (backend) dan Node.js (frontend).

### 3. Akses Platform
- **Grafana**: [http://localhost:3000](http://localhost:3000) (User: `admin`, Password: `admin` atau sesuai `.env`)
- **InfluxDB**: [http://localhost:8086](http://localhost:8086)
- **NanoMQ (MQTT)**: `localhost:1884`

## Pengiriman Data (Testing)
Anda dapat mencoba mengirim data ke MQTT broker untuk divisualisasikan:
```bash
# Contoh menggunakan mosquitto_pub
mosquitto_pub -h localhost -p 1884 -t "environment/temperature" -m "25.5"
```

*Catatan: Anda akan membutuhkan MQTT-to-InfluxDB bridge atau plugin InfluxDB agar data otomatis tersimpan ke DB.*