# Parts and wiring

## Bill of materials

| Qty | Item | Notes |
|---:|---|---|
| 1 | ESP32-C3 Super Mini | 4 MB flash; board with or without male headers; verify pinout |
| 1 | WeAct Studio 2.13-inch monochrome (250 × 122) SPI e-paper | The tested prototype uses ESPHome's `epaper_spi` component with model `ssd1683`, native 122 × 250 pixels and rotation/mirroring configured in the YAML. Revisions differ. |
| 2 | DS18B20 waterproof temperature probes | 3-wire, rated for freezer temperatures; verify the specific cable and sensor |
| 1 | 4.7 kΩ resistor | Shared data pull-up to 3.3 V |
| 1 | WS2812-compatible 5050 RGB breakout | 5 V power, DI input (board may be labelled WS2811) |
| 1 | 74AHCT125 or equivalent suitable 3.3-to-5 V logic buffer | 5 V powered; tie active-low OE to GND |
| 1 | 330 Ω resistor | Series between buffer output and LED DI |
| 1 | 100 nF capacitor | Close to buffer supply; add local LED supply decoupling per module guidance |
| 1 | 5 V USB supply and USB-C data cable | Independent of the monitored plugs; adequate current for ESP32 + display + LED |
| 2 | Thin FFC sections and matching breakout/connectors | Optional, one per door; e.g. 1–1.25 mm pitch with spare conductors |
| as needed | Insulated wire, heat shrink, neutral-cure electronics-grade sealant, strain relief | Verify low-temperature rating and keep away from direct food contact |
| 1 set | Printed front, rear, optional diffuser, magnetic mount | See [print instructions](../3d-print/README.md) |
| 4 | 10 × 2 mm disc magnets | Existing prototype size; holding strength must be tested on actual appliance |
| 1 | 26 × 16 mm rubber/silicone pad (approx. 1 mm incl. adhesive) | Grip without lifting magnets off steel |
| 4 | M3 screws, plus short M2.5 screws for display and LED | Check safe screw depth; longer screws may be needed through bracket |
| 2 | Compatible smart plugs (optional) | Rated for refrigerator/freezer inductive loads, with local power-on restore behaviour if supported |

## ESP32-C3 connections

Component side facing you, USB-C down. Verify the actual board labels before connecting, especially variants. Wire colours below were those supplied with the WeAct module; other harnesses may differ.

| Display signal | Example colour | ESP32-C3 |
|---|---|---|
| BUSY | Purple | GPIO0 |
| RES | Orange | GPIO1 |
| D/C | White | GPIO3 |
| CS | Blue | GPIO5 |
| SCL (SPI clock) | Green | GPIO6 |
| SDA (SPI MOSI) | Yellow | GPIO7 |
| GND | Black | GND |
| VCC | Red | 3.3 V |

Despite the SCL/SDA labels, this display uses SPI, not I²C. GPIO4 is reserved for the shared probes; GPIO10 for the LED.

```text
                  COMPONENT SIDE — USB-C AT BOTTOM
                       +------------------+
        Purple BUSY <--| GPIO0     GPIO21 |-- spare
       Orange RESET <--| GPIO1     GPIO20 |-- spare
                       | GPIO2     GPIO10 |--> LED logic buffer
          White D/C <--| GPIO3      GPIO9 |-- avoid boot strap
           1-Wire   <--| GPIO4      GPIO8 |-- avoid boot strap
         Display VCC <--| 3.3V       GPIO7 |--> yellow SDA
              Ground <--| GND        GPIO6 |--> green SCL
             LED 5V <--| 5V         GPIO5 |--> blue CS
                       +------ USB-C -----+
```

GPIO2, GPIO8 and GPIO9 are strapping pins; do not add loads to these in this project. Board markings and variant hardware can differ.

## Shared DS18B20 data bus

```text
ESP32 3.3V ----+-----------------+-----------------+
               |                 |                 |
             4.7k               VDD               VDD
               |              freezer           fridge
GPIO4 ---------+---------------- DQ --------------- DQ
GND ---------------------------- GND -------------- GND
```

Use powered three-wire operation (not parasite power). One pull-up resistor for the entire bus, ideally near the ESP32. Do not pull GPIO4 up to 5 V. Probe wire colours are not guaranteed; confirm their pinout before applying power. Keep wiring reasonably short and avoid long star branches where practical. Check for stable readings after final routing.

## LED circuit

```text
ESP32 GPIO10 --> 74AHCT125 input
                 output --> 330 ohm --> LED DI
ESP32 5V ------> 74AHCT125 VCC and LED 5V
ESP32 GND -----> 74AHCT125 GND, active-low OE, LED GND
                 100 nF across buffer VCC/GND near IC
LED DO --------> unconnected
```

Use the module's DI rather than DO pin. A 5 V LED may not reliably recognise a 3.3 V GPIO high, hence the AHCT buffer. All supplies share ground. Never directly connect a 5 V logic signal to an ESP32 GPIO.

## Door routing and sensor mounting

- Prefer an existing manufacturer-approved probe route if one exists; do not drill a fridge/freezer wall.
- A short FFC section can cross the gasket without a thick round cable. Use matching pitch breakout connectors if possible; avoid attempting to solder fine exposed contacts directly without proper skill and strain relief.
- Keep bulky joints, heat shrink and connectors away from the actual seal. Inspect fine-pitch solder joints before and after shrinking insulation: adjacent FFC conductors can be pushed together by heat shrink. With USB disconnected, check each conductor for continuity and for unintended shorts before reconnecting. Check gasket compression with a paper strip at and around the crossing. Avoid hinge pinch points, sharp bends and places that will flex repeatedly. If the seal leaks, stop using the route.
- Protect splices from condensation using individually insulated conductors, adhesive-lined heat shrink, and suitable neutral-cure electronics-grade sealant where needed. Follow cure and temperature instructions; never seal over wet joints. Keep non-food-contact materials away from food. Avoid ordinary acid-cure silicone on electronics.
- Locate each probe around mid-height, away from cooling plates, vents, direct contact with the liner or food and moving drawers. Door mounting is convenient but can read warmer during door openings. Secure a probe with low-temperature-rated removable clips; check against another thermometer.

## Bench test before installation

1. Flash the bare board by USB first. Test recognition before soldering.
2. Unplug USB for all rewiring; check 5 V/3.3 V/GND for shorts and continuity to intended pins.
3. Connect the display; confirm left/right labels, update and fault indicators.
4. Connect and identify the probes one at a time (see firmware guide).
5. Connect the buffered LED; check its colours and pulse patterns.
6. Compare both readings with a known thermometer, perform the [ice-water calibration](../esphome/README.md#probe-calibration) if needed, and test temperature changes and disconnected probes.
7. Only after a successful bench test fit the enclosure and route cables.

References: [ESPHome One Wire](https://esphome.io/components/one_wire/gpio/), [Dallas temperature](https://esphome.io/components/sensor/dallas_temp/), [SPI e-paper](https://esphome.io/components/display/epaper_spi/), [RMT LED strip](https://esphome.io/components/light/esp32_rmt_led_strip/).
