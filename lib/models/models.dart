// Modeli podataka za ShelfCheck.
// Za prototip se podaci drže u memoriji (vidi data/library_store.dart),
// kasnije se ovi modeli mogu mapirati na API / bazu.

class Member {
  final String id;
  final String fullName;
  final String cardNumber;

  const Member({
    required this.id,
    required this.fullName,
    required this.cardNumber,
  });

  String get initials {
    final parts = fullName.split(' ');
    return parts.take(2).map((p) => p.isEmpty ? '' : p[0]).join();
  }
}

class Book {
  final String id;
  final String title;
  final String author;
  final String genre;
  final int year;
  final String description;
  final int totalCopies;

  /// Broj primjeraka koji su trenutno na polici i nisu rezervisani.
  int availableCopies;

  /// ID-evi članova na listi čekanja, redom (prvi u listi je prvi na redu).
  final List<String> waitlist;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.genre,
    required this.year,
    required this.description,
    required this.totalCopies,
    required this.availableCopies,
    List<String>? waitlist,
  }) : waitlist = waitlist ?? [];

  bool get isAvailable => availableCopies > 0;
}

enum ReservationStatus {
  /// Član je na listi čekanja.
  waiting,

  /// Primjerak je odvojen i čeka da ga član preuzme.
  ready,
}

class Reservation {
  final String id;
  final String bookId;
  final String memberId;
  ReservationStatus status;
  final DateTime createdAt;

  /// Do kada se knjiga čuva (samo za status [ReservationStatus.ready]).
  DateTime? readyUntil;

  Reservation({
    required this.id,
    required this.bookId,
    required this.memberId,
    required this.status,
    required this.createdAt,
    this.readyUntil,
  });
}

class Loan {
  final String id;
  final String bookId;
  final String memberId;
  final DateTime issuedAt;
  DateTime dueDate;
  int extensions;
  DateTime? returnedAt;
  String? note;

  Loan({
    required this.id,
    required this.bookId,
    required this.memberId,
    required this.issuedAt,
    required this.dueDate,
    this.extensions = 0,
    this.returnedAt,
    this.note,
  });

  bool get isActive => returnedAt == null;
}

enum SuggestionStatus { pending, approved, ordered, rejected }

class Suggestion {
  final String id;
  final String title;
  final String author;
  final String createdBy;
  final DateTime createdAt;
  final Set<String> supporters;
  SuggestionStatus status;
  String? librarianNote;

  Suggestion({
    required this.id,
    required this.title,
    required this.author,
    required this.createdBy,
    required this.createdAt,
    Set<String>? supporters,
    this.status = SuggestionStatus.pending,
    this.librarianNote,
  }) : supporters = supporters ?? {};
}

enum NotificationKind { ready, reminder, returned, suggestion, info }

class AppNotification {
  final String id;
  final NotificationKind kind;
  final String title;
  final String body;
  final DateTime time;
  final String? bookId;
  bool read;

  AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.time,
    this.bookId,
    this.read = false,
  });
}
