# Fridge Freezer Monitor

This is a project I created to monitor my garage Fridge and Freezer after having a couple of times where the fuse or power went out so I wanted a way to monitor it both from Home Assistant and visually when I went to the garage. Feel free to use or modify.

The monitor can be used anywhere a fridge or freezer needs monitoring. An ESP32-C3 reads two wired DS18B20 probes, updates a 2.13-inch monochrome e-paper display (freezer left by default, with a reversible layout), and drives a single addressable RGB status LED. Home Assistant can record temperature, warn about faults and monitor independently controlled appliance plugs.

**Project status (1 January 2027):** The ESP32-C3 firmware has been validated, compiled and installed on the prototype using ESPHome 2026.12.3. Both installed DS18B20 probes are reporting real fridge/freezer temperatures to Home Assistant and have been checked in an ice-water bath. The current firmware adds centred temperatures with trend arrows and a smooth RGB heartbeat. Display redraw and both layout-switch positions were previously confirmed via device logs; verify physical alignment, arrow behaviour and all refresh paths on your own build. Configure unique sensor ROM addresses and individual calibration offsets for each build. The enclosure has been iterated using physical fit feedback. The four-magnet bracket and header-equipped back are printable designs, not load-rated or fully field-tested. The reusable Home Assistant blueprints are reference examples, not claimed to have been deployed or tested on a live appliance. Test every alarm and recovery path before relying on the system.

## Display controls

- **Swap Display Sides**: switch off (default) for freezer left, fridge right; on for fridge left, freezer right. The choice is stored on the ESP32 and restored after restart.
- **Refresh Display**: press in Home Assistant to request a full redraw.
- Temperatures stay centred in each half, with an up arrow for warming or a down arrow for cooling at the outer edge. No arrow is shown for a stable, invalid or not-yet-initialised trend. The trend compares readings five minutes apart, with a 0.3 °C threshold; arrows follow the probes when the layout is swapped.
- The display refreshes on a change of at least 0.5 °C from the last drawn reading or a change in trend (at least 60 seconds between such redraws), or after 10 minutes without a redraw. Warnings, probe faults/recovery, API connectivity, clock validity and layout changes bypass the temperature cooldown when the screen is idle.
- Both probes are still sampled every 10 seconds. LED and Home Assistant monitoring remain independent of the screen refresh schedule.
- The RGB heartbeat smoothly fades from 0% to 30% and back over four seconds, pauses for one second, and repeats. Critical temperatures and probe faults flash red instead.
- Independent calibration offsets are supported for both probes; see the [ice-water calibration guide](esphome/README.md#probe-calibration). The public defaults are zero, not the prototype's measured corrections.

## Contents

- [Parts, wiring and bench test](docs/hardware.md)
- [Firmware and commissioning](esphome/README.md)
- [ESPHome YAML](esphome/garage-fridge-freezer.yaml)
- [3D-printable parts and assembly](3d-print/README.md)
- [Home Assistant setup and safety checks](home-assistant/README.md)
- [Power watchdog blueprint](home-assistant/blueprints/power-watchdog.yaml)
- [Temperature / availability watchdog blueprint](home-assistant/blueprints/temperature-watchdog.yaml)
- [Generic device-offline watchdog blueprint](home-assistant/blueprints/device-offline-watchdog.yaml)

## Architecture

```mermaid
flowchart LR
    F[Freezer DS18B20] --> C[ESP32-C3]
    R[Fridge DS18B20] --> C
    C --> D[2.13-inch e-paper]
    C --> L[RGB heartbeat]
    C <-->|Wi-Fi / ESPHome API| H[Home Assistant]
    FP[Freezer smart plug] <-->|State / optional restore| H
    RP[Fridge smart plug] <-->|State / optional restore| H
    H --> N[Phone notifications]
```

Power the monitor from its own USB supply, not from either controlled socket. For a household outage, an independent battery-powered alarm or UPS-backed HA/network is advisable: a monitor that loses power or connectivity cannot guarantee an immediate phone notification. E-paper retains the last image without power; check the live LED and timestamp before trusting the display. The LED is not a safety-rated power indicator.

Neither the printed enclosure nor the automations are safety-certified. Do not modify mains wiring, bypass appliance protections, drill into appliance walls, or use a smart plug that is not rated for the compressor's start-up/inrush current. Check appliance and plug instructions before enabling automatic recovery. If a plug repeatedly trips or overheats, investigate rather than repeatedly re-energising it.

## Reproduction notes

The CAD files are editable in OpenSCAD; the STL files are in millimetres. Build locally first and only then install. Probe thresholds indicate possible problems, not food safety or the condition of food after an outage. No personal Wi-Fi credentials, device IDs, address or phone identifiers are included.
