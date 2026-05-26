/// Connection configuration for the Broadlink RM4 Mini.
class DeviceConfig {
  const DeviceConfig({required this.broadlinkIp});

  final String broadlinkIp;

  static const defaultIp = '192.168.1.100';

  DeviceConfig copyWith({String? broadlinkIp}) =>
      DeviceConfig(broadlinkIp: broadlinkIp ?? this.broadlinkIp);
}
