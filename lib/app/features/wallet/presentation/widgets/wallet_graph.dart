import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/features/meetings/presentation/controllers/my_meetings_controller.dart';

import 'package:jothidam/app/features/meetings/presentation/screens/meetings_screen.dart';

import 'package:syncfusion_flutter_charts/charts.dart';

import '../../../dashboard/presentation/controllers/dashboard_controller.dart';
import '../../../../config/colorconstant.dart';
import '../../../../config/dimensions.dart';

class WalletGraph extends StatelessWidget {
  const WalletGraph({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      id: 'walletGraph', // The ID for the wallet graph updates
      builder: (controller) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 2,
                blurRadius: 10,
                offset: const Offset(0, 3), // changes position of shadow
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "CAD 4500.98",
                          style: TextStyle(
                              fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'totalBalance'.tr,
                          softWrap: true,
                          style: const TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.withOpacity(0.5)),
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: controller.selectedPeriod,
                        icon: const Icon(Icons.keyboard_arrow_down),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            controller.onPeriodChange(newValue);
                            controller.updateStatistics();
                          }
                        },
                        items: <String>['Last 7 days', 'Last 30 days']
                            .map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 200,
                child: SfCartesianChart(
                  primaryXAxis: const CategoryAxis(
                    edgeLabelPlacement: EdgeLabelPlacement.shift,
                  ),
                  primaryYAxis: NumericAxis(
                    minimum: controller.minEarning,
                    maximum: controller.maxEarning,
                    interval:
                        (controller.maxEarning - controller.minEarning) / 2,
                    labelFormat: '{value}',
                    majorTickLines: const MajorTickLines(size: 0),
                    minorTickLines: const MinorTickLines(size: 0),
                  ),
                  tooltipBehavior: TooltipBehavior(
                      enable: true, activationMode: ActivationMode.singleTap),
                  series: <CartesianSeries>[
                    ColumnSeries<MapEntry<int, double>, String>(
                      gradient: const LinearGradient(
                          colors: AppColors.kGraphGradient),
                      dataSource: List<MapEntry<int, double>>.generate(
                        controller.selectedPeriod == 'Last 7 days' ? 7 : 30,
                        (index) => MapEntry(
                            index,
                            controller
                                .earnings[index % controller.earnings.length]),
                      ),
                      xValueMapper: (MapEntry<int, double> sales, _) =>
                          'Day ${sales.key + 1}',
                      yValueMapper: (MapEntry<int, double> sales, _) =>
                          sales.value,
                      color: Colors.grey.withOpacity(0.3),
                      onPointTap: (args) {
                        controller.onBarSelected(args.pointIndex);
                      },
                    ),
                    SplineSeries<MapEntry<int, double>, String>(
                      dataSource: List<MapEntry<int, double>>.generate(
                        controller.selectedPeriod == 'Last 7 days' ? 7 : 30,
                        (index) => MapEntry(
                            index,
                            controller
                                .earnings[index % controller.earnings.length]),
                      ),
                      xValueMapper: (MapEntry<int, double> sales, _) =>
                          'Day ${sales.key + 1}',
                      yValueMapper: (MapEntry<int, double> sales, _) =>
                          sales.value,
                      color: Colors.blue,
                      markerSettings: MarkerSettings(
                        isVisible: controller.selectedBarIndex !=
                            null, // Only show marker when a bar is selected
                        width: 6,
                        height: 6,
                      ),
                    )
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class InfoSection extends StatelessWidget {
  const InfoSection({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MyMeetingsController>();
    return Container(
      color: AppColors.kOffWhite,
      padding:
          const EdgeInsets.symmetric(horizontal: Dimensions.PADDING_SIZE_16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            // Distribute space evenly between the first two tiles
            children: [
              Expanded(
                flex: 1,
                child: InfoTile(
                  title: 'CAD 4500.98',
                  subtitle: 'totalTransactions'.tr,
                ),
              ),
              const SizedBox(width: 16), // Spacing between the first two tiles
              Expanded(
                flex: 1,
                child: InfoTile(
                  title: 'CAD 4500.98',
                  subtitle: 'pendingDues'.tr,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16), // Vertical spacing before the third tile
          GestureDetector(
            onTap: () {
              Get.to(() => const MeetingsScreen());
            },
            child: Obx(
              () => InfoTile(
                title: controller.gotMeetings.length.toString(),
                subtitle: 'meetings'.tr,
                fullWidth:
                    true, // New property to handle full width for the last tile
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class InfoTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool fullWidth; // Indicates if the tile should span full width

  const InfoTile({
    super.key,
    required this.title,
    required this.subtitle,
    this.fullWidth = false, // Default to false for optional use
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: fullWidth ? double.infinity : null,
      // Full width if specified, otherwise auto
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 0,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}
