// lib/screens/dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_screen.dart';

import 'industry_screen.dart';
import 'higher_study_screen.dart';
import 'govt_job_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    final String userName = user.displayName?.trim().isNotEmpty == true
        ? user.displayName!
        : "Learner";

    return Scaffold(
      appBar: AppBar(
        title: const Text('SkillPathAI'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.deepPurple.shade50, Colors.white],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Welcome Card
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                child: Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 48,
                          backgroundColor: Colors.deepPurple.shade100,
                          child: Text(
                            userName[0].toUpperCase(),
                            style: const TextStyle(fontSize: 46, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                          ),
                        ),
                        //const SizedBox(height: 14),
                        const Text('Welcome back,', style: TextStyle(fontSize: 18, color: Colors.grey)),
                        const SizedBox(height: 6),
                        Text(
                          userName,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Choose Your Path',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                ),
              ),
              const SizedBox(height: 20),

              // Scrollable Category Cards – No overflow ever!
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _buildCategoryCard(
                      context: context,
                      title: "Industry Jobs",
                      subtitle: "Tech, Marketing, Design & More",
                      icon: Icons.business_center,
                      gradient: [Colors.deepPurple.shade300, Colors.deepPurple.shade500],
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const IndustryScreen())),
                    ),
                    const SizedBox(height: 16),
                    _buildCategoryCard(
                      context: context,
                      title: "Higher Studies",
                      subtitle: "MS, MBA, PhD, Study Abroad",
                      icon: Icons.school,
                      gradient: [Colors.purple.shade300, Colors.purple.shade500],
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HigherStudyScreen())),
                    ),
                    const SizedBox(height: 16),
                    _buildCategoryCard(
                      context: context,
                      title: "Government Jobs",
                      subtitle: "BCS, Banking, Railways",
                      icon: Icons.account_balance,
                      gradient: [Colors.indigo.shade300, Colors.indigo.shade500],
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GovtJobScreen())),
                    ),
                    const SizedBox(height: 30), // Safe bottom padding
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> gradient,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Card(
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Container(
          // Removed fixed height → now auto-adjusts perfectly
          constraints: const BoxConstraints(minHeight: 100),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(colors: gradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          padding: const EdgeInsets.all(16), // Reduced padding
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.white.withOpacity(0.25),
                child: Icon(icon, size: 32, color: Colors.white),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 13.5, color: Colors.white70),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 24),
            ],
          ),
        ),
      ),
    );
  }
}