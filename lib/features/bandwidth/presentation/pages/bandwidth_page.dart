import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:open_hotspot/core/utils/format_utils.dart';
import 'package:open_hotspot/features/bandwidth/presentation/bloc/bandwidth_bloc.dart';
import 'package:open_hotspot/shared/widgets/stat_card.dart';

class BandwidthPage extends StatelessWidget {
  const BandwidthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BandwidthBloc, BandwidthBlocState>(
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bandwidth Monitor',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: _buildChart(context, state),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildStatsRow(context, state),
            ],
          ),
        );
      },
    );
  }

  Widget _buildChart(BuildContext context, BandwidthBlocState state) {
    final colorScheme = Theme.of(context).colorScheme;
    final uploadSpots = <FlSpot>[];
    final downloadSpots = <FlSpot>[];

    for (var i = 0; i < state.history.length; i++) {
      final info = state.history[i];
      uploadSpots.add(FlSpot(i.toDouble(), info.uploadRate));
      downloadSpots.add(FlSpot(i.toDouble(), info.downloadRate));
    }

    double maxY = 1024;
    if (state.history.isNotEmpty) {
      final allRates = state.history
          .expand((info) => [info.uploadRate, info.downloadRate]);
      final peak = allRates.reduce(max);
      maxY = peak > 0 ? peak * 1.2 : 1024;
    }

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: 59,
        minY: 0,
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY / 4,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: colorScheme.outlineVariant.withAlpha(76),
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 15,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${value.toInt()}s',
                  style: TextStyle(
                    fontSize: 10,
                    color: colorScheme.onSurfaceVariant,
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 60,
              getTitlesWidget: (value, meta) {
                return Text(
                  formatBandwidth(value),
                  style: TextStyle(
                    fontSize: 10,
                    color: colorScheme.onSurfaceVariant,
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: uploadSpots.isEmpty ? [const FlSpot(0, 0)] : uploadSpots,
            isCurved: true,
            color: Colors.blue,
            barWidth: 2,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.blue.withAlpha(38),
            ),
          ),
          LineChartBarData(
            spots:
                downloadSpots.isEmpty ? [const FlSpot(0, 0)] : downloadSpots,
            isCurved: true,
            color: Colors.green,
            barWidth: 2,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.green.withAlpha(38),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final isUpload = spot.barIndex == 0;
                return LineTooltipItem(
                  '${isUpload ? "Up" : "Down"}: ${formatBandwidth(spot.y)}',
                  TextStyle(
                    color: isUpload ? Colors.blue : Colors.green,
                    fontSize: 12,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context, BandwidthBlocState state) {
    final info = state.currentInfo;

    return Row(
      children: [
        Expanded(
          child: StatCard(
            icon: Icons.upload,
            label: 'Current Upload',
            value: formatBandwidth(info?.uploadRate ?? 0),
          ),
        ),
        Expanded(
          child: StatCard(
            icon: Icons.download,
            label: 'Current Download',
            value: formatBandwidth(info?.downloadRate ?? 0),
          ),
        ),
        Expanded(
          child: StatCard(
            icon: Icons.arrow_upward,
            label: 'Peak Upload',
            value: formatBandwidth(state.peakUploadRate),
          ),
        ),
        Expanded(
          child: StatCard(
            icon: Icons.arrow_downward,
            label: 'Peak Download',
            value: formatBandwidth(state.peakDownloadRate),
          ),
        ),
        Expanded(
          child: StatCard(
            icon: Icons.cloud_upload,
            label: 'Total Uploaded',
            value: formatDataSize(info?.totalUpload ?? 0),
          ),
        ),
        Expanded(
          child: StatCard(
            icon: Icons.cloud_download,
            label: 'Total Downloaded',
            value: formatDataSize(info?.totalDownload ?? 0),
          ),
        ),
      ],
    );
  }
}
