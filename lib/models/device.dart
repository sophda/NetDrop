class Device {
  final String name;
  final String ipAddress;
  final int port;
  final DateTime lastSeen;

  Device({
    required this.name,
    required this.ipAddress,
    required this.port,
    required this.lastSeen,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Device &&
          runtimeType == other.runtimeType &&
          ipAddress == other.ipAddress &&
          port == other.port;

  @override
  int get hashCode => ipAddress.hashCode ^ port.hashCode;
}
