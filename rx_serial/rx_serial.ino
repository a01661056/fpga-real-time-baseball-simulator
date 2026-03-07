void setup() {
  Serial.begin(9600);    // USB -> PC/Processing
  Serial1.begin(9600);   // FPGA UART -> Arduino
}

void loop() {
  // Need enough bytes to find sync + payload
  if (Serial1.available() < 4) return;

  // Find sync 0xFF 0x0F
  bool synced = false;
  while (Serial1.available() >= 2) {
    uint8_t b1 = Serial1.peek();

    if (b1 != 0xFF) {
      Serial1.read();          // discard until first sync byte
      continue;
    }

    Serial1.read();            // consume 0xFF candidate
    uint8_t b2 = Serial1.read();

    if (b2 == 0x0F) {
      synced = true;
      break;
    }
    // if second byte not 0x0F, keep scanning
  }

  if (!synced) return;
  if (Serial1.available() < 2) return;  // wait payload bytes

  // Payload bytes
  uint8_t p0 = Serial1.read();              // bits 0..7
  uint8_t p1 = Serial1.read();              // bits 8..11 in low nibble, marker in high nibble

  // Marker nibble check (from FPGA tail_latched = "1010" in payload)
  if ((p1 >> 4) != 0x0A) return;

  uint16_t payload = (uint16_t)p0 | ((uint16_t)(p1 & 0x0F) << 8);

  // Decode
  uint8_t state    = (payload >> 7) & 0x1F; // 5 bits
  uint8_t base     = (payload >> 4) & 0x07; // 3 bits
  uint8_t strikes  = (payload >> 2) & 0x03; // 2 bits
  uint8_t win      = (payload >> 1) & 0x01; // 1 bit
  uint8_t gameOver =  payload       & 0x01; // 1 bit

  // Safety filters
  if (state > 30) return;
  if (base > 4) return;
  if (strikes > 3) return;

  // Consistency filters
  if (strikes == 3 && state != 24) return;       // 3 strikes only in lose state
  if (win == 1 && gameOver == 1) return;         // cannot be both
  if (win == 1 && state != 30) return;           // win only in s30
  if (gameOver == 1 && state != 24) return;      // game over only in s24

  // Forward as CSV for Processing
  Serial.print(state);
  Serial.print(",");
  Serial.print(base);
  Serial.print(",");
  Serial.print(strikes);
  Serial.print(",");
  Serial.print(win);
  Serial.print(",");
  Serial.println(gameOver);
}