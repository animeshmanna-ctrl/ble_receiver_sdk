import 'dart:convert';

import '../models/ble_broadcast_model.dart';

class BleDataProcessor {
  static const int manufacturerId = 0x0059;

  static BleBroadcastModel? process({
    required int id,
    required List<int> bytes,
    required int rssi,
    String macAddress = 'UNKNOWN',
    String fallbackDeviceId = 'UNKNOWN',
    bool filterManufacturerId = false,
  }) {
    if (filterManufacturerId && id != manufacturerId) {
      return null;
    }

    final rawHex = bytes
        .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
        .join(' ');

    final decoded = utf8.decode(bytes, allowMalformed: true);
    final parts = decoded.split(':');

    final validDeviceId =
        parts.isNotEmpty && RegExp(r'^TRAX[A-Z0-9]+$').hasMatch(parts.first);

    return BleBroadcastModel(
      manufacturerId: id,
      deviceId: validDeviceId ? parts.first : fallbackDeviceId,
      macAddress: macAddress,
      payload: validDeviceId ? parts.skip(1).join(':') : decoded,
      rawHex: rawHex,
      rssi: rssi,
      receivedAt: DateTime.now(),
    );
  }
}
