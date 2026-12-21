class BleBroadcastModel {
  final int manufacturerId;
  final String deviceId;
  final String macAddress;
  final String payload;
  final String rawHex;
  final int rssi;
  final DateTime receivedAt;

  BleBroadcastModel({
    required this.manufacturerId,
    required this.deviceId,
    required this.macAddress,
    required this.payload,
    required this.rawHex,
    required this.rssi,
    required this.receivedAt,
  });
}
