import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

class SidebarItem {
  final IconData icon;
  final IconData? activeIcon;
  final String label;
  const SidebarItem({required this.icon, this.activeIcon, required this.label});
}

class AppShell extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<SidebarItem> items;
  final int currentIndex;
  final ValueChanged<int> onIndexChanged;
  final Widget child;
  final Color accentColor;
  final String userName;
  final String? roleLabel;
  final VoidCallback onLogout;
  final Widget? topBanner;

  const AppShell({
    super.key,
    required this.title,
    this.subtitle = 'STMIK KAPUTAMA',
    required this.items,
    required this.currentIndex,
    required this.onIndexChanged,
    required this.child,
    this.accentColor = const Color(0xFF1565C0),
    required this.userName,
    this.roleLabel,
    required this.onLogout,
    this.topBanner,
  });

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 700;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F172A) : const Color(0xFFF2F2F2);

    if (!isWide) {
      return Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          actions: [
            IconButton(icon: const Icon(Icons.logout, color: Color(0xFFE53935)), onPressed: onLogout),
          ],
        ),
        body: Column(children: [
          if (topBanner != null) topBanner!,
          Expanded(child: Material(color: Colors.transparent, child: child)),
        ]),
        bottomNavigationBar: items.length <= 5
            ? BottomNavigationBar(
                currentIndex: currentIndex.clamp(0, items.length - 1),
                onTap: onIndexChanged,
                type: BottomNavigationBarType.fixed,
                selectedItemColor: accentColor,
                unselectedItemColor: Colors.grey,
                items: items
                    .map((e) => BottomNavigationBarItem(
                          icon: Icon(e.icon),
                          activeIcon: Icon(e.activeIcon ?? e.icon),
                          label: e.label,
                        ))
                    .toList(),
              )
            : null,
        drawer: items.length > 5 ? _buildDrawer(context, isDark) : null,
      );
    }

    return Scaffold(
      backgroundColor: bg,
      body: Row(children: [
        _Sidebar(
          title: title,
          items: items,
          currentIndex: currentIndex,
          onIndexChanged: onIndexChanged,
          accentColor: accentColor,
          userName: userName,
          roleLabel: roleLabel,
          onLogout: onLogout,
          isDark: isDark,
        ),
        Expanded(
          child: Column(children: [
            _TopBar(title: title, subtitle: subtitle, userName: userName, roleLabel: roleLabel, onLogout: onLogout, accentColor: accentColor, isDark: isDark),
            if (topBanner != null) topBanner!,
            Expanded(child: Material(color: Colors.transparent, child: child)),
          ]),
        ),
      ]),
    );
  }

  Widget _buildDrawer(BuildContext context, bool isDark) {
    return Drawer(
      child: Column(children: [
        DrawerHeader(
          decoration: BoxDecoration(color: accentColor),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.end, children: [
            Image.asset(AppConstants.logoPath, width: 48, height: 48,
                errorBuilder: (_, __, ___) => const Icon(Icons.school, color: Colors.white, size: 40)),
            const SizedBox(height: 8),
            Text(userName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ]),
        ),
        ...items.asMap().entries.map((e) => ListTile(
              leading: Icon(e.value.icon, color: e.key == currentIndex ? accentColor : null),
              title: Text(e.value.label),
              selected: e.key == currentIndex,
              selectedTileColor: accentColor.withOpacity(0.1),
              onTap: () {
                Navigator.pop(context);
                onIndexChanged(e.key);
              },
            )),
        const Spacer(),
        ListTile(leading: const Icon(Icons.logout, color: Color(0xFFE53935)), title: const Text('Logout'), onTap: onLogout),
      ]),
    );
  }
}

class _Sidebar extends StatelessWidget {
  final String title;
  final List<SidebarItem> items;
  final int currentIndex;
  final ValueChanged<int> onIndexChanged;
  final Color accentColor;
  final String userName;
  final String? roleLabel;
  final VoidCallback onLogout;
  final bool isDark;

  const _Sidebar({
    required this.title,
    required this.items,
    required this.currentIndex,
    required this.onIndexChanged,
    required this.accentColor,
    required this.userName,
    this.roleLabel,
    required this.onLogout,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);

    return Container(
      width: 220,
      color: bg,
      child: Column(children: [
        Container(
          padding: const EdgeInsets.all(20),
          child: Row(children: [
            Image.asset(AppConstants.logoPath, width: 36, height: 36,
                errorBuilder: (_, __, ___) => Icon(Icons.school, color: accentColor, size: 32)),
            const SizedBox(width: 10),
            Expanded(child: Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textColor))),
          ]),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView(
            children: items.asMap().entries.map((e) {
              final active = e.key == currentIndex;
              return InkWell(
                onTap: () => onIndexChanged(e.key),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                  decoration: BoxDecoration(
                    color: active ? accentColor.withOpacity(0.12) : Colors.transparent,
                    border: Border(left: BorderSide(color: active ? accentColor : Colors.transparent, width: 3)),
                  ),
                  child: Row(children: [
                    Icon(active ? (e.value.activeIcon ?? e.value.icon) : e.value.icon,
                        size: 20, color: active ? accentColor : (isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666))),
                    const SizedBox(width: 12),
                    Expanded(child: Text(e.value.label,
                        style: TextStyle(fontSize: 13, fontWeight: active ? FontWeight.w600 : FontWeight.normal,
                            color: active ? accentColor : (isDark ? const Color(0xFFB0BEC5) : const Color(0xFF444444))))),
                  ]),
                ),
              );
            }).toList(),
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(children: [
            Row(children: [
              CircleAvatar(radius: 14, backgroundColor: accentColor.withOpacity(0.2),
                  child: Icon(Icons.person, size: 16, color: accentColor)),
              const SizedBox(width: 8),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(userName, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textColor), overflow: TextOverflow.ellipsis),
                if (roleLabel != null)
                  Text(roleLabel!, style: TextStyle(fontSize: 9, color: isDark ? const Color(0xFF90A4AE) : const Color(0xFF888888))),
              ])),
            ]),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onLogout,
                icon: const Icon(Icons.logout, size: 14, color: Color(0xFFE53935)),
                label: const Text('Logout', style: TextStyle(fontSize: 11, color: Color(0xFFE53935))),
                style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFFE53935)), padding: const EdgeInsets.symmetric(vertical: 6)),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _TopBar extends StatelessWidget {
  final String title, subtitle, userName;
  final String? roleLabel;
  final VoidCallback onLogout;
  final Color accentColor;
  final bool isDark;

  const _TopBar({required this.title, required this.subtitle, required this.userName, this.roleLabel, required this.onLogout, required this.accentColor, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? const Color(0xFF1E293B) : Colors.white;
    return Container(
      color: bg,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: Row(children: [
        Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1A1A2E))),
        Text(' — $subtitle', style: TextStyle(fontSize: 13, color: isDark ? const Color(0xFF90A4AE) : const Color(0xFF888888))),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(color: accentColor.withOpacity(0.12), borderRadius: BorderRadius.circular(4)),
          child: Row(children: [
            Icon(Icons.person, size: 14, color: accentColor),
            const SizedBox(width: 5),
            Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(userName, style: TextStyle(fontSize: 12, color: accentColor, fontWeight: FontWeight.w600)),
              if (roleLabel != null)
                Text(roleLabel!, style: TextStyle(fontSize: 9, color: accentColor.withOpacity(0.8))),
            ]),
          ]),
        ),
      ]),
    );
  }
}
