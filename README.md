# ble_receiver_sdk

Connectionless BLE broadcast receiver SDK for Flutter using `flutter_blue_plus`.

## Usage

```dart
import 'package:ble_receiver_sdk/ble_receiver_sdk.dart';

final receiver = BleReceiverService();

await receiver.startScanning(
  (BleBroadcastModel data) {
    print('MAC: ${data.macAddress}');
    print('Device ID: ${data.deviceId}');
    print('Payload: ${data.payload}');
    print('Raw HEX: ${data.rawHex}');
    print('Manufacturer ID: 0x${data.manufacturerId.toRadixString(16).padLeft(4, '0').toUpperCase()}');
    print('RSSI: ${data.rssi} dBm');
  },
  filterManufacturerId: true, // set false to receive all nearby manufacturer broadcasts
);
```

## Example Payloads

1. **Structured payload (`TRAX001:HELLO`)** with Manufacturer ID `0x0059`:
   - `data.deviceId` → `"TRAX001"`
   - `data.payload` → `"HELLO"`
   - `data.rawHex` → `"54 52 41 58 30 30 31 3A 48 45 4C 4C 4F"`

2. **Plain-text payload (`Hi`)** with Manufacturer ID `0x0059`:
   - `data.deviceId` → `data.macAddress` (e.g. `"AA:BB:CC:DD:EE:FF"`)
   - `data.payload` → `"Hi"`
   - `data.rawHex` → `"48 69"`
