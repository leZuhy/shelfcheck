import 'package:flutter/material.dart';

import 'data/library_store.dart';
import 'screens/librarian/librarian_shell.dart';
import 'screens/member/member_shell.dart';
import 'theme.dart';

void main() {
  runApp(const ShelfCheckApp());
}

class ShelfCheckApp extends StatelessWidget {
  const ShelfCheckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => MaterialApp(
        title: 'ShelfCheck',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        // Pristupačnost: opcija "Veći tekst" povećava sav tekst u aplikaciji.
        builder: (context, child) {
          final mq = MediaQuery.of(context);
          return MediaQuery(
            data: mq.copyWith(
              textScaler: TextScaler.linear(store.largeText ? 1.25 : 1.0),
            ),
            child: child!,
          );
        },
        home: const RoleSelectScreen(),
      ),
    );
  }
}

/// Početni ekran prototipa: izbor uloge.
/// Prijava i registracija nisu dio prototipa (po uputama predmeta).
class RoleSelectScreen extends StatelessWidget {
  const RoleSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(flex: 2),
              Container(
                width: 84,
                height: 84,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(Icons.menu_book_rounded,
                    color: AppColors.accent, size: 46),
              ),
              const SizedBox(height: 24),
              const Text(
                'ShelfCheck',
                style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              const Text(
                'Provjeri policu, rezerviši knjigu i samo dođi po nju.',
                style: TextStyle(fontSize: 17, color: AppColors.muted),
              ),
              const Spacer(flex: 3),
              _RoleButton(
                icon: Icons.person_outline,
                title: 'Nastavi kao član',
                subtitle: store.currentMember.fullName,
                filled: true,
                onTap: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const MemberShell()),
                ),
              ),
              const SizedBox(height: 12),
              _RoleButton(
                icon: Icons.badge_outlined,
                title: 'Nastavi kao bibliotekar',
                subtitle: 'Izdavanje, vraćanje, kašnjenja',
                filled: false,
                onTap: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const LibrarianShell()),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Prototip – prijava nije uključena, podaci su demo.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool filled;
  final VoidCallback onTap;

  const _RoleButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : AppColors.primary;
    return Material(
      color: filled ? AppColors.primary : Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: filled ? null : Border.all(color: const Color(0xFFDCD7CC)),
          ),
          child: Row(
            children: [
              Icon(icon, color: fg, size: 28),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(
                            color: fg,
                            fontSize: 17,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: TextStyle(color: fg.withAlpha(190), fontSize: 13)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward, color: fg),
            ],
          ),
        ),
      ),
    );
  }
}
