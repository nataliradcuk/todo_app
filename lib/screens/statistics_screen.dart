import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = StorageService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatCard('Total Tasks Created', storage.getTotalTasks().toString(), Icons.task),
            const SizedBox(height: 16),
            _buildStatCard('Tasks Completed Today', storage.getCompletedToday().toString(), Icons.done_all),
            const SizedBox(height: 16),
            _buildStatCard('Current Streak (Days)', storage.getStreak().toString(), Icons.local_fire_department),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Card(
      child: ListTile(
        leading: Icon(icon, size: 32),
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}