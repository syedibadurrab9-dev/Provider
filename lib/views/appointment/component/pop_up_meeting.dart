import 'package:flutter/material.dart';
import 'package:jothidam/utilities/customWidgets/customButtonGradient.dart';
import 'package:jothidam/utilities/images.dart';

class MeetingDetailsPopup extends StatefulWidget {
  @override
  _MeetingDetailsPopupState createState() => _MeetingDetailsPopupState();
}

class _MeetingDetailsPopupState extends State<MeetingDetailsPopup> {
  String notifyBefore = "20 mins"; // Default notify time
  TimeOfDay? proposedTime;

  void _selectNotifyBefore() async {
    // Show a dropdown or dialog to select time options
    final options = ['10 mins', '20 mins', '30 mins'];
    String? selected = await showDialog(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: Text("Select Notify Time"),
          children: options.map((option) {
            return SimpleDialogOption(
              onPressed: () => Navigator.pop(context, option),
              child: Text(option),
            );
          }).toList(),
        );
      },
    );
    if (selected != null) {
      setState(() {
        notifyBefore = selected;
      });
      // Add logic here to schedule notification
    }
  }

  void _proposeNewTime() async {
    // Show time picker
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        proposedTime = picked;
      });
      // Handle proposed time, e.g., save to backend or state
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
      ),
      insetPadding: EdgeInsets.all(16.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Meeting Details',
                  style: TextStyle(
                    fontSize: 20.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
            SizedBox(height: 10),
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage: AssetImage(ImagesPng.profilePlaceholder),
                ),
                SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Vibhore Shah',
                      style: TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: 16),
                        SizedBox(width: 5),
                        Text('20 July 2024'),
                        SizedBox(width: 10),
                        Icon(Icons.access_time, size: 16),
                        SizedBox(width: 5),
                        Text('09:00 AM - 10:00 AM'),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 20),
            Row(
              children: [
                Icon(Icons.notifications, size: 30, color: Colors.blue),
                SizedBox(width: 10),
                Text(
                  'Notify before',
                  style: TextStyle(fontSize: 16.0),
                ),
                Spacer(),
                GestureDetector(
                  onTap: _selectNotifyBefore,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      notifyBefore,
                      style: TextStyle(
                        fontSize: 14.0,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: CustomButtonGradient(onTap: () {}, text: 'Accept')),
                SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _proposeNewTime,
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 14.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                      side: BorderSide(color: Colors.blue),
                    ),
                    child: Text(
                      'Propose new time',
                      style: TextStyle(color: Colors.blue),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
