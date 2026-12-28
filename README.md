# LW010-CT iOS SDK Guide (Swift)

* This package only supports devices based on LW010-CT.
* Only the SDK layer is documented here. The package also contains a built-in UI layer, which is not required for SDK integration.

## Contents

| Folder | Description |
| --- | --- |
| `Sources/MKLoRaWANCTSwift/SDK` | SDK layer: scanning, connection, data reading and device configuration |
| `Sources/MKLoRaWANCTSwift/Common` | Shared objects: bundle resource, connect model, notification names |

## Design instructions

* Device communication is divided into two stages: Scanning stage and Connection stage.
* `MKCTSwiftCentralManager` is the global manager: it checks the phone's bluetooth state, listens for state changes, and scans/connects devices.
* `MKCTSwiftInterface`: after the device is connected, device data can be read and configured through the interfaces declared in the SDK layer.

## Scanning Stage

`MKCTSwiftCentralManager` scans and analyzes the advertisement data of LW010-CT devices.
Each scanned device is reported as a dictionary; all keys and parsing rules are documented in the `MKCTSwiftCentralManager+BLE` file.

## Connection Stage

The device broadcast information indicates whether a password is required when connecting.

1. Password required: `connectPeripheral(_:password:sucBlock:failedBlock:)`
2. No password: `connectPeripheral(_:sucBlock:failedBlock:)`

# Get Started

### Development environment

* Xcode 16 or higher;
* iOS 18.0 or higher (the package declares `platforms: [.iOS(.v18)]`).

### Import to Project

Swift Package Manager

`MKLoRaWANCTSwift` is available through Swift Package Manager. Add the following line to your `Package.swift` dependencies:

```swift
.package(url: "https://github.com/MKLoRa/MKLoRa-LW010-CT-Swift.git", branch: "main")
```

The package provides two products:

| Product | Contents |
| --- | --- |
| `MKLoRaWANCTSwiftSDK` | SDK layer only: scanning, connection, data reading and device configuration |
| `MKLoRaWANCTSwift` | SDK layer plus the built-in UI layer |

Depend on `MKLoRaWANCTSwiftSDK` if you only need the SDK layer.

```swift
.target(
    name: "YourApp",
    dependencies: [
        .product(name: "MKLoRaWANCTSwiftSDK", package: "MKLoRaWANCTSwift")
    ]
)
```

Then import the module:

```swift
import MKLoRaWANCTSwiftSDK   // SDK layer only
// import MKLoRaWANCTSwift // SDK layer + built-in UI layer
```

Add the bluetooth usage description to your `Info.plist`:

```xml
<key>NSBluetoothAlwaysUsageDescription</key>
<string>Bluetooth is required to communicate with the device.</string>
```

## Dependencies

| Package | Purpose |
| --- | --- |
| `SnapKit` | Auto layout |
| `MKBaseSwiftModule` | Macros / helpers (font, color, layout, validation) |
| `MKSwiftCustomUI` | Base UI components |
| `MKSwiftBleModule` | BLE base central manager |
| `MKLoRaSwiftCommonModule` | Shared LoRa SDK helpers |
| `IQKeyboardManager` | Keyboard avoiding |

## SDK Usage

### 1. Get the shared instance

```swift
let manager = MKCTSwiftCentralManager.shared
```

### 2. Scan for devices

```swift
manager.delegate = self
manager.startScan()
```

```swift
extension ViewController: MKCTSwiftCentralManagerScanDelegate {

    func mk_ct_receiveDevice(_ deviceModel: [String: Any]) {
        // deviceModel keys are documented in the MKCTSwiftCentralManager+BLE file
    }
}
```

Stop scanning:

```swift
manager.stopScan()
```

### 3. Connect / disconnect

```swift
let peripheral = deviceModel["peripheral"] as? CBPeripheral
MKCTSwiftCentralManager.shared.connectPeripheral(peripheral,
                                        password: "12345678",
                                        sucBlock: { peripheral in
    // connected
}, failedBlock: { error in
    // handle error
})
```

```swift
MKCTSwiftCentralManager.shared.disconnect()
```

### 4. Notifications

* `mk_ct_peripheralConnectStateChangedNotification`
* `mk_ct_centralManagerStateChangedNotification`
* `mk_ct_deviceDisconnectTypeNotification`

### 5. Read and configure data

Interfaces are declared in `MKCTSwiftInterface+Read.swift`, `MKCTSwiftInterface+Config.swift`, `MKCTSwiftInterface.swift`.
All interfaces use the same callback style:

```swift
MKCTSwiftInterface.ct_readDeviceModel(sucBlock: { returnData in
    // handle the result
}, failedBlock: { error in
    // handle error
})
```
