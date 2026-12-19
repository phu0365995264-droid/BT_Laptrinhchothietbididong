import 'package:flutter/material.dart';

class TravelTabsPage extends StatelessWidget {
  const TravelTabsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: const [
          TabBar(
            tabs: [
              Tab(icon: Icon(Icons.directions_car), text: 'Xe hơi'),
              Tab(icon: Icon(Icons.train), text: 'Tàu hỏa'),
              Tab(icon: Icon(Icons.directions_bike), text: 'Xe đạp'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                Center(child: Icon(Icons.directions_car, size: 100)),
                Center(child: Icon(Icons.train, size: 100)),
                Center(child: Icon(Icons.directions_bike, size: 100)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}