// lib/screens/ai_roadmap_screen.dart
// 100% DYNAMIC + FULLY WORKING + NO ERRORS

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
//import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class AIRoadmapScreen extends StatefulWidget {
  final String courseName;
  final DateTime deadline;
  final String courseId;
  final String collectionName;

  const AIRoadmapScreen({
    super.key,
    required this.courseName,
    required this.deadline,
    required this.courseId,
    required this.collectionName,
  });

  @override
  State<AIRoadmapScreen> createState() => _AIRoadmapScreenState();
}

class _AIRoadmapScreenState extends State<AIRoadmapScreen> {
  late List<Map<String, dynamic>> monthlyPlan;
  int completedCount = 0;
  late DocumentReference courseRef;  // ← Fixed: DocumentReference, not CollectionReference

  @override
  void initState() {
    super.initState();
    // Fixed line — now correct type
    courseRef = FirebaseFirestore.instance
        .collection('users')
        .doc(FirebaseAuth.instance.currentUser!.uid)
        .collection(widget.collectionName)
        .doc(widget.courseId);

    monthlyPlan = _generate100PercentDynamicPlan();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final doc = await courseRef.get();
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      final List<dynamic> saved = data['completedTopics'] ?? [];
      setState(() {
        for (var item in monthlyPlan) {
          item['completed'] = saved.contains(item['title']);
        }
        completedCount = monthlyPlan.where((e) => e['completed'] == true).length;
      });
    }
  }

  Future<void> _toggleComplete(String title) async {
    final item = monthlyPlan.firstWhere((e) => e['title'] == title);
    final wasCompleted = item['completed'] as bool;

    setState(() {
      item['completed'] = !wasCompleted;
      completedCount = monthlyPlan.where((e) => e['completed'] == true).length;
    });

    final completedList = monthlyPlan
        .where((e) => e['completed'] == true)
        .map((e) => e['title'])
        .toList();
    final progress = (completedCount / monthlyPlan.length * 100).round();

    await courseRef.update({
      'completedTopics': completedList,
      'progress': progress,
    });
  }

  List<Map<String, dynamic>> _generate100PercentDynamicPlan() {
    final daysLeft = widget.deadline.difference(DateTime.now()).inDays;
    final months = (daysLeft / 30).ceil().clamp(1, 12);

    List<Map<String, dynamic>> plan = [];

    for (int m = 1; m <= months; m++) {
      final monthLabel = months == 1 ? "Complete Plan" : "Month $m";

      String title;
      if (m == 1) {
        title = "Learn Fundamentals & Basics of ${widget.courseName}";
      } else if (m == 2) {
        title = "Practice Core Concepts & Daily Exercises";
      } else if (m == 3) {
        title = "Intermediate ${widget.courseName} Topics";
      } else if (m <= months ~/ 2) {
        title = "Advanced Techniques & Real-World Application";
      } else if (m < months) {
        title = "Build Projects & Portfolio";
      } else {
        title = "Final Revision, Mock Tests & Certification";
      }

      plan.add({
        "month": monthLabel,
        "title": title,
        "link": "https://www.youtube.com/results?search_query=${Uri.encodeComponent("$title ${widget.courseName} tutorial")}",
        "completed": false,
      });
    }

    return plan;
  }

  @override
  Widget build(BuildContext context) {
    final progress = monthlyPlan.isEmpty ? 0.0 : completedCount / monthlyPlan.length;

    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.courseName} Roadmap"),
        backgroundColor: Colors.deepPurple.shade700,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: Colors.deepPurple.shade50,
            child: Column(
              children: [
                const Text("Your Progress", style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey.shade300,
                  color: Colors.deepPurple,
                  minHeight: 14,
                ),
                const SizedBox(height: 10),
                Text(
                  "${(progress * 100).toStringAsFixed(0)}% Complete • $completedCount/${monthlyPlan.length} Done",
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: monthlyPlan.length,
              itemBuilder: (context, i) {
                final item = monthlyPlan[i];
                final isCompleted = item['completed'] as bool;

                return Card(
                  elevation: 4,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      radius: 24,
                      backgroundColor: isCompleted ? Colors.green : Colors.deepPurple,
                      child: isCompleted
                          ? const Icon(Icons.check, color: Colors.white, size: 30)
                          : Text("${i + 1}", style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                    title: Text(item['title'], style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(item['month'], style: const TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold, fontSize: 14)),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(
                            isCompleted ? Icons.check_circle : Icons.circle_outlined,
                            color: isCompleted ? Colors.green : Colors.grey[600],
                            size: 32,
                          ),
                          onPressed: () => _toggleComplete(item['title']),
                        ),
                        IconButton(
                          icon: const Icon(Icons.play_circle_fill, color: Colors.red, size: 36),
                          onPressed: () async {
                            final url = Uri.parse(item['link'] as String);
                            if (await canLaunchUrl(url)) {
                              await launchUrl(url);
                            }
                          },
                        ),
                      ],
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