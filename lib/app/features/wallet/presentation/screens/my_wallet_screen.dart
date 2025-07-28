import 'package:flutter/material.dart';
import 'package:jothidam/app/config/colorconstant.dart';
import 'package:jothidam/app/config/dimensions.dart';

import '../widgets/wallet_header.dart';
import '../widgets/wallet_graph.dart';

class MyWalletScreen extends StatelessWidget {
  const MyWalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize:
            Size(double.infinity, MediaQuery.of(context).size.height * 0.4),
        child: const WalletHeader(),
      ),
      body: SingleChildScrollView(
        child: Container(
          color: AppColors.kWhite,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                color: AppColors.kWhite,
                child: const WalletGraph(),
              ),
              const Padding(
                  padding: EdgeInsets.symmetric(
                      vertical: Dimensions.PADDING_SIZE_16)),
              const InfoSection(),
              const Padding(
                  padding: EdgeInsets.symmetric(
                      vertical: Dimensions.PADDING_SIZE_16)),
            ],
          ),
        ),
      ),
    );
  }
}
