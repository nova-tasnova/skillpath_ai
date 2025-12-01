// lib/screens/govt_job_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'ai_roadmap_screen.dart';

class GovtJobScreen extends StatefulWidget {
  const GovtJobScreen({super.key});
  @override State<GovtJobScreen> createState() => _GovtJobScreenState();
}

class _GovtJobScreenState extends State<GovtJobScreen> {
  final _courseController = TextEditingController();
  DateTime? _selectedDeadline;
  final userId = FirebaseAuth.instance.currentUser!.uid;

  CollectionReference get coursesRef => FirebaseFirestore.instance
      .collection('users')
      .doc(userId)
      .collection('govt_job_courses');

  @override void dispose() { _courseController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Government Jobs"), backgroundColor: Colors.deepPurple.shade700, foregroundColor: Colors.white),
      body: Column(children: [_buildAddCourseSection(), Expanded(child: _buildCoursesList())]),
    );
  }

  Widget _buildAddCourseSection() => Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              TextField(controller: _courseController, decoration: const InputDecoration(labelText: "e.g. UPSC CSE, SSC CGL, Banking", border: OutlineInputBorder(), prefixIcon: Icon(Icons.account_balance))),
              const SizedBox(height: 12),
              ElevatedButton.icon(onPressed: _showCalendar, icon: const Icon(Icons.calendar_today), label: Text(_selectedDeadline == null ? "Pick Exam Date" : DateFormat('dd MMM yyyy').format(_selectedDeadline!)), style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50))),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _addCourse, style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, minimumSize: const Size.fromHeight(50)), child: const Text("Add Exam & Get AI Plan")),
            ]),
          ),
        ),
      );

  Widget _buildCoursesList() => StreamBuilder<QuerySnapshot>(
        stream: coursesRef.orderBy('deadline').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) return const Center(child: Text("No exams added yet.\nStart your journey!", textAlign: TextAlign.center, style: TextStyle(fontSize: 18)));

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final data = docs[i].data() as Map<String, dynamic>;
              final id = docs[i].id;
              final name = data['name'];
              final deadline = (data['deadline'] as Timestamp).toDate();
              final progress = (data['progress'] ?? 0).toDouble();

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: Colors.deepPurple.shade100, child: Text("${i + 1}")),
                  title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text("Exam Date: ${DateFormat('ddc MMM yyyy').format(deadline)}"),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: progress / 100),
                    Text("${progress.toStringAsFixed(0)}% Complete", style: const TextStyle(fontSize: 12)),
                  ]),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(icon: const Icon(Icons.remove_red_eye, color: Colors.blue), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AIRoadmapScreen(courseName: name, deadline: deadline, courseId: id, collectionName: 'govt_job_courses')))),
                    IconButton(icon: const Icon(Icons.delete_forever, color: Colors.red), onPressed: () => coursesRef.doc(id).delete().then((_) => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Deleted"))))),
                  ]),
                ),
              );
            },
          );
        },
      );

  void _showCalendar() async {
    final picked = await showDatePicker(context: context, initialDate: DateTime.now().add(const Duration(days: 365)), firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 1000)), builder: (c, child) => Theme(data: Theme.of(c).copyWith(colorScheme: const ColorScheme.light(primary: Colors.deepPurple)), child: child!));
    if (picked != null) setState(() => _selectedDeadline = picked);
  }

  void _addCourse() async {
    if (_courseController.text.trim().isEmpty || _selectedDeadline == null) return;
    await coursesRef.add({'name': _courseController.text.trim(), 'deadline': Timestamp.fromDate(_selectedDeadline!), 'progress': 0, 'isCompleted': false});
    _courseController.clear(); setState(() => _selectedDeadline = null);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Exam added! Tap Eye for AI study plan")));
  }
}