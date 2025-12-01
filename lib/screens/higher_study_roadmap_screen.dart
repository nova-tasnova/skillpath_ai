// lib/screens/higher_study_roadmap_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class HigherStudyRoadmapScreen extends StatelessWidget {
  const HigherStudyRoadmapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final stream = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('higher_study_courses')
        .orderBy('deadline')
        .snapshots();

    return Scaffold(
      appBar: AppBar(title: const Text("Higher Studies Roadmap")),
      body: StreamBuilder<QuerySnapshot>(
        stream: stream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) return const Center(child: Text("No exams added yet"));

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (ctx, i) {
              final data = docs[i].data() as Map<String, dynamic>;
              final bool completed = data['isCompleted'] ?? false;
              final date = (data['deadline'] as Timestamp).toDate();

              return Row(
                children: [
                  Column(children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: completed ? Colors.green : Colors.deepPurple,
                      child: completed
                          ? const Icon(Icons.check, color: Colors.white)
                          : Text("${i + 1}", style: const TextStyle(color: Colors.white)),
                    ),
                    if (i < docs.length - 1) Container(width: 2, height: 80, color: Colors.deepPurple.shade200),
                  ]),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Card(
                      color: completed ? Colors.green.shade50 : Colors.deepPurple.shade50,
                      child: ListTile(
                        title: Text(data['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text("Deadline: ${DateFormat('dd MMM yyyy').format(date)}"),
                        trailing: Icon(completed ? Icons.check_circle : Icons.pending,
                            color: completed ? Colors.green : Colors.orange),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}