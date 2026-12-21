import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../models/ble_broadcast_model.dart';
import 'ble_data_processor.dart';
import 'ble_permission_service.dart';

class BleReceiverService {
  StreamSubscription<List<ScanResult>>? _subscription;

  bool get isListening => _subscription != null;

  Future<void> startScanning(
    Function(BleBroadcastModel) onDataReceived, {
    bool filterManufacturerId = false,
  }) async {
    if (_subscription != null) return;

    final granted = await BlePermissionService.requestPermissions();

    if (!granted) {
      throw Exception('Bluetooth permission denied');
    }

    if (!await FlutterBluePlus.isSupported) {
      throw Exception('BLE not supported');
    }

    final state = await FlutterBluePlus.adapterState.first;

    if (state != BluetoothAdapterState.on) {
      throw Exception('Bluetooth is OFF');
    }

    _subscription = FlutterBluePlus.onScanResults.listen(
      (results) {
        for (final result in results) {
          final manufacturerData = result.advertisementData.manufacturerData;

          debugPrint('Scan result: ${result.device.remoteId}');
          debugPrint('RSSI: ${result.rssi}');
          debugPrint('Manufacturer: $manufacturerData');

          if (manufacturerData.isEmpty) continue;

          for (final entry in manufacturerData.entries) {
            final model = BleDataProcessor.process(
              id: entry.key,
              bytes: entry.value,
              rssi: result.rssi,
              macAddress: result.device.remoteId.str,
              fallbackDeviceId: result.device.remoteId.str,
              filterManufacturerId: filterManufacturerId,
            );

            if (model != null) {
              debugPrint('RECEIVED DEVICE: ${model.deviceId}');
              debugPrint('RECEIVED PAYLOAD: ${model.payload}');

              onDataReceived(model);
            }
          }
        }
      },
      onError: (error) {
        debugPrint('BLE scan error: $error');
      },
    );

    FlutterBluePlus.cancelWhenScanComplete(_subscription!);

    try {
      await FlutterBluePlus.startScan(
        androidScanMode: AndroidScanMode.lowLatency,
      );

      debugPrint('BLE RECEIVER STARTED');
    } catch (e) {
      await _subscription?.cancel();
      _subscription = null;
      rethrow;
    }
  }

  Future<void> stopScanning() async {
    await FlutterBluePlus.stopScan();
    await _subscription?.cancel();
    _subscription = null;
  }

  Future<void> dispose() async {
    await stopScanning();
  }
}
