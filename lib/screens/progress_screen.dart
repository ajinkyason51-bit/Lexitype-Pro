import 'package:flutter/material.dart';

import '../models/progress_model.dart';
import '../services/progress_service.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  List<ProgressModel> results = [];

  @override
  void initState() {
    super.initState();

    load();
  }

  Future<void> load() async {
    results = await ProgressService.getResults();

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Daily Improvement")),

      body: ListView.builder(
        itemCount: results.length,

        itemBuilder: (context, index) {
          final item = results[index];

          return Card(
            child: ListTile(
              title: Text("Net WPM: ${item.netWpm.toStringAsFixed(1)}"),

              subtitle: Text("Accuracy: ${item.accuracy.toStringAsFixed(1)}%"),

              trailing: Text(item.date),
            ),
          );
        },
      ),
    );
  }
}
