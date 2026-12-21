import 'package:flutter/material.dart';
import '../api_service.dart';

class FactScreen extends StatefulWidget {
  const FactScreen({super.key});

  @override
  State<FactScreen> createState() => _FactScreenState();
}

class _FactScreenState extends State<FactScreen> {
  late Future<String?> _future;

  @override
  void initState() {
    super.initState();
    _future = getRandomFact();
  }

  // Nút Refresh: gọi lại API và vẽ lại
  void _refresh() {
    setState(() {
      _future = getRandomFact();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cat Fact')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FutureBuilder<String?>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const CircularProgressIndicator();
              }
              if (snapshot.hasError) {
                return Text(
                  errorMessage(snapshot.error!),
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                  textAlign: TextAlign.center,
                );
              }
              if (snapshot.hasData) {
                return Text(
                  snapshot.data!,
                  style: const TextStyle(fontSize: 18),
                  textAlign: TextAlign.center,
                );
              }
              return const Text('Không có dữ liệu');
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _refresh,
        icon: const Icon(Icons.refresh),
        label: const Text('Refresh'),
      ),
    );
  }
}