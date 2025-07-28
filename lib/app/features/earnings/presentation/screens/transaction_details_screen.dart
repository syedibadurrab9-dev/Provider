import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TransactionDetailsScreen extends StatelessWidget {
  const TransactionDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        // Match the gradient color
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Get.back();
          },
        ),
        title: const Text('Transaction Details'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Client Info Card
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                child: const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundImage: AssetImage(
                            'path_to_image'), // Use NetworkImage if online
                      ),
                      SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Vibhore Shah',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                          SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(Icons.calendar_today, size: 16),
                              SizedBox(width: 4),
                              Text('20 July 2024'),
                            ],
                          ),
                          SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.timer, size: 16),
                              SizedBox(width: 4),
                              Text('20min 56sec'),
                            ],
                          ),
                        ],
                      ),
                      Spacer(),
                      Text('CAD 356.9',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blueAccent)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Earnings Card
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                child: const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Icon(Icons.monetization_on,
                          size: 30, color: Colors.green),
                      SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          'You earned CAD 356.9 for this service. Great Job, Shreepad Bhat.',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Client Review Section
              const Text('Client Review',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Amazing service',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          for (int i = 0; i < 5; i++)
                            const Icon(Icons.star,
                                color: Colors.amber, size: 20)
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                          "I'm blown away by Shreepad Bhat's accuracy and insight! ..."),
                      const SizedBox(height: 16),
                      const Text('Review breakdown',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      // Ratings Breakdown
                      _buildRatingRow('Communication Level', 5),
                      _buildRatingRow('Quality of service', 5),
                      _buildRatingRow('Value of service', 5),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Client Documents
              const Text('Client Documents',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              _buildDocumentCard('Vibhore\'s Kundali', '234.5 mb'),
              _buildDocumentCard('Vibhore\'s Chart', '234.5 mb'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRatingRow(String title, int rating) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title),
        Row(
          children: [
            for (int i = 0; i < rating; i++)
              const Icon(Icons.star, color: Colors.amber, size: 20)
          ],
        ),
      ],
    );
  }

  Widget _buildDocumentCard(String title, String size) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            const Icon(Icons.picture_as_pdf, size: 30, color: Colors.red),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 16),
              ),
            ),
            Text(size),
            const SizedBox(width: 16),
            const Icon(Icons.download, size: 30, color: Colors.blue),
          ],
        ),
      ),
    );
  }
}
