import 'package:flutter/material.dart';
import 'package:code_leap/screens/auth_service.dart';

class AchievementsPage extends StatefulWidget {
  const AchievementsPage({super.key});

  @override
  State<AchievementsPage> createState() => _AchievementsPageState();
}

class _AchievementsPageState extends State<AchievementsPage> {
  final AuthService _authService = AuthService();
  List<dynamic> _achievements = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAchievements();
  }

  Future<void> _loadAchievements() async {
    setState(() => _isLoading = true);
    try {
      final data = await _authService.getAchievements();
      if (mounted) {
        setState(() {
          _achievements = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ Error: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final earned = _achievements.where((a) => a['earned'] == true).length;
    final total = _achievements.length;

    return Scaffold(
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
              // TOP BAR
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    const Text(
                      "Achievements",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        "$earned / $total",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // CONTENT
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : _achievements.isEmpty
                    ? const Center(
                        child: Text(
                          "No achievements yet.\nComplete lessons to earn badges!",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _achievements.length,
                        itemBuilder: (context, index) {
                          final a = _achievements[index];
                          final isEarned = a['earned'] == true;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isEarned
                                  ? Colors.white
                                  : Colors.white.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isEarned
                                    ? const Color(0xFFB7D46D)
                                    : Colors.white24,
                                width: isEarned ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                // Icon
                                Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: isEarned
                                        ? const Color(
                                            0xFFB7D46D,
                                          ).withOpacity(0.2)
                                        : Colors.white12,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      a['icon'] ?? '🏆',
                                      style: TextStyle(
                                        fontSize: 26,
                                        color: isEarned ? null : Colors.white30,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 14),

                                // Title + description
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        a['title'] ?? '',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: isEarned
                                              ? Colors.black
                                              : Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        a['description'] ?? '',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isEarned
                                              ? Colors.grey
                                              : Colors.white60,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.star,
                                            size: 12,
                                            color: isEarned
                                                ? Colors.amber
                                                : Colors.white38,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            "${a['xp_required']} XP required",
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: isEarned
                                                  ? Colors.amber
                                                  : Colors.white38,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                // Earned badge
                                if (isEarned)
                                  const Icon(
                                    Icons.check_circle,
                                    color: Color(0xFFB7D46D),
                                    size: 28,
                                  )
                                else
                                  const Icon(
                                    Icons.lock_outline,
                                    color: Colors.white38,
                                    size: 24,
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
