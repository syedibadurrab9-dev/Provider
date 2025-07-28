import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../../../controllers/dashboard_controller.dart';
import '../../../utilities/colorconstant.dart';
import '../../../utilities/dimensions.dart';
import '../../../utilities/fontsizes.dart';
import 'chart_models.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class WalletHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      id: 'walletHeader', // ID for updating the wallet header when necessary
      builder: (controller) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: AppColors.kAppGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.menu, color: Colors.white),
                          onPressed: controller.toggleDrawer, // Drawer toggle method
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.logout),
                          onPressed: () => controller.showLogoutConfirmationDialog(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      AppLocalizations.of(context)!.myWallet,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text("CAD 4500.98", style: FontSize.txt32_400),
                    const SizedBox(height: 5),
                    const Text(
                      "↑ 2.3%",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 130,
                width: double.infinity,
                padding: const EdgeInsets.only(bottom: Dimensions.PADDING_SIZE_16),
                child: SfCartesianChart(
                  plotAreaBorderWidth: 0,
                  primaryXAxis: const NumericAxis(isVisible: false),
                  primaryYAxis: const NumericAxis(isVisible: false),
                  trackballBehavior: TrackballBehavior(
                    enable: true,
                    activationMode: ActivationMode.singleTap,
                    lineColor: Colors.white,
                    lineWidth: 2,
                    lineDashArray: [5, 3], // Dotted trackball line
                    tooltipSettings: const InteractiveTooltip(
                      enable: true,
                      textStyle: TextStyle(color: Colors.white),
                    ),
                    markerSettings: const TrackballMarkerSettings(
                      markerVisibility: TrackballVisibilityMode.visible,
                      borderWidth: 2,
                      borderColor: Colors.white,
                    ),
                  ),
                  series: <CartesianSeries>[
                    SplineSeries<ChartData, double>(
                      dataSource: controller.percentages
                          .asMap()
                          .entries
                          .map((e) => ChartData(x: e.key.toDouble(), y: e.value))
                          .toList(),
                      xValueMapper: (ChartData data, _) => data.x,
                      yValueMapper: (ChartData data, _) => data.y,
                      color: Colors.white,
                      width: 2,
                      markerSettings: const MarkerSettings(
                        isVisible: false,
                      ),
                      dataLabelSettings: const DataLabelSettings(isVisible: false),
                    ),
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
