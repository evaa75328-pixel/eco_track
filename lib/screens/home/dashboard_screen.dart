import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/activity_service.dart';
import '../../services/auth_service.dart';
import '../../models/eco_activity.dart';
import '../../models/user_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/eco_widgets.dart';
import '../activities/add_edit_activity_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _activityService = ActivityService();
  final _authService = AuthService();
  UserModel? _user;
  Map<String, double> _summary = {'carbon': 0, 'energy': 0, 'waste': 0};

  @override
  void initState() {
    super.initState();
    _loadUser();
    _loadSummary();
  }

  Future<void> _loadUser() async {
    final user = await _authService.getCurrentUserModel();
    if (mounted) setState(() => _user = user);
  }

  Future<void> _loadSummary() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final summary = await _activityService.getSummary(uid);
    if (mounted) setState(() => _summary = summary);
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Eco-Track'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              _loadUser();
              _loadSummary();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await _loadUser();
          await _loadSummary();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? size.width * 0.1 : 0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Greeting Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF1B4332), AppTheme.primaryGreen],
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _greeting(),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              _user?.name ?? 'Eco Warrior 🌿',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Empowering Sustainability Through Smart Tracking.',
                              style: TextStyle(
                                  color: Colors.white60, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.eco, color: Colors.white, size: 16),
                            SizedBox(width: 4),
                            Text('Level 3',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Summary Cards
                const SectionHeader(title: 'This Month\'s Summary'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.count(
                    crossAxisCount: isTablet ? 3 : 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.1,
                    children: [
                      SummaryCard(
                        title: 'Carbon Emission',
                        value: _summary['carbon']!.toStringAsFixed(1),
                        unit: 'kg',
                        icon: Icons.cloud_outlined,
                        color: AppTheme.carbonColor,
                      ),
                      SummaryCard(
                        title: 'Energy Usage',
                        value: _summary['energy']!.toStringAsFixed(1),
                        unit: 'kWh',
                        icon: Icons.bolt_outlined,
                        color: AppTheme.energyColor,
                      ),
                      SummaryCard(
                        title: 'Waste Generated',
                        value: _summary['waste']!.toStringAsFixed(1),
                        unit: 'kg',
                        icon: Icons.delete_outline,
                        color: AppTheme.wasteColor,
                      ),
                      SummaryCard(
                        title: 'Total Activities',
                        value: '',
                        unit: 'Logged',
                        icon: Icons.bar_chart_rounded,
                        color: AppTheme.primaryGreen,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Pie Chart
                const SectionHeader(title: 'Impact Breakdown'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          SizedBox(
                            height: 180,
                            child: _buildPieChart(),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _legendItem(
                                  '🌫️ Carbon', AppTheme.carbonColor),
                              _legendItem(
                                  '⚡ Energy', AppTheme.energyColor),
                              _legendItem(
                                  '♻️ Waste', AppTheme.wasteColor),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Recent Activities
                SectionHeader(
                  title: 'Recent Activities',
                  action: 'View All',
                  onAction: () {},
                ),
                StreamBuilder<List<EcoActivity>>(
                  stream: _activityService.getActivities(uid),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }
                    final activities = snapshot.data ?? [];
                    if (activities.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.eco_outlined,
                                  size: 48, color: AppTheme.lightGreen),
                              SizedBox(height: 8),
                              Text(
                                'No activities yet.\nStart tracking your eco impact!',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AppTheme.textMuted),
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    final recent = activities.take(3).toList();
                    return Column(
                      children: recent
                          .map((a) => ActivityTile(
                                activity: a,
                                onEdit: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        AddEditActivityScreen(activity: a),
                                  ),
                                ),
                                onDelete: () =>
                                    _activityService.deleteActivity(a.id!),
                              ))
                          .toList(),
                    );
                  },
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => const AddEditActivityScreen()),
        ),
        backgroundColor: AppTheme.primaryGreen,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Log Activity',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildPieChart() {
    final total =
        (_summary['carbon'] ?? 0) + (_summary['energy'] ?? 0) + (_summary['waste'] ?? 0);
    if (total == 0) {
      return const Center(
        child: Text('No data yet', style: TextStyle(color: AppTheme.textMuted)),
      );
    }
    return PieChart(
      PieChartData(
        sections: [
          PieChartSectionData(
            value: _summary['carbon'] ?? 0,
            color: AppTheme.carbonColor,
            title: '${((_summary['carbon'] ?? 0) / total * 100).toStringAsFixed(0)}%',
            titleStyle: const TextStyle(
                color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
            radius: 60,
          ),
          PieChartSectionData(
            value: _summary['energy'] ?? 0,
            color: AppTheme.energyColor,
            title: '${((_summary['energy'] ?? 0) / total * 100).toStringAsFixed(0)}%',
            titleStyle: const TextStyle(
                color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
            radius: 60,
          ),
          PieChartSectionData(
            value: _summary['waste'] ?? 0,
            color: AppTheme.wasteColor,
            title: '${((_summary['waste'] ?? 0) / total * 100).toStringAsFixed(0)}%',
            titleStyle: const TextStyle(
                color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
            radius: 60,
          ),
        ],
        centerSpaceRadius: 40,
        sectionsSpace: 3,
      ),
    );
  }

  Widget _legendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}
