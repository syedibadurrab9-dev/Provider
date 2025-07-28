import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:jothidam/app/config/images.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../../../dashboard/presentation/controllers/dashboard_controller.dart';
import '../../../../config/colorconstant.dart';

import '../../../dashboard/data/models/chart_models.dart';

class WalletHeader extends StatelessWidget {
  const WalletHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      id: 'walletHeader', // ID for updating the wallet header when necessary
      builder: (controller) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: const BoxDecoration(
              image: DecorationImage(
                  fit: BoxFit.fill, image: AssetImage(ImagesPng.appBarBg))),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(
                      height: 35,
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        buildDrawerIcon(),
                        Container(
                          height: 45,
                          margin: EdgeInsets.only(
                              left: MediaQuery.of(context).size.width * 0.15),
                          child: Image.asset(
                            'assets/wallet/wallet_header_image.png',
                            fit: BoxFit.cover,
                            height: 45,
                          ),
                        ),
                        // const Spacer(),
                        // IconButton(
                        //   icon: const Icon(Icons.logout),
                        //   onPressed: () =>
                        //       controller.showLogoutConfirmationDialog(context),
                        // ),
                      ],
                    ),
                    // const SizedBox(height: 10),
                    // Text(
                    //   AppLocalizations.of(context)!.myWallet,
                    //   style: const TextStyle(
                    //     color: Colors.white,
                    //     fontSize: 24,
                    //     fontWeight: FontWeight.bold,
                    //   ),
                    // ),
                    const SizedBox(height: 25),
                    const Center(
                        child: Text("CAD 4500.98",
                            style: TextStyle(
                                fontFamily: 'Montserrat',
                                fontWeight: FontWeight.w600,
                                color: AppColors.kWhite,
                                fontSize: 24))),
                    const SizedBox(height: 10),
                    const Center(
                      child: Text(
                        "↑ 2.3%",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 110,
                width: double.infinity,
                child: SfCartesianChart(
                  plotAreaBorderWidth: 0,
                  primaryXAxis: const NumericAxis(isVisible: false),
                  primaryYAxis: const NumericAxis(isVisible: false),
                  trackballBehavior: TrackballBehavior(
                    enable: true,
                    activationMode: ActivationMode.singleTap,
                    lineColor: Colors.white,
                    lineWidth: 2,
                    lineDashArray: const [5, 3],
                    // Dotted trackball line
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
                          .map(
                              (e) => ChartData(x: e.key.toDouble(), y: e.value))
                          .toList(),
                      xValueMapper: (ChartData data, _) => data.x,
                      yValueMapper: (ChartData data, _) => data.y,
                      color: Colors.white,
                      width: 2,
                      markerSettings: const MarkerSettings(
                        isVisible: false,
                      ),
                      dataLabelSettings:
                          const DataLabelSettings(isVisible: false),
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

Widget buildDrawerIcon() {
  return GestureDetector(
    onTap: () {
      Get.back();
    },
    child: Container(
      decoration: const BoxDecoration(shape: BoxShape.circle),
      height: 40,
      width: 40,
      child: SvgPicture.asset(
        ImagesSvg.backArrow,
        color: Colors.white,
        fit: BoxFit.cover,
      ),
    ),
  );
}
