import 'package:equatable/equatable.dart';

class BandwidthInfo extends Equatable {
  final double uploadRate;
  final double downloadRate;
  final int totalUpload;
  final int totalDownload;

  const BandwidthInfo({
    required this.uploadRate,
    required this.downloadRate,
    required this.totalUpload,
    required this.totalDownload,
  });

  factory BandwidthInfo.fromMap(Map<String, dynamic> map) {
    return BandwidthInfo(
      uploadRate: (map['uploadRate'] as num?)?.toDouble() ?? 0.0,
      downloadRate: (map['downloadRate'] as num?)?.toDouble() ?? 0.0,
      totalUpload: map['totalUpload'] as int? ?? 0,
      totalDownload: map['totalDownload'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uploadRate': uploadRate,
      'downloadRate': downloadRate,
      'totalUpload': totalUpload,
      'totalDownload': totalDownload,
    };
  }

  @override
  List<Object?> get props => [uploadRate, downloadRate, totalUpload, totalDownload];
}
