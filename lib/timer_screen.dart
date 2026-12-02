import 'package:flutter/material.dart';

import 'task.dart';

class TimerScreen extends StatelessWidget {
  final Task task;
  final ValueNotifier<int> timerUpdates;

  const TimerScreen({
    super.key,
    required this.task,
    required this.timerUpdates,
  });
  String formatTime(int totalSeconds) {
    int hours = totalSeconds ~/ 3600;
    int minutes = (totalSeconds % 3600) ~/ 60;
    int seconds = totalSeconds % 60;

    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF201637),

      appBar: AppBar(
        title: Text(task.title),
        backgroundColor: const Color(0xFF201637),
        foregroundColor: Colors.white,
      ),

      body: Center(
        child: ValueListenableBuilder<int>(
          valueListenable: timerUpdates,
          builder: (context, value, child) {
            return Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 280,
                  height: 280,
                  child: CircularProgressIndicator(
                    value: task.initialSeconds > 0
                        ? task.remainingSeconds / task.initialSeconds
                        : 0.0,
                    strokeWidth: 10,
                    strokeCap: StrokeCap.round,
                    backgroundColor: const Color(0xFF413354),
                    color: const Color(0xFFBD9AFF),
                  ),
                ),
                Text(
                  formatTime(task.remainingSeconds),
                  style: const TextStyle(fontSize: 48, color: Colors.white),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
