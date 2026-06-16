import 'package:flutter/material.dart';
import 'auth_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AuthService _auth = AuthService();

  Map<String, dynamic>? data;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final res = await _auth.getProfile();

    if (mounted) {
      setState(() {
        data = res == null ? null : Map<String, dynamic>.from(res);
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFB7D46D), Color(0xFF2B2200)],
          ),
        ),
        child: SafeArea(
          child: loading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.white24,
                      child: Text(
                        (data?['username'] ?? 'U')[0].toUpperCase(),
                        style: const TextStyle(fontSize: 40),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      data?['username'] ?? '',
                      style: const TextStyle(color: Colors.white, fontSize: 20),
                    ),

                    const SizedBox(height: 20),

                    _tile(
                      Icons.trending_up,
                      "Current Rank",
                      (data?['level'] ?? 'beginner').toString().toUpperCase(),
                    ),

                    _tile(
                      Icons.star,
                      "Total Experience",
                      "${data?['xp'] ?? 0} XP",
                    ),

                    _tile(
                      Icons.local_fire_department,
                      "Current Streak",
                      "${data?['streak'] ?? 0} Days",
                    ),

                    _tile(
                      Icons.access_time,
                      "Last Active",
                      data?['last_active'] ?? 'N/A',
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _tile(IconData icon, String title, String value) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: const Color.fromARGB(179, 170, 231, 119),
                size: 20,
              ),
              const SizedBox(width: 10),
              Text(title, style: const TextStyle(color: Colors.white70)),
            ],
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
