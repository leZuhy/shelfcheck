import 'package:flutter/material.dart';

import '../../data/library_store.dart';
import '../../main.dart';
import '../../models/models.dart';
import '../../theme.dart';
import 'catalog_screen.dart';
import 'member_card_screen.dart';
import 'my_loans_screen.dart';
import 'notifications_screen.dart';
import 'suggestions_screen.dart';

/// Aktivni tab u donjoj navigaciji člana (može se mijenjati i iz drugih ekrana).
final memberTab = ValueNotifier<int>(0);

class MemberShell extends StatelessWidget {
  const MemberShell({super.key});

  static const _tabs = [
    CatalogScreen(),
    MyLoansScreen(),
    SuggestionsScreen(),
    MemberCardScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: memberTab,
      builder: (context, index, _) => ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final readyCount = store.myReservations(ReservationStatus.ready).length;
          return Scaffold(
            body: IndexedStack(index: index, children: _tabs),
            bottomNavigationBar: NavigationBar(
              selectedIndex: index,
              onDestinationSelected: (i) => memberTab.value = i,
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.search),
                  label: 'Katalog',
                ),
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: readyCount > 0,
                    label: Text('$readyCount'),
                    child: const Icon(Icons.auto_stories_outlined),
                  ),
                  selectedIcon: const Icon(Icons.auto_stories),
                  label: 'Moje knjige',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.lightbulb_outline),
                  selectedIcon: Icon(Icons.lightbulb),
                  label: 'Prijedlozi',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.qr_code_2),
                  label: 'Karta',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Zvono s brojem nepročitanih obavijesti + meni (veći tekst, promjena uloge).
/// Koristi se u AppBar-u svih ekrana člana.
List<Widget> memberAppBarActions(BuildContext context) => [
      ListenableBuilder(
        listenable: store,
        builder: (context, _) => IconButton(
          tooltip: 'Obavijesti',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const NotificationsScreen()),
          ),
          icon: Badge(
            isLabelVisible: store.unreadCount > 0,
            label: Text('${store.unreadCount}'),
            child: const Icon(Icons.notifications_none),
          ),
        ),
      ),
      PopupMenuButton<String>(
        tooltip: 'Više',
        onSelected: (v) {
          if (v == 'text') store.setLargeText(!store.largeText);
          if (v == 'role') {
            memberTab.value = 0;
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const RoleSelectScreen()),
              (_) => false,
            );
          }
        },
        itemBuilder: (_) => [
          CheckedPopupMenuItem(
            value: 'text',
            checked: store.largeText,
            child: const Text('Veći tekst'),
          ),
          const PopupMenuItem(
            value: 'role',
            child: Row(
              children: [
                Icon(Icons.swap_horiz, color: AppColors.muted),
                SizedBox(width: 12),
                Text('Promijeni ulogu'),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(width: 4),
    ];
