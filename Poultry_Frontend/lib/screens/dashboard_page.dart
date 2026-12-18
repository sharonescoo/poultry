
import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'egg_production_page.dart';
import 'farm_supplies_page.dart';
import 'feed_consumption_page.dart';
import 'poultry_page.dart';
import 'reports_page.dart';

const Color forestGreen = Color(0xFF174D35);
const Color freshGreen = Color(0xFF2E8B57);
const Color lightGreen = Color(0xFFE8F3EB);
const Color pageBackground = Color(0xFFF5F8F5);
const Color darkText = Color(0xFF26352B);
const Color mutedText = Color(0xFF7B897F);

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int selectedIndex = 0;

  final List<Widget> _pages = const [
    DashboardHome(),
    EggProductionPage(),
    PoultryInventoryPage(),
    FarmSuppliesPage(),
    FeedConsumptionPage(),
    ReportsPage(),
  ];

  static const List<_NavItem> _navItems = [
    _NavItem('Dashboard', Icons.dashboard_rounded),
    _NavItem('Egg Production', Icons.egg_alt_rounded),
   _NavItem('Poultry', Icons.agriculture_rounded),
    _NavItem('Supplies', Icons.inventory_2_rounded),
    _NavItem('Feed Usage', Icons.grass_rounded),
    _NavItem('Reports', Icons.assessment_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool mobile = constraints.maxWidth < 700;

        return Scaffold(
          backgroundColor: pageBackground,
          body: Row(
            children: [
              if (!mobile) _buildSidebar(),
              Expanded(
                child: IndexedStack(
                  index: selectedIndex,
                  children: _pages,
                ),
              ),
            ],
          ),
          bottomNavigationBar: mobile
              ? NavigationBar(
                  selectedIndex: selectedIndex,
                  backgroundColor: Colors.white,
                  indicatorColor: lightGreen,
                  elevation: 8,
                  labelBehavior:
                      NavigationDestinationLabelBehavior.onlyShowSelected,
                  onDestinationSelected: (index) {
                    setState(() {
                      selectedIndex = index;
                    });
                  },
                  destinations: _navItems.map((item) {
                    return NavigationDestination(
                      icon: Icon(item.icon),
                      label: item.label,
                    );
                  }).toList(),
                )
              : null,
        );
      },
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 245,
      color: forestGreen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 30),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Row(
              children: [
                Container(
                  height: 45,
                  width: 45,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Center(
                    child: Text(
                      '🐔',
                      style: TextStyle(fontSize: 27),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'POULTRY FARM',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Management System',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 45),

          const Padding(
            padding: EdgeInsets.only(left: 24, bottom: 14),
            child: Text(
              'MAIN MENU',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ),

          ...List.generate(_navItems.length, (index) {
            final item = _navItems[index];
            final selected = selectedIndex == index;

            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 13,
                vertical: 4,
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  setState(() {
                    selectedIndex = index;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white.withOpacity(0.16)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        item.icon,
                        color: selected
                            ? Colors.white
                            : Colors.white70,
                        size: 21,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          item.label,
                          style: TextStyle(
                            color: selected
                                ? Colors.white
                                : Colors.white70,
                            fontSize: 13,
                            fontWeight: selected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                      if (selected)
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                    ],
                  ),
                ),
              ),
            );
          }),

          const Spacer(),

          Container(
            margin: const EdgeInsets.all(15),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.eco_rounded,
                  color: Colors.lightGreenAccent,
                  size: 23,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Growing your farm, one day at a time.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),
        ],
      ),
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;

  const _NavItem(this.label, this.icon);
}

// =====================================================
// DASHBOARD HOME
// =====================================================

class DashboardHome extends StatelessWidget {
  const DashboardHome({super.key});

  String _getDate() {
    final now = DateTime.now();
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${months[now.month - 1]} ${now.day}, ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: pageBackground,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1350),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Farm Overview',
                            style: TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.bold,
                              color: darkText,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Monitor your farm performance and activities.',
                            style: TextStyle(
                              fontSize: 13,
                              color: mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFE6ECE7),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 16,
                            color: freshGreen,
                          ),
                          const SizedBox(width: 9),
                          Text(
                            _getDate(),
                            style: const TextStyle(
                              color: darkText,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // WELCOME BANNER
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(26),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        forestGreen,
                        Color(0xFF28794E),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'WELCOME BACK!',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                                letterSpacing: 1.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Your Farm, and Your Progress.',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 27,
                                height: 1.2,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Keep track of your poultry, egg production, '
                              'supplies, and daily farm operations.',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        height: 105,
                        width: 105,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Text(
                            '🐔',
                            style: TextStyle(fontSize: 66),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // SECTION TITLE
                const Row(
                  children: [
                    Text(
                      'Farm Statistics',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: darkText,
                      ),
                    ),
                    Spacer(),
                    Text(
                      'Live data from your farm',
                      style: TextStyle(
                        fontSize: 11,
                        color: mutedText,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // STATISTICS CARDS
                const Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    PoultryCountCard(),
                    EggProductionCard(),
                    AvailableSuppliesCard(),
                    PoultryLossesCard(),
                  ],
                ),

                const SizedBox(height: 30),

                // LOWER INFORMATION SECTION
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth > 750;

                    final monitoring = _InfoPanel(
                      icon: Icons.analytics_rounded,
                      title: 'Farm Monitoring',
                      subtitle:
                          'Keep your farm records organized and updated.',
                      items: const [
                        'Poultry inventory monitoring',
                        'Daily egg production records',
                        'Farm supplies management',
                        'Feed consumption tracking',
                      ],
                    );

                    final management = _InfoPanel(
                      icon: Icons.track_changes_rounded,
                      title: 'Farm Management',
                      subtitle:
                          'Manage your farm operations in one place.',
                      items: const [
                        'Monitor poultry losses',
                        'Review financial transactions',
                        'Generate farm reports',
                        'Track production performance',
                      ],
                    );

                    if (wide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: monitoring),
                          const SizedBox(width: 16),
                          Expanded(child: management),
                        ],
                      );
                    }

                    return Column(
                      children: [
                        monitoring,
                        const SizedBox(height: 16),
                        management,
                      ],
                    );
                  },
                ),

                const SizedBox(height: 20),

                const Center(
                  child: Text(
                    'POULTRY FARM INVENTORY AND PRODUCTION MONITORING SYSTEM',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: mutedText,
                      fontSize: 9,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================
// INFORMATION PANEL
// =====================================================

class _InfoPanel extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<String> items;

  const _InfoPanel({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFE9EEE9),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: lightGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: forestGreen,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: darkText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: mutedText,
            ),
          ),
          const SizedBox(height: 17),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: freshGreen,
                    size: 17,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(
                        fontSize: 12,
                        color: darkText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// DASHBOARD STATISTICS CARD
// =====================================================

class DashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData? icon;
  final String? emoji;
  final Color accentColor;

  const DashboardCard({
    super.key,
    required this.title,
    required this.value,
    this.icon,
    this.emoji,
    this.accentColor = freshGreen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 245,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFE9EEE9),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 47,
                width: 47,
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Center(
                  child: emoji != null
                      ? Text(
                          emoji!,
                          style: const TextStyle(fontSize: 25),
                        )
                      : Icon(
                          icon ?? Icons.info_outline,
                          size: 24,
                          color: accentColor,
                        ),
                ),
              ),
              const Spacer(),
              Icon(
                Icons.trending_up_rounded,
                color: accentColor.withOpacity(0.65),
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(
              color: mutedText,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: darkText,
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// POULTRY COUNT
// =====================================================

class PoultryCountCard extends StatelessWidget {
  const PoultryCountCard({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<dynamic>(
      future: ApiService.getData('/poultry/'),
      builder: (context, snapshot) {
        String value = 'Loading...';

        if (snapshot.hasError) {
          value = 'Error';
        } else if (snapshot.hasData) {
          final records = snapshot.data as List<dynamic>;

          final total = records.fold<int>(
            0,
            (sum, record) =>
                sum +
                (num.tryParse(
                      record['current_quantity']?.toString() ?? '',
                    ) ??
                    0).toInt(),
          );

          value = total.toString();
        }

        return DashboardCard(
          title: 'Total Chickens',
          value: value,
          emoji: '🐔',
          accentColor: const Color(0xFF2E8B57),
        );
      },
    );
  }
}

// =====================================================
// EGG PRODUCTION
// =====================================================

class EggProductionCard extends StatelessWidget {
  const EggProductionCard({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<dynamic>(
      future: ApiService.getData('/production/'),
      builder: (context, snapshot) {
        String value = 'Loading...';

        if (snapshot.hasError) {
          value = 'Error';
        } else if (snapshot.hasData) {
          final records = snapshot.data as List<dynamic>;

          final total = records.fold<int>(
            0,
            (sum, record) =>
                sum +
                (num.tryParse(
                      record['trays_collected']?.toString() ?? '',
                    ) ??
                    0).toInt(),
          );

          value = '$total trays';
        }

        return DashboardCard(
          title: 'Egg Production',
          value: value,
          emoji: '🥚',
          accentColor: const Color(0xFFD69B32),
        );
      },
    );
  }
}

// =====================================================
// AVAILABLE SUPPLIES
// =====================================================

class AvailableSuppliesCard extends StatelessWidget {
  const AvailableSuppliesCard({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<dynamic>(
      future: ApiService.getData('/reports/supplies'),
      builder: (context, snapshot) {
        String value = 'Loading...';

        if (snapshot.hasError) {
          value = 'Error';
        } else if (snapshot.hasData) {
          final data = snapshot.data;
          value = '${data['total_supply_items'] ?? 0} items';
        }

        return DashboardCard(
          title: 'Available Supplies',
          value: value,
          emoji: '🌾',
          accentColor: const Color(0xFF4C9A70),
        );
      },
    );
  }
}

// =====================================================
// POULTRY LOSSES
// =====================================================

class PoultryLossesCard extends StatelessWidget {
  const PoultryLossesCard({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<dynamic>(
      future: ApiService.getData('/poultry/losses'),
      builder: (context, snapshot) {
        String value = 'Loading...';

        if (snapshot.hasError) {
          value = 'Error';
        } else if (snapshot.hasData) {
          final records = snapshot.data as List<dynamic>;

          final total = records.fold<int>(
            0,
            (sum, record) =>
                sum +
                (num.tryParse(
                      record['quantity_lost']?.toString() ?? '',
                    ) ??
                    0).toInt(),
          );

          value = total.toString();
        }

        return DashboardCard(
          title: 'Poultry Losses',
          value: value,
          emoji: '⚠️',
          accentColor: const Color(0xFFD45C50),
        );
      },
    );
  }
}
