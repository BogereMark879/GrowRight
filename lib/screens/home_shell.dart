import 'package:flutter/material.dart';

import '../widgets/brand.dart';
import 'about_screen.dart';
import 'charts_screen.dart';
import 'check_screen.dart';
import 'learn_screen.dart';
import 'online/surveys_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _pages = [
    CheckScreen(),
    ChartsScreen(),
    LearnScreen(),
    // SurveysScreen(),
    AboutScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps the form filled in while the user looks at the
      // charts or guidance — in memory only, never on disk.
      body: BrandWatermark(
        child: IndexedStack(index: _index, children: _pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.straighten_outlined),
            selectedIcon: Icon(Icons.straighten_rounded),
            label: 'Check child',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Charts',
          ),
          NavigationDestination(
            icon: Icon(Icons.lightbulb_outline_rounded),
            selectedIcon: Icon(Icons.lightbulb_rounded),
            label: 'Learn',
          ),
          // NavigationDestination(
          //   icon: Icon(Icons.assignment_outlined),
          //   selectedIcon: Icon(Icons.assignment_rounded),
          //   label: 'Surveys',
          // ),
          NavigationDestination(
            icon: Icon(Icons.info_outline_rounded),
            selectedIcon: Icon(Icons.info_rounded),
            label: 'About',
          ),
        ],
      ),
    );
  }
}
