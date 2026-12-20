import 'package:flutter/material.dart';

import '../data/library_store.dart';
import '../models/models.dart';
import '../theme.dart';

/// Generisana "korica" knjige (boja po naslovu + inicijali).
/// Prave korice se mogu dodati kad dođe backend.
class BookCover extends StatelessWidget {
  final Book book;
  final double width;

  const BookCover({super.key, required this.book, this.width = 56});

  static const _palette = [
    Color(0xFF2F5D50),
    Color(0xFF7A3E48),
    Color(0xFF3B5B8C),
    Color(0xFF8C6A2F),
    Color(0xFF4F4A7A),
    Color(0xFF2F6E73),
    Color(0xFF8A4B2A),
  ];

  @override
  Widget build(BuildContext context) {
    final color = _palette[book.title.codeUnits.fold<int>(0, (a, b) => a + b) %
        _palette.length];
    final height = width * 1.45;
    final words = book.title.split(' ').where((w) => w.isNotEmpty).toList();
    final initials = words.take(2).map((w) => w[0].toUpperCase()).join();
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(width * 0.1),
        boxShadow: const [
          BoxShadow(color: Color(0x22000000), blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: width * 0.08,
            top: 0,
            bottom: 0,
            child: Container(width: 2, color: Colors.white.withAlpha(60)),
          ),
          Center(
            child: Text(
              initials,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: width * 0.32,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Oznaka dostupnosti: boja + ikona + tekst (ne oslanja se samo na boju).
class AvailabilityBadge extends StatelessWidget {
  final Book book;
  final bool compact;

  const AvailabilityBadge({super.key, required this.book, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final available = book.isAvailable;
    final color = available ? AppColors.available : AppColors.waiting;
    final icon = available ? Icons.check_circle : Icons.schedule;
    final String text;
    if (available) {
      text = compact
          ? 'Dostupno: ${book.availableCopies}'
          : 'Dostupno ${book.availableCopies} od ${book.totalCopies}';
    } else if (book.waitlist.isEmpty) {
      text = 'Sve posuđeno';
    } else {
      text = 'Zauzeto · čeka ${book.waitlist.length}';
    }
    return StatusPill(icon: icon, text: text, color: color);
  }
}

class StatusPill extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const StatusPill({
    super.key,
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withAlpha(28),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dva dugmeta jedno pored drugog. Na uskom ekranu idu jedno ispod drugog,
/// da se ne pojave žuto-crne "overflow" pruge.
class ButtonPair extends StatelessWidget {
  final Widget secondary;
  final Widget primary;

  const ButtonPair({super.key, required this.secondary, required this.primary});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 340) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [primary, const SizedBox(height: 8), secondary],
          );
        }
        return Row(
          children: [
            Expanded(child: secondary),
            const SizedBox(width: 10),
            Expanded(flex: 2, child: primary),
          ],
        );
      },
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.muted.withAlpha(120)),
            const SizedBox(height: 16),
            Text(title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    )),
            const SizedBox(height: 8),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted)),
            if (action != null) ...[
              const SizedBox(height: 20),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  final int? count;

  const SectionTitle(this.text, {super.key, this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
      child: Row(
        children: [
          Text(text,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
          if (count != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(25),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('$count',
                  style: const TextStyle(
                      color: AppColors.primary, fontWeight: FontWeight.w700)),
            ),
          ],
        ],
      ),
    );
  }
}

/// Prikazuje rezultat akcije kao snackbar (zeleno uspjeh, crveno greška).
void showResult(
  BuildContext context,
  ActionResult result, {
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      backgroundColor:
          result.ok ? const Color(0xFF1F3D34) : AppColors.danger,
      content: Row(
        children: [
          Icon(result.ok ? Icons.check_circle : Icons.error_outline,
              color: Colors.white),
          const SizedBox(width: 12),
          Expanded(child: Text(result.message)),
        ],
      ),
      action: actionLabel != null && onAction != null
          ? SnackBarAction(
              label: actionLabel,
              textColor: AppColors.accent,
              onPressed: onAction,
            )
          : null,
    ),
  );
}

/// Donji panel za potvrdu akcije: kratak sažetak + "Potvrdi" / "Odustani".
Future<bool> confirmSheet(
  BuildContext context, {
  required String title,
  required List<(IconData, String)> lines,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title,
                style: Theme.of(ctx)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            for (final (icon, text) in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, size: 20, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(child: Text(text, style: const TextStyle(fontSize: 15))),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            FilledButton(
              style: destructive
                  ? FilledButton.styleFrom(backgroundColor: AppColors.danger)
                  : null,
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(confirmLabel),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Odustani'),
            ),
          ],
        ),
      ),
    ),
  );
  return result ?? false;
}
