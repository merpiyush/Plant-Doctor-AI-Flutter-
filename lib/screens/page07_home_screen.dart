import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../resources/text.dart';
import '../data/plant_data.dart';
import '../models/scan_history_model.dart';
import '../widgets/plant_card.dart';
import '../services/auth_service.dart';
import '../services/scan_history_service.dart';
import 'page08_scan_plant_screen.dart';
import 'page10_healthy_result_screen.dart';
import 'page11_disease_result_screen.dart';
import 'page14_plant_detail_screen.dart';
import 'page18_scan_history_screen.dart';

/// Page 7: Home Screen — greeting loaded from AuthService
class Page07HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const Page07HomeScreen({
    super.key,
    this.onNavigateTab,
  });

  @override
  State<Page07HomeScreen> createState() => _Page07HomeScreenState();
}

class _Page07HomeScreenState extends State<Page07HomeScreen> {
  String _userName = '';
  String _avatarInitial = 'U';
  List<ScanHistoryModel> _recentScans = PlantData.scanHistory.take(3).toList();

  @override
  void initState() {
    super.initState();
    _loadUserName();
    _loadRecentScans();
    ScanHistoryService.historyVersion.addListener(_loadRecentScans);
  }

  @override
  void dispose() {
    ScanHistoryService.historyVersion.removeListener(_loadRecentScans);
    super.dispose();
  }

  Future<void> _loadUserName() async {
    final name = await AuthService.getName();
    if (mounted) {
      setState(() {
        _userName = name.isNotEmpty ? name.split(' ').first : 'User';
        _avatarInitial = name.isNotEmpty ? name[0].toUpperCase() : 'U';
      });
    }
  }

  Future<void> _loadRecentScans() async {
    final history = await ScanHistoryService.getHistory();
    if (mounted) {
      setState(() {
        _recentScans = history.take(3).toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final popularPlants = PlantData.plants.take(4).toList();
    final recentScans = _recentScans;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Greeting & Avatar Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _userName.isNotEmpty ? 'Hi, $_userName 👋' : 'Hi there 👋',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        homeSubtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),

                  // Avatar Badge — switches to Profile Tab on tap
                  GestureDetector(
                    onTap: () {
                      if (widget.onNavigateTab != null) {
                        widget.onNavigateTab!(3); // Switch to Profile Tab
                      }
                    },
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primaryMint,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 2),
                      ),
                      child: Center(
                        child: Text(
                          _avatarInitial,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Hero AI Scan Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.heroCardGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            heroScanTitle,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            heroScanSubtitle,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const Page08ScanPlantScreen(isTabScreen: false),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.primary,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            ),
                            icon: const Icon(Icons.document_scanner_rounded, size: 18),
                            label: const Text(
                              'Start Scan',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Plant Illustration
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.local_florist_rounded,
                          size: 56,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Section: Popular Plants
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    popularPlantsTitle,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      if (widget.onNavigateTab != null) {
                        widget.onNavigateTab!(2); // Switch to Guides Tab
                      }
                    },
                    child: const Text(
                      'See all',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Horizontal Scroll Popular Plants
              SizedBox(
                height: 130,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: popularPlants.length,
                  itemBuilder: (context, index) {
                    final plant = popularPlants[index];
                    return PopularPlantCard(
                      plant: plant,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Page14PlantDetailScreen(plant: plant),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),

              // Section: Recent Scans
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    recentScansTitle,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const Page18ScanHistoryScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'View all',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Recent Scans List (or empty prompt for new user)
              if (recentScans.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.eco_outlined, size: 36, color: AppColors.textMuted),
                      SizedBox(height: 8),
                      Text(
                        'No scans yet',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Tap "Start Scan" above to analyze your first plant!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...recentScans.map((item) {
                  return ScanHistoryCard(
                    item: item,
                    onTap: () {
                      if (item.status.toLowerCase() == 'healthy') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Page10HealthyResultScreen(
                              plantName: item.plantName,
                              scientificName: item.scientificName,
                              confidence: item.confidence,
                              imageBytes: item.imageBytes,
                              watering: item.watering,
                              sunlight: item.sunlight,
                              temperature: item.temperature,
                              humidity: item.humidity,
                              description: item.description,
                            ),
                          ),
                        );
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Page11DiseaseResultScreen(
                              plantName: item.plantName,
                              scientificName: item.scientificName,
                              diseaseName: item.diseaseName.isNotEmpty
                                  ? item.diseaseName
                                  : 'Black Spot (Diplocarpon rosae)',
                              confidence: item.confidence,
                              imageBytes: item.imageBytes,
                              description: item.description,
                              treatments: item.treatments,
                              watering: item.watering,
                              sunlight: item.sunlight,
                              temperature: item.temperature,
                              humidity: item.humidity,
                            ),
                          ),
                        );
                      }
                    },
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}
