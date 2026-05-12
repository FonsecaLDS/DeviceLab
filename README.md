# DeviceLab - Industrial Device Simulator

DeviceLab is a Lazarus/Object Pascal desktop application created as a technical portfolio project.

The goal is to demonstrate practical skills related to industrial/engineering software, desktop application development, device simulation, diagnostics, protocol-style communication, data processing, and clean software architecture.

This project is not intended to be a commercial product. It is a proof-of-capability application designed to show how a diagnostic tool could be structured and extended over time.

## Overview

DeviceLab simulates an industrial or marine device diagnostic tool.

The application allows the user to:

- simulate a device connection;
- start and stop real-time diagnostic simulation;
- display live diagnostic values;
- generate text-based protocol packets;
- view sent and received packet logs;
- keep TCP and UDP communication modes as safe placeholders for future development.

No real network communication is opened by default.

## Main Features

- Professional desktop interface using Lazarus/LCL.
- Device connection controls.
- Internal application state system.
- Real-time simulated diagnostic values.
- Packet/log console with timestamps.
- Simple simulated protocol packet generation.
- Basic validation and error handling.
- Modular code organization.

## User Interface Sections

The main window is organized into these areas:

- **Connection**
  - Device ID field.
  - Protocol mode selector.
  - Connect and disconnect buttons.

- **Device Status**
  - Current state.
  - Last packet time.

- **Diagnostic Values**
  - Temperature.
  - RPM.
  - Voltage.
  - Current.
  - Signal quality.
  - Error count.

- **Controls**
  - Start Simulation.
  - Stop Simulation.
  - Clear Logs.

- **Packet / Log Console**
  - Timestamped system messages.
  - Simulated transmitted packets.
  - Simulated received acknowledgements.
  - Warnings and errors.

## Simulated Values

The simulator periodically generates realistic-looking values:

| Value | Range |
| --- | --- |
| Temperature | 35.0 to 95.0 C |
| RPM | 600 to 3600 rpm |
| Voltage | 10.5 to 14.8 V |
| Current | 0.5 to 25.0 A |
| Signal quality | 0 to 100% |
| Error count | Incremented occasionally |
| Last packet time | Updated every simulation cycle |

The simulation runs using a `TTimer`, currently configured to update once per second.

## Simulated Protocol

DeviceLab uses a simple text-based simulated protocol.

Packet format:

```text
$DEV,<DEVICE_ID>,TEMP,<temperature>,RPM,<rpm>,VOLT,<voltage>,CURR,<current>,SIGNAL,<signal_quality>,ERR,<error_count>#
```

Example:

```text
$DEV,ENGINE_01,TEMP,72.5,RPM,2450,VOLT,12.8,CURR,8.3,SIGNAL,94,ERR,0#
```

The packet builder forces the decimal separator to `.` so packet output does not depend on the Windows regional settings.

## Application States

The application uses a simple internal state system:

| State | Meaning |
| --- | --- |
| `Disconnected` | No simulated device connection is active. |
| `Connected` | A device is connected, but simulation is stopped. |
| `Simulating` | Diagnostic values and packets are being generated. |
| `Error` | An unexpected simulation error occurred. |

Button availability changes according to the current state:

- Disconnect is disabled when disconnected.
- Start Simulation is enabled only when connected.
- Stop Simulation is enabled only while simulating.
- Device ID and protocol mode are editable only while disconnected or in error state.

## Logs

The log console displays timestamped messages:

```text
[14:32:10] INFO  Device simulator initialized
[14:32:12] TX    $DEV,ENGINE_01,TEMP,72.5,RPM,2450,VOLT,12.8,CURR,8.3,SIGNAL,94,ERR,0#
[14:32:12] RX    ACK
[14:32:14] WARN  Signal quality below recommended threshold
[14:32:18] ERROR Simulated packet timeout
```

Log behavior:

- messages are appended to the console;
- the latest log remains visible;
- the log is capped to avoid unbounded growth;
- logs can be cleared with the Clear Logs button.

## Project Structure

```text
DeviceLab/
  project1.lpi          Lazarus project file
  project1.lpr          Program entry point
  unit1.pas             Main form logic
  unit1.lfm             Main form layout
  DeviceSimulator.pas   Simulated diagnostic values and simulator state
  ProtocolPackets.pas   Simulated protocol packet builder
  project1.ico          Application icon
  project1.res          Lazarus resource file
  backup/               Existing backup files
```

## Code Architecture

The code is intentionally separated into small units.

### `unit1.pas`

Main form unit.

Responsibilities:

- UI event handling;
- button state updates;
- application state transitions;
- input validation;
- timer handling;
- diagnostic display updates;
- log console updates.

This unit coordinates the application, but it does not directly own packet-building logic or value-generation rules.

### `DeviceSimulator.pas`

Simulation unit.

Responsibilities:

- store current device values;
- start and stop the simulator;
- reset default values;
- generate new diagnostic values;
- update the last packet timestamp.

Important types:

```pascal
TDeviceValues = record
  Temperature: Double;
  RPM: Integer;
  Voltage: Double;
  Current: Double;
  SignalQuality: Integer;
  ErrorCount: Integer;
  LastPacketTime: TDateTime;
end;
```

```pascal
TDeviceSimulator = class
```

### `ProtocolPackets.pas`

Protocol helper unit.

Responsibilities:

- build text packets from device values;
- keep packet formatting outside UI event handlers.

Important type:

```pascal
TProtocolPacketBuilder = class
```

Important method:

```pascal
class function BuildDevicePacket(
  const ADeviceID: string;
  const AValues: TDeviceValues
): string;
```

## How to Open the Project

1. Open Lazarus.
2. Choose **Project > Open Project**.
3. Select:

```text
D:\DeviceLab\project1.lpi
```

4. Lazarus should load the main form and project units.

## How to Run

Inside Lazarus:

1. Open the project file `project1.lpi`.
2. Build the project using **Run > Build**.
3. Run using **Run > Run** or press `F9`.

The executable target is configured as:

```text
DeviceLab
```

## How to Use the Application

1. Start the application.
2. Keep the default Device ID `ENGINE_01` or enter another valid ID.
3. Select a protocol mode.
   - `Simulated` is the active supported mode.
   - `TCP Placeholder` and `UDP Placeholder` do not open network ports yet.
4. Click **Connect**.
5. Click **Start Simulation**.
6. Watch the diagnostic values update every second.
7. Watch packet messages appear in the log console.
8. Click **Stop Simulation** to pause generation.
9. Click **Disconnect** to return to the disconnected state.
10. Click **Clear Logs** to clear the console.

## Validation and Safety

DeviceLab includes basic safety and validation rules:

- Device ID cannot be empty.
- Device ID may contain only letters, numbers, underscore, or hyphen.
- Simulation cannot start unless the device is connected.
- Duplicate simulation starts are prevented.
- TCP and UDP modes are placeholders only.
- No credentials are stored.
- No real ports are opened by default.
- No unsafe file operations are performed.

## Current Limitations

- TCP communication is not implemented yet.
- UDP communication is not implemented yet.
- Packet parsing is not implemented yet.
- Logs are displayed only in the UI and are not exported to file.
- There are no automated tests yet.
- The UI is currently fixed-size and can be improved with better anchoring/resizing behavior.

## Suggested Next Steps

Good future improvements:

- Add a packet parser.
- Add unit tests for `ProtocolPackets.pas`.
- Add TCP server mode.
- Add UDP packet broadcast.
- Add export logs to file.
- Add diagnostic report generation.
- Add persistent simulation settings.
- Add README screenshots.
- Add a cleaner project name/file rename from `project1.*` to `DeviceLab.*`.
- Add CI or a repeatable build script if the project is moved to GitHub.

## Portfolio Notes

This project demonstrates:

- Lazarus/Object Pascal desktop development;
- LCL component-based UI development;
- event-driven programming;
- state-based UI behavior;
- timer-based simulation;
- protocol-style packet formatting;
- separation of concerns;
- basic validation and error handling;
- safe incremental architecture for future TCP/UDP communication.

## Development Philosophy

DeviceLab is intentionally simple and stable.

The first version focuses on:

- clean structure;
- readable code;
- small units;
- no unnecessary dependencies;
- no hidden side effects;
- no real network behavior until explicitly added.

The architecture is prepared so future communication layers can be added without rewriting the whole UI.
