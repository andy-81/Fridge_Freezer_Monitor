# ESPHome setup

1. Copy `garage-fridge-freezer.yaml` to ESPHome Device Builder. Merge the example secret keys into your existing ESPHome `secrets.yaml`, not Home Assistant Core's secrets file.
2. Generate a unique API encryption key (32 random bytes encoded in base64; e.g. `openssl rand -base64 32`) and OTA password (e.g. `openssl rand -hex 24`). Never commit secrets.yaml.
3. Validate and install using USB on the bare ESP32-C3. If USB is not detected, try a known data cable, hold BOOT and tap RESET; select the correct board. After the initial USB flash, use OTA.
4. Connect a single DS18B20 and restart. The 1-Wire scan in ESPHome logs reports the detected ROM address. Label it and repeat with the other probe. Replace both placeholder addresses in the YAML with the actual 64-bit addresses; do not swap fridge/freezer. Reflash and verify.
5. Add the discovered ESPHome node to Home Assistant using the matching API key. Check temperature and diagnostic entities.
6. Verify the display orientation and colour order; panels and LED modules vary. The ESPHome display model is the candidate used by the compiled prototype; if display fails, identify the exact panel model/driver before changing settings.

Both probes update every 10 s. A stale/missing reading becomes a fault; the display refreshes every 60 s and requests a full refresh every 10 updates. The clock is synced from Home Assistant. While HA/network is unavailable, local temperature and LED logic continue; the timestamp may be unsynced. E-paper retains an image when power is removed.

| LED | Meaning |
|---|---|
| Purple blink | Startup while probes initialise (up to 45 seconds) |
| Green slow pulse | Both temperatures normal, HA API connected |
| Blue slow pulse | Both temperatures normal, HA API not connected |
| Amber blink | Temperature outside normal range |
| Red fast blink | Missing/invalid probe or critical warm reading |
| Off for an extended time | No visible heartbeat; investigate supply, board or LED |

The temperature limits are display warning defaults, not food safety determinations. The monitor never controls a fridge or freezer directly.
