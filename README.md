# BeaconScout (`ios-corebluetooth-20260319-142639-9ee602`)

BeaconScout is a production-style SwiftUI MVVM sample that demonstrates CoreBluetooth central scanning for nearby BLE peripherals.

## Selected Feature
- **CoreBluetooth** (`CBCentralManager` peripheral discovery)

## Architecture (MVVM)
- **Model**: `BluetoothAuthorizationState`, `BluetoothPeripheral`
- **ViewModel**: `BluetoothScannerViewModel` owns scan state, device list, and error handling
- **View**: `BluetoothScannerView` renders status, controls, and discovered peripherals
- **Service layer**: `BluetoothScanningServicing` protocol + `LiveBluetoothScannerService`

## What the app demonstrates
- Observing runtime Bluetooth state via `centralManagerDidUpdateState`.
- Starting/stopping BLE scan sessions through `scanForPeripherals`.
- Streaming discovered peripherals into a deduplicated, RSSI-sorted list.
- Displaying scan/session status with graceful error messaging.

## Build
```bash
xcodegen generate
xcodebuild -project BeaconScout.xcodeproj \
  -scheme BeaconScoutApp \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath .derived-data \
  CODE_SIGNING_ALLOWED=NO \
  ARCHS=arm64 \
  ONLY_ACTIVE_ARCH=YES \
  build
```

## Test
```bash
xcodebuild -project BeaconScout.xcodeproj \
  -scheme BeaconScoutApp \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -derivedDataPath .derived-data \
  CODE_SIGNING_ALLOWED=NO \
  test
```

## Apple Documentation Used
- https://developer.apple.com/documentation/corebluetooth
- https://developer.apple.com/documentation/corebluetooth/cbcentralmanager
- https://developer.apple.com/documentation/corebluetooth/cbcentralmanager/1518986-scanforperipherals
- https://developer.apple.com/documentation/corebluetooth/cbcentralmanagerdelegate/1518819-centralmanagerdidupdatestate

## Notes
- BLE scanning fidelity is highest on physical hardware. Simulator behavior can be limited.
