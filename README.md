# ble_receiver_sdk

Connectionless BLE broadcast receiver SDK for Flutter using `flutter_blue_plus`.

## Usage

```dart
import 'package:ble_receiver_sdk/ble_receiver_sdk.dart';

final receiver = BleReceiverService();
await receiver.startScanning((BleBroadcastModel data) {
  print('MAC: ${data.macAddress}, Payload: ${data.payload}');
});
```
