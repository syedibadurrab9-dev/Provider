import 'package:flutter/material.dart';

class FavoriteAstrologersPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            // Handle back action
          },
        ),
        title: Text('Favorite Astrologers'),
        actions: [
          CircleAvatar(
            backgroundColor: Colors.blueAccent,
            child: Icon(Icons.filter_list),
          ),
        ],
        backgroundColor: Colors.blue,
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30.0),
                  borderSide: BorderSide.none,
                ),
                fillColor: Colors.grey[200],
                filled: true,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: 5, // The number of astrologers
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundImage:
                                AssetImage('assets/astrologer.jpg'), // replace with actual image
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'Nischal Bhat',
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    SizedBox(width: 5),
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.amber,
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: Text(
                                        'VIP',
                                        style: TextStyle(fontSize: 10),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  'Vedic, Nadi, Numerology',
                                  style: TextStyle(color: Colors.grey),
                                ),
                                Row(
                                  children: [
                                    Icon(Icons.star, size: 16, color: Colors.yellow),
                                    Text('4.9 (23.6k)', style: TextStyle(color: Colors.grey)),
                                    SizedBox(width: 5),
                                    Text('Tamil, English • Exp.: 5 years+',
                                        style: TextStyle(color: Colors.grey)),
                                  ],
                                ),
                                Text(
                                  'CAD 1.8/min',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: Icon(Icons.calendar_today),
                                      onPressed: () {
                                        // Handle calendar action
                                      },
                                    ),
                                    IconButton(
                                      icon: Icon(Icons.phone),
                                      onPressed: () {
                                        // Handle phone action
                                      },
                                    ),
                                    IconButton(
                                      icon: Icon(Icons.message),
                                      onPressed: () {
                                        // Handle message action
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.favorite_border),
                            onPressed: () {
                              // Handle favorite action
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
