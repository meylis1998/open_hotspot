import 'package:equatable/equatable.dart';

class ConnectedClient extends Equatable {
  final String macAddress;
  final String ipAddress;
  final String hostname;

  const ConnectedClient({
    required this.macAddress,
    required this.ipAddress,
    required this.hostname,
  });

  factory ConnectedClient.fromMap(Map<String, dynamic> map) {
    return ConnectedClient(
      macAddress: map['macAddress'] as String? ?? '',
      ipAddress: map['ipAddress'] as String? ?? '',
      hostname: map['hostname'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'macAddress': macAddress,
      'ipAddress': ipAddress,
      'hostname': hostname,
    };
  }

  @override
  List<Object?> get props => [macAddress, ipAddress, hostname];
}
