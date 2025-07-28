import 'package:flutter/material.dart';

class AppointmentCard extends StatelessWidget {
  final Appointment appointment;

  AppointmentCard({required this.appointment});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundImage: AssetImage(
                      'assets/images/${appointment.name.toLowerCase().replaceAll(" ", "_")}.jpg'),
                  radius: 30,
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appointment.name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text('${appointment.date} • ${appointment.time}'),
                    ],
                  ),
                ),
                Icon(Icons.circle, color: Colors.green, size: 12),
              ],
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.access_time, size: 16),
                    SizedBox(width: 4),
                    Text('${appointment.duration} Mins'),
                  ],
                ),
                Text(
                  'Estimated Cost \$${appointment.cost.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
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

class AppointmentsList extends StatelessWidget {
  final List<Appointment> appointments = [
    Appointment('Nischal Bhat', '24 May 2024', '02:00 - 04:30', 23, 45.00),
    Appointment('Ward Dupont', '24 May 2024', '02:00 - 04:30', 23, 45.00),
    Appointment('James Moore', '24 May 2024', '02:00 - 04:30', 23, 45.00),
    Appointment('Jonas Martens', '24 May 2024', '02:00 - 04:30', 23, 45.00),
    Appointment('Sophia Williams', '24 May 2024', '02:00 - 04:30', 23, 45.00),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: appointments.length,
      itemBuilder: (context, index) {
        return AppointmentCard(appointment: appointments[index]);
      },
    );
  }
}

class Appointment {
  final String name;
  final String date;
  final String time;
  final int duration;
  final double cost;

  Appointment(this.name, this.date, this.time, this.duration, this.cost);
}

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: AppointmentsPage(),
    );
  }
}

class AppointmentsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Icon(Icons.arrow_back),
        title: Text('Appointments'),
        backgroundColor: Colors.blue,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF00A8E8), Color(0xFF0072B1)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ),
      body: AppointmentsList(),
    );
  }
}
