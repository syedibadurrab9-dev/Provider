import 'package:get/get.dart';

class CallHistoryController extends GetxController {
  var searchQuery = '';

  // Sample data, you can replace this with your actual call history data.
  final List<String> callHistory = [
    'John Doe',
    'Jane Smith',
    'Michael Johnson',
    'Emily Davis',
    'Chris Brown',
    'David Wilson',
    'Sophia Lee',
    'Emma Taylor',
    'Liam Miller',
    'Olivia Harris'
  ];

  List<String> get filteredHistory {
    if (searchQuery.isEmpty) {
      return callHistory;
    } else {
      return callHistory
          .where((item) => item.toLowerCase().contains(searchQuery.toLowerCase()))
          .toList();
    }
  }

  void updateSearchQuery(String query) {
    searchQuery = query;
    update(); // This will trigger a UI update in GetBuilder
  }
}
