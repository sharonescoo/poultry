
import 'package:flutter/material.dart';

class NavigationMenu extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  const NavigationMenu({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    return NavigationRail(
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      labelType: NavigationRailLabelType.all,
      backgroundColor: Colors.white,
      selectedIconTheme: const IconThemeData(
        color: Color(0xFF2E7D32),
      ),
      unselectedIconTheme: const IconThemeData(
        color: Colors.black54,
      ),
      selectedLabelTextStyle: const TextStyle(
        color: Color(0xFF2E7D32),
        fontWeight: FontWeight.bold,
      ),
      destinations: const [
        NavigationRailDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard),
          label: Text('Dashboard'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.egg_outlined),
          selectedIcon: Icon(Icons.egg),
          label: Text('Egg Production'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.pets_outlined),
          selectedIcon: Icon(Icons.pets),
          label: Text('Poultry'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.inventory_2_outlined),
          selectedIcon: Icon(Icons.inventory_2),
          label: Text('Supplies'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.grass_outlined),
          selectedIcon: Icon(Icons.grass),
          label: Text('Feed Usage'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.assessment_outlined),
          selectedIcon: Icon(Icons.assessment),
          label: Text('Reports'),
        ),
      ],
    );
  }
}
