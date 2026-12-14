#include "I2Cdev.h"
#include "MPU6050.h"
#include "Wire.h"

MPU6050 sensor;

const int PIN_INT = 4;

int16_t ax, ay, az;
int16_t gx, gy, gz;

float anguloRoll = 0.0;
float offsetRoll = 0.0;
float offsetGyroY = 0.0;

unsigned long tiempoPrevio = 0;
unsigned long tiempoUltimoEnvio = 0;

void setup() {
  Serial.begin(115200);
  Wire.begin();
  pinMode(PIN_INT, INPUT);

  sensor.initialize();

  if (sensor.testConnection()) {
    Serial.println("Calibrando...");
  } else {
    Serial.println("Error de conexion");
  }

  sensor.setIntDataReadyEnabled(true);
  delay(100);

  float sumaRoll = 0.0;
  float sumaGyroY = 0.0;
  int muestras = 0;

  while (muestras < 200) {
    if (digitalRead(PIN_INT) == HIGH) {
      sensor.getMotion6(&ax, &ay, &az, &gx, &gy, &gz);

      sumaRoll  += atan2(-ax, sqrt((long)ay * ay + (long)az * az)) * 180.0 / PI;
      sumaGyroY += gy;

      muestras++;
    }
  }

  offsetRoll  = sumaRoll  / 200.0;
  offsetGyroY = sumaGyroY / 200.0;

  Serial.println("Calibrado");
  tiempoPrevio = millis();
  tiempoUltimoEnvio = millis();
}

void loop() {
  if (digitalRead(PIN_INT) == HIGH) {
    unsigned long tiempoActual = millis();
    float dt = (tiempoActual - tiempoPrevio) / 1000.0;
    tiempoPrevio = tiempoActual;

    sensor.getMotion6(&ax, &ay, &az, &gx, &gy, &gz);

    float accelRoll = (atan2(-ax, sqrt((long)ay * ay + (long)az * az)) * 180.0 / PI) - offsetRoll;
    float gyroY     = (gy - offsetGyroY) / 131.0;

    anguloRoll = 0.98 * (anguloRoll + gyroY * dt) + 0.02 * accelRoll;

    if (tiempoActual - tiempoUltimoEnvio >= 20) {
      tiempoUltimoEnvio = tiempoActual;
      Serial.println(anguloRoll);
    }
  }
}