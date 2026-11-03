# Debugging a "Dead" USB-C Port on a Lenovo IdeaPad Pro 16 (AMD Rembrandt)

## Reported Failure

External monitors (Xiaomi Mi Monitor + Sony TV) that normally drive through a
single USB-C port suddenly stopped working, together with the port ceasing to
charge the laptop. Symptoms at the surface:

- No video to external monitors (Xiaomi and Sony TV both blank).
- USB-C port no longer charges the battery.
- Both symptoms appeared at the same time, suggesting a single shared cause.

## Initial Hypothesis

A physically damaged USB-C port (bent/broken connector or a fried PD chip).

## Debugging Timeline

### 1. Monitor config inspection

`modules/monitors.lua` looked fine: `desc:` strings for Xiaomi and Sony
matched the actual monitor EDIDs, and the fallback rule was sane. No config
change had been made. Software config ruled out quickly.

### 2. DRM / kernel connector state (`/sys/class/drm`)

Only `eDP-1` (built-in panel) was `connected`. Every external DP/HDMI
connector (`DP-1`..`DP-7`, `HDMI-A-1`) reported `disconnected`. The kernel was
not even seeing the monitors — no hotplug event, no EDID.

### 3. The smoking gun in the boot log

```
ucsi_acpi USBC000:00: failed to reset PPM!
ucsi_acpi USBC000:00: error -ETIMEDOUT: PPM init failed
```

- `USBC000` is the ACPI device for the laptop's USB-C/PD controller (UCSI).
- The **PPM (Platform Policy Manager)** is the microcontroller that runs Power
  Delivery negotiation (charging) AND DisplayPort Alt Mode (video over USB-C).
- It failed to initialize at boot => **no charging AND no external video at
  the same time**, exactly the reported failure.

### 4. Corroborating evidence of a dead PPM

- `/sys/class/typec/` was empty (no USB-C port stack at all).
- `boltctl domains` listed nothing (no USB4/Thunderbolt domain).
- `ACAD online=0`, battery `Discharging` — the charger was never negotiated.
- Plugging the Xiaomi monitor in over USB-C enumerated a `2717:0101 BillBoard
Device` — a Xiaomi signature that _alternate-mode negotiation failed_.

### 5. Port-by-port isolation

| Laptop port             | Charging | USB data | Video              |
| ----------------------- | -------- | -------- | ------------------ |
| USB-C #1 (charge+video) | dead     | dead     | dead (PPM timeout) |
| USB-C #2 (charge-only)  | works    | works    | no DP Alt Mode     |
| HDMI                    | —        | —        | no HPD/EDID        |

Swapping the monitor cable to the second USB-C port restored charging but not
video — narrowing the fault to the USB-C/DP subsystem rather than the GPU.

## Root Cause

The **Embedded Controller (EC)** — the laptop's always-on power microcontroller —
had a **wedged PPM (USB-C/PD controller)**: it stopped responding to the OS
(`-ETIMEDOUT`), taking down USB-C charging and DP Alt Mode simultaneously.

This is **not** physical hardware damage. The port, PD chip, and GPU were
intact; only the EC's USB-C policy-manager firmware was stuck.

## Why an EC Reset Fixes This

The EC runs on its own backup power and lives through normal shutdowns, so a
wedged PPM "survives" reboots. A full EC reset drains that backup power and
forces the EC to reinitialize from scratch, re-running PPM bring-up cleanly.

How (Lenovo): shut down → unplug **everything** (AC, USB-C, HDMI) → hold power
button **60 seconds** → optionally use the "Disable Battery"/EC-reset pinhole
in BIOS → power back on.

## Resolution

After a single EC reset, everything returned:

| Signal               | Before                                | After                                          |
| -------------------- | ------------------------------------- | ---------------------------------------------- |
| `ucsi_acpi` PPM init | `failed to reset PPM!` / `-ETIMEDOUT` | clean boot, no errors                          |
| `/sys/class/typec`   | empty                                 | `port0` + `port0-partner`                      |
| Charging             | `Discharging`, ACAD offline           | `ucsi-source-psy-USBC000` online, **Charging** |
| Xiaomi monitor       | billboard device, no DRM connector    | `DP-2` = Xiaomi 3840x2160@60, as configured    |

## Lessons

- **Never jump to "hardware is dead" from "everything broke overnight."** A
  single-symptom source (the EC/USB-C PPM) explains multi-symptom failures.
- **UCSI/PPM boot errors are the best early diagnostic** for
  USB-C charging + DisplayPort Alt Mode failures on AMD/Lenovo laptops.
- **A full EC reset is free, safe, and frequently resurrects UCSI/PPMs** — do
  it before spending money on repairs or replacing cables/hubs.
