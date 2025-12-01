// lib/screens/industry_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import  'ai_roadmap_screen.dart';

class IndustryScreen extends StatefulWidget {
  const IndustryScreen({super.key});

  @override
  State<IndustryScreen> createState() => _IndustryScreenState();
}

class _IndustryScreenState extends State<IndustryScreen> {
  final _courseController = TextEditingController();
  DateTime? _selectedDeadline;
  final userId = FirebaseAuth.instance.currentUser!.uid;

  CollectionReference get coursesRef => FirebaseFirestore.instance
      .collection('users')
      .doc(userId)
      .collection('industry_courses');

  @override
  void dispose() {
    _courseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Industry Jobs"),
        backgroundColor: Colors.deepPurple.shade700,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _buildAddCourseSection(),
          Expanded(child: _buildCoursesList()),
        ],
      ),
    );
  }

  Widget _buildAddCourseSection() => Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _courseController,
                  decoration: const InputDecoration(
                    labelText: "e.g. Frontend Developer, Flutter, Python",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.code),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _showCalendar,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(_selectedDeadline == null
                      ? "Pick Target Date"
                      : DateFormat('dd MMM yyyy').format(_selectedDeadline!)),
                  style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _addCourse,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    minimumSize: const Size.fromHeight(50),
                  ),
                  child: const Text("Add Course & Get AI Roadmap", style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _buildCoursesList() => StreamBuilder<QuerySnapshot>(
        stream: coursesRef.orderBy('deadline').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.rocket_launch, size: 80, color: Colors.deepPurple),
                  SizedBox(height: 16),
                  Text("Add your first skill!\nAI will create your full roadmap", textAlign: TextAlign.center, style: TextStyle(fontSize: 18)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final id = doc.id;
              final name = data['name'] ?? 'Course';
              final deadline = (data['deadline'] as Timestamp).toDate();
              final progress = (data['progress'] ?? 0).toDouble();

              return Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.deepPurple.shade100,
                    child: Text("${index + 1}"),
                  ),
                  title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Target: ${DateFormat('dd MMM yyyy').format(deadline)}"),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: progress / 100,
                        backgroundColor: Colors.grey.shade300,
                        color: Colors.deepPurple,
                      ),
                      Text("${progress.toStringAsFixed(0)}% Complete", style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_red_eye, color: Colors.blue, size: 28),
                        tooltip: "View AI Roadmap",
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AIRoadmapScreen(
                                courseName: name,
                                deadline: deadline,
                                courseId: id,
                                collectionName: 'industry_courses',
                              ),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_forever, color: Colors.red, size: 28),
                        tooltip: "Delete Course",
                        onPressed: () => _deleteCourse(id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );

  void _showCalendar() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 90)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(colorScheme: const ColorScheme.light(primary: Colors.deepPurple)),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDeadline = picked);
  }

  void _addCourse() async {
    if (_courseController.text.trim().isEmpty || _selectedDeadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill all fields")));
      return;
    }

    await coursesRef.add({
      'name': _courseController.text.trim(),
      'deadline': Timestamp.fromDate(_selectedDeadline!),
      'progress': 0,
      'isCompleted': false,
    });

    _courseController.clear();
    setState(() => _selectedDeadline = null);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Course added! Tap Eye to see AI roadmap")));
  }

  void _deleteCourse(String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Course?"),
        content: const Text("This action cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              coursesRef.doc(id).delete();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Course deleted")));
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}