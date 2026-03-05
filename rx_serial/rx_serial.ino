char data;

void setup() {
  Serial.begin(9600);    // USB to Processing
  Serial1.begin(9600);   // UART from FPGA
}

void loop() {
  while (Serial1.available() > 0) {
    data = Serial1.read();
    Serial.write(data);
  }
}