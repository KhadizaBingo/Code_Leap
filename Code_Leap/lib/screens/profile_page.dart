import 'package:flutter/material.dart';
import 'package:code_leap/screens/auth_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AuthService _authService = AuthService();
  Map<String, dynamic>? _profileData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    final data = await _authService.getProfile();
    if (mounted) {
      setState(() {
        _profileData = data as Map<String, dynamic>?;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFB7D46D), Color(0xFF2B2200)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ─────────────────────────────────────────
              // TOP BAR
              // ─────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    const Text(
                      "Account Details",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // ─────────────────────────────────────────
              // CONTENT
              // ─────────────────────────────────────────
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFFB7D46D),
                        ),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            // Avatar
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.4),
                                  width: 3,
                                ),
                              ),
                              child: CircleAvatar(
                                radius: 50,
                                backgroundColor: const Color(0xFFB7D46D),
                                child: Text(
                                  (_profileData?['username'] ?? 'U')
                                      .toString()[0]
                                      .toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 44,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2B2200),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Username
                            Text(
                              _profileData?['username'] ?? 'User',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),

                            const SizedBox(height: 4),

                            // Email
                            Text(
                              _profileData?['email'] ?? 'No email linked',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.white60,
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Level badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                            ),

                            const SizedBox(height: 30),

                            Divider(color: Colors.white.withOpacity(0.2)),

                            const SizedBox(height: 20),

                            // Stats tiles
                            _buildProfileInfoTile(
                              Icons.trending_up,
                              "Current Rank",
                              (_profileData?['level'] ?? 'beginner')
                                  .toString()
                                  .toUpperCase(),
                            ),
                            _buildProfileInfoTile(
                              Icons.star,
                              "Total Experience",
                              "${_profileData?['xp'] ?? 0} XP",
                            ),
                            _buildProfileInfoTile(
                              Icons.local_fire_department,
                              "Current Streak",
                              "${_profileData?['streak'] ?? 0} Days",
                            ),
                            _buildProfileInfoTile(
                              Icons.calendar_month,
                              "Last Active",
                              _profileData?['last_active'] ?? 'N/A',
                            ),

                            const SizedBox(height: 40),

                            // Return to Home button
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF02021A),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () => Navigator.pop(context),
                                child: const Text(
                                  "Return to Home",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────
  // LEVEL COLOR HELPER
  // ─────────────────────────────────────────
  Color _getLevelColor(String level) {
    switch (level.toLowerCase()) {
      case 'advanced':
        return Colors.purple;
      case 'intermediate':
        return Colors.blue;
      default:
        return Colors.green;
    }
  }

  // ─────────────────────────────────────────
  // PROFILE INFO TILE
  // ─────────────────────────────────────────
  Widget _buildProfileInfoTile(IconData icon, String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.15)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFB7D46D), size: 22),
          const SizedBox(width: 16),
          Text(
            title,
            style: const TextStyle(color: Colors.white70, fontSize: 15),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
