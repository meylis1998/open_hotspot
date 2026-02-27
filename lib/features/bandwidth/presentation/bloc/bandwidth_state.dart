import 'package:equatable/equatable.dart';
import 'package:hotspot_platform/hotspot_platform.dart';

class BandwidthBlocState extends Equatable {
  final bool isMonitoring;
  final BandwidthInfo? currentInfo;
  final double peakUploadRate;
  final double peakDownloadRate;
  final List<BandwidthInfo> history;

  const BandwidthBlocState({
    this.isMonitoring = false,
    this.currentInfo,
    this.peakUploadRate = 0,
    this.peakDownloadRate = 0,
    this.history = const [],
  });

  BandwidthBlocState copyWith({
    bool? isMonitoring,
    BandwidthInfo? currentInfo,
    double? peakUploadRate,
    double? peakDownloadRate,
    List<BandwidthInfo>? history,
  }) {
    return BandwidthBlocState(
      isMonitoring: isMonitoring ?? this.isMonitoring,
      currentInfo: currentInfo ?? this.currentInfo,
      peakUploadRate: peakUploadRate ?? this.peakUploadRate,
      peakDownloadRate: peakDownloadRate ?? this.peakDownloadRate,
      history: history ?? this.history,
    );
  }

  @override
  List<Object?> get props => [
        isMonitoring,
        currentInfo,
        peakUploadRate,
        peakDownloadRate,
        history,
      ];
}
