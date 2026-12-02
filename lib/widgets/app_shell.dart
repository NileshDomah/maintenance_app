import 'package:flutter/material.dart';

class AppShellDestination {
  const AppShellDestination({required this.icon, required this.selectedIcon, required this.label});
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Responsive navigation shell: a left sidebar (NavigationRail) on wide
/// screens (desktop/tablet), a bottom NavigationBar on phones. Both drive
/// the same [selectedIndex]/[onDestinationSelected] callback.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.appBarTitle,
    this.titleWidget,
    this.actions,
  });

  final List<AppShellDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget body;
  final String? appBarTitle;
  /// Takes precedence over [appBarTitle] when set (e.g. a logo + text row).
  final Widget? titleWidget;
  final List<Widget>? actions;

  static const double _wideBreakpoint = 840;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= _wideBreakpoint;

    final title = titleWidget ?? (appBarTitle == null ? null : Text(appBarTitle!));

    if (!isWide) {
      return Scaffold(
        appBar: title == null ? null : AppBar(title: title, actions: actions),
        body: body,
        bottomNavigationBar: destinations.length < 2
            ? null
            : NavigationBar(
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
                destinations: destinations
                    .map((d) => NavigationDestination(
                          icon: Icon(d.icon),
                          selectedIcon: Icon(d.selectedIcon),
                          label: d.label,
                        ))
                    .toList(),
              ),
      );
    }

    return Scaffold(
      appBar: title == null ? null : AppBar(title: title, actions: actions),
      body: Row(
        children: [
          if (destinations.length > 1)
            NavigationRail(
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              labelType: NavigationRailLabelType.all,
              destinations: destinations
                  .map((d) => NavigationRailDestination(
                        icon: Icon(d.icon),
                        selectedIcon: Icon(d.selectedIcon),
                        label: Text(d.label),
                      ))
                  .toList(),
            ),
          if (destinations.length > 1) const VerticalDivider(width: 1),
          Expanded(child: body),
        ],
      ),
    );
  }
}
