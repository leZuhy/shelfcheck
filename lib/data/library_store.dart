import 'package:flutter/foundation.dart';

import '../models/models.dart';
import 'mock_data.dart';

/// Rezultat akcije koju korisnik pokrene (rezervacija, produženje...).
/// [ok] govori da li je uspjelo, a [message] se prikazuje korisniku.
class ActionResult {
  final bool ok;
  final String message;
  const ActionResult(this.ok, this.message);
}

/// Centralno stanje aplikacije. Za prototip sve živi u memoriji.
/// Kad dođe backend, ove metode postaju pozivi API-ja.
class LibraryStore extends ChangeNotifier {
  LibraryStore() {
    MockData.seed(this);
  }

  // --- Pravila biblioteke ---
  static const int loanDays = 21;
  static const int extensionDays = 14;
  static const int maxExtensions = 2;
  static const int pickupDays = 3;
  static const int maxActiveReservations = 3;
  static const int reminderDaysBefore = 3;

  // --- Podaci ---
  final List<Member> members = [];
  final List<Book> books = [];
  final List<Reservation> reservations = [];
  final List<Loan> loans = [];
  final List<Suggestion> suggestions = [];
  final List<AppNotification> notifications = [];

  /// Prijavljeni član (prijava nije dio prototipa).
  late Member currentMember;

  /// Pristupačnost: veći tekst za starije korisnike.
  bool largeText = false;

  int _idCounter = 1000;
  String nextId(String prefix) => '$prefix${_idCounter++}';

  DateTime get now => DateTime.now();

  // ---------------------------------------------------------------------------
  // Pomoćni upiti
  // ---------------------------------------------------------------------------

  Book bookById(String id) => books.firstWhere((b) => b.id == id);
  Member memberById(String id) => members.firstWhere((m) => m.id == id);

  Member? memberByCard(String cardNumber) {
    final code = cardNumber.trim().toUpperCase();
    for (final m in members) {
      if (m.cardNumber.toUpperCase() == code) return m;
    }
    return null;
  }

  List<String> get genres {
    final set = <String>{};
    for (final b in books) {
      set.add(b.genre);
    }
    final list = set.toList()..sort();
    return list;
  }

  List<Book> searchBooks({
    String query = '',
    String? genre,
    bool onlyAvailable = false,
  }) {
    final q = _normalize(query);
    final result = books.where((b) {
      if (genre != null && b.genre != genre) return false;
      if (onlyAvailable && !b.isAvailable) return false;
      if (q.isEmpty) return true;
      return _normalize(b.title).contains(q) ||
          _normalize(b.author).contains(q);
    }).toList();
    result.sort((a, b) => a.title.compareTo(b.title));
    return result;
  }

  /// Prijedlozi tokom kucanja (naslovi i autori).
  List<String> autocomplete(String query) {
    final q = _normalize(query);
    if (q.length < 2) return [];
    final out = <String>{};
    for (final b in books) {
      if (_normalize(b.title).contains(q)) out.add(b.title);
      if (_normalize(b.author).contains(q)) out.add(b.author);
    }
    return out.take(5).toList();
  }

  static String _normalize(String s) {
    const map = {
      'č': 'c', 'ć': 'c', 'đ': 'dj', 'š': 's', 'ž': 'z',
    };
    var out = s.toLowerCase().trim();
    map.forEach((k, v) => out = out.replaceAll(k, v));
    return out;
  }

  Reservation? reservationFor(String bookId, [String? memberId]) {
    final mid = memberId ?? currentMember.id;
    for (final r in reservations) {
      if (r.bookId == bookId && r.memberId == mid) return r;
    }
    return null;
  }

  Loan? activeLoanFor(String bookId, [String? memberId]) {
    final mid = memberId ?? currentMember.id;
    for (final l in loans) {
      if (l.bookId == bookId && l.memberId == mid && l.isActive) return l;
    }
    return null;
  }

  /// Pozicija člana na listi čekanja (1 = prvi), ili null.
  int? waitlistPosition(String bookId, [String? memberId]) {
    final mid = memberId ?? currentMember.id;
    final i = bookById(bookId).waitlist.indexOf(mid);
    return i < 0 ? null : i + 1;
  }

  List<Reservation> myReservations(ReservationStatus status) => reservations
      .where((r) => r.memberId == currentMember.id && r.status == status)
      .toList()
    ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  List<Loan> myActiveLoans() => loans
      .where((l) => l.memberId == currentMember.id && l.isActive)
      .toList()
    ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

  List<Loan> myLoanHistory() => loans
      .where((l) => l.memberId == currentMember.id && !l.isActive)
      .toList()
    ..sort((a, b) => b.returnedAt!.compareTo(a.returnedAt!));

  List<Loan> activeLoansOf(String memberId) =>
      loans.where((l) => l.memberId == memberId && l.isActive).toList()
        ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

  List<Reservation> readyReservationsOf(String memberId) => reservations
      .where((r) => r.memberId == memberId && r.status == ReservationStatus.ready)
      .toList();

  List<Reservation> get allReadyReservations => reservations
      .where((r) => r.status == ReservationStatus.ready)
      .toList()
    ..sort((a, b) => a.readyUntil!.compareTo(b.readyUntil!));

  List<Loan> get overdueLoans => loans
      .where((l) => l.isActive && l.dueDate.isBefore(now))
      .toList()
    ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

  bool isOverdue(Loan l) => l.isActive && l.dueDate.isBefore(now);

  int get unreadCount => notifications.where((n) => !n.read).length;

  List<AppNotification> get sortedNotifications =>
      [...notifications]..sort((a, b) => b.time.compareTo(a.time));

  /// Može li se posudba produžiti? Vraća razlog ako ne može.
  String? extendBlockReason(Loan loan) {
    if (!loan.isActive) return 'Posudba je završena.';
    if (isOverdue(loan)) return 'Rok je prošao – knjigu treba vratiti.';
    if (loan.extensions >= maxExtensions) {
      return 'Iskorištena su sva produženja ($maxExtensions).';
    }
    if (bookById(loan.bookId).waitlist.isNotEmpty) {
      return 'Drugi članovi čekaju ovu knjigu.';
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Akcije člana
  // ---------------------------------------------------------------------------

  ActionResult reserve(String bookId) {
    final book = bookById(bookId);
    if (reservationFor(bookId) != null) {
      return const ActionResult(false, 'Već imaš rezervaciju za ovu knjigu.');
    }
    if (activeLoanFor(bookId) != null) {
      return const ActionResult(false, 'Ova knjiga je već kod tebe.');
    }
    final active = reservations.where((r) => r.memberId == currentMember.id);
    if (active.length >= maxActiveReservations) {
      return const ActionResult(false,
          'Možeš imati najviše $maxActiveReservations rezervacije odjednom.');
    }
    if (!book.isAvailable) {
      return const ActionResult(false,
          'Neko je upravo uzeo zadnji primjerak. Možeš stati na listu čekanja.');
    }
    book.availableCopies--;
    final r = Reservation(
      id: nextId('r'),
      bookId: bookId,
      memberId: currentMember.id,
      status: ReservationStatus.ready,
      createdAt: now,
      readyUntil: now.add(const Duration(days: pickupDays)),
    );
    reservations.add(r);
    _notify(
      NotificationKind.ready,
      'Knjiga je spremna za preuzimanje',
      '„${book.title}“ te čeka na šalteru do ${_date(r.readyUntil!)}.',
      bookId: bookId,
    );
    notifyListeners();
    return ActionResult(true, 'Rezervisano! Preuzmi do ${_date(r.readyUntil!)}.');
  }

  ActionResult joinWaitlist(String bookId) {
    final book = bookById(bookId);
    if (book.waitlist.contains(currentMember.id)) {
      return const ActionResult(false, 'Već si na listi čekanja.');
    }
    if (activeLoanFor(bookId) != null) {
      return const ActionResult(false, 'Ova knjiga je već kod tebe.');
    }
    book.waitlist.add(currentMember.id);
    reservations.add(Reservation(
      id: nextId('r'),
      bookId: bookId,
      memberId: currentMember.id,
      status: ReservationStatus.waiting,
      createdAt: now,
    ));
    notifyListeners();
    return ActionResult(true,
        'Na listi si. Tvoje mjesto: ${book.waitlist.length}. Javit ćemo ti kad knjiga bude slobodna.');
  }

  ActionResult cancelReservation(String reservationId) {
    final r = reservations.firstWhere((x) => x.id == reservationId);
    final book = bookById(r.bookId);
    reservations.remove(r);
    if (r.status == ReservationStatus.waiting) {
      book.waitlist.remove(r.memberId);
      notifyListeners();
      return const ActionResult(true, 'Izašao si sa liste čekanja.');
    }
    _releaseCopy(book);
    notifyListeners();
    return const ActionResult(true, 'Rezervacija je otkazana.');
  }

  /// Vraća otkazanu rezervaciju (za "Poništi" na snackbaru).
  void restoreReservation(Reservation r, {int? waitlistPosition}) {
    final book = bookById(r.bookId);
    if (r.status == ReservationStatus.waiting) {
      final i = ((waitlistPosition ?? book.waitlist.length + 1) - 1)
          .clamp(0, book.waitlist.length)
          .toInt();
      book.waitlist.insert(i, r.memberId);
    } else if (book.availableCopies > 0) {
      book.availableCopies--;
    } else {
      return; // primjerak je u međuvremenu dodijeljen nekom drugom
    }
    reservations.add(r);
    notifyListeners();
  }

  ActionResult extendLoan(String loanId) {
    final loan = loans.firstWhere((l) => l.id == loanId);
    final reason = extendBlockReason(loan);
    if (reason != null) return ActionResult(false, reason);
    loan.dueDate = loan.dueDate.add(const Duration(days: extensionDays));
    loan.extensions++;
    notifyListeners();
    return ActionResult(true, 'Rok je produžen do ${_date(loan.dueDate)}.');
  }

  ActionResult addSuggestion(String title, String author) {
    if (title.trim().isEmpty || author.trim().isEmpty) {
      return const ActionResult(false, 'Upiši naslov i autora.');
    }
    final dup = findSimilarSuggestion(title);
    if (dup != null) {
      return ActionResult(false, 'Prijedlog „${dup.title}“ već postoji – podrži ga.');
    }
    suggestions.add(Suggestion(
      id: nextId('s'),
      title: title.trim(),
      author: author.trim(),
      createdBy: currentMember.id,
      createdAt: now,
      supporters: {currentMember.id},
    ));
    notifyListeners();
    return const ActionResult(true, 'Hvala! Prijedlog je poslan biblioteci.');
  }

  Suggestion? findSimilarSuggestion(String title) {
    final q = _normalize(title);
    if (q.length < 3) return null;
    for (final s in suggestions) {
      final t = _normalize(s.title);
      if (t.contains(q) || q.contains(t)) return s;
    }
    return null;
  }

  Book? findBookByTitle(String title) {
    final q = _normalize(title);
    if (q.length < 3) return null;
    for (final b in books) {
      if (_normalize(b.title).contains(q)) return b;
    }
    return null;
  }

  void toggleSupport(String suggestionId) {
    final s = suggestions.firstWhere((x) => x.id == suggestionId);
    if (!s.supporters.remove(currentMember.id)) {
      s.supporters.add(currentMember.id);
    }
    notifyListeners();
  }

  void markAllRead() {
    for (final n in notifications) {
      n.read = true;
    }
    notifyListeners();
  }

  void markRead(String id) {
    notifications.firstWhere((n) => n.id == id).read = true;
    notifyListeners();
  }

  void setLargeText(bool value) {
    largeText = value;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Akcije bibliotekara
  // ---------------------------------------------------------------------------

  ActionResult issueReservation(String reservationId) {
    final r = reservations.firstWhere((x) => x.id == reservationId);
    if (r.status != ReservationStatus.ready) {
      return const ActionResult(false, 'Rezervacija nije spremna za izdavanje.');
    }
    reservations.remove(r);
    final loan = Loan(
      id: nextId('l'),
      bookId: r.bookId,
      memberId: r.memberId,
      issuedAt: now,
      dueDate: now.add(const Duration(days: loanDays)),
    );
    loans.add(loan);
    if (r.memberId == currentMember.id) {
      _notify(NotificationKind.info, 'Knjiga je izdana',
          '„${bookById(r.bookId).title}“ – rok za vraćanje je ${_date(loan.dueDate)}.',
          bookId: r.bookId);
    }
    notifyListeners();
    return ActionResult(true, 'Izdano. Rok za vraćanje: ${_date(loan.dueDate)}.');
  }

  /// Direktno izdavanje knjige sa police (bez rezervacije).
  ActionResult issueFromShelf(String bookId, String memberId) {
    final book = bookById(bookId);
    if (!book.isAvailable) {
      return const ActionResult(false, 'Nema slobodnih primjeraka na polici.');
    }
    book.availableCopies--;
    final loan = Loan(
      id: nextId('l'),
      bookId: bookId,
      memberId: memberId,
      issuedAt: now,
      dueDate: now.add(const Duration(days: loanDays)),
    );
    loans.add(loan);
    notifyListeners();
    return ActionResult(true, 'Izdano. Rok za vraćanje: ${_date(loan.dueDate)}.');
  }

  ActionResult returnLoan(String loanId, {String? note}) {
    final loan = loans.firstWhere((l) => l.id == loanId);
    if (!loan.isActive) {
      return const ActionResult(false, 'Knjiga je već vraćena.');
    }
    loan.returnedAt = now;
    if (note != null && note.trim().isNotEmpty) loan.note = note.trim();
    final book = bookById(loan.bookId);
    final daysLate = loan.returnedAt!.difference(loan.dueDate).inDays;
    if (loan.memberId == currentMember.id) {
      _notify(NotificationKind.returned, 'Knjiga je vraćena',
          '„${book.title}“ je evidentirana kao vraćena. Hvala!',
          bookId: book.id);
    }
    final next = _releaseCopy(book);
    notifyListeners();
    final lateText = daysLate > 0 ? ' Kasnila je $daysLate dana.' : '';
    final nextText =
        next != null ? ' Knjiga je odvojena za: ${next.fullName}.' : '';
    return ActionResult(true, 'Vraćeno.$lateText$nextText');
  }

  void setSuggestionStatus(String id, SuggestionStatus status, {String? note}) {
    final s = suggestions.firstWhere((x) => x.id == id);
    s.status = status;
    s.librarianNote = note;
    final supporters = s.supporters.contains(currentMember.id);
    if (supporters) {
      _notify(NotificationKind.suggestion, 'Promjena statusa prijedloga',
          '„${s.title}“: ${suggestionStatusLabel(status).toLowerCase()}'
              '${note != null && note.isNotEmpty ? ' – $note' : ''}.');
    }
    notifyListeners();
  }

  void sendReminder(String loanId) {
    final loan = loans.firstWhere((l) => l.id == loanId);
    if (loan.memberId == currentMember.id) {
      _notify(NotificationKind.reminder, 'Knjiga kasni',
          'Molimo vrati „${bookById(loan.bookId).title}“ što prije.',
          bookId: loan.bookId);
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Interno
  // ---------------------------------------------------------------------------

  /// Kad se primjerak oslobodi: ide prvom na listi čekanja ili nazad na policu.
  /// Vraća člana kome je knjiga dodijeljena (ako postoji).
  Member? _releaseCopy(Book book) {
    if (book.waitlist.isEmpty) {
      book.availableCopies++;
      return null;
    }
    final nextMemberId = book.waitlist.removeAt(0);
    final r = reservationFor(book.id, nextMemberId);
    final until = now.add(const Duration(days: pickupDays));
    if (r != null) {
      r.status = ReservationStatus.ready;
      r.readyUntil = until;
    } else {
      reservations.add(Reservation(
        id: nextId('r'),
        bookId: book.id,
        memberId: nextMemberId,
        status: ReservationStatus.ready,
        createdAt: now,
        readyUntil: until,
      ));
    }
    if (nextMemberId == currentMember.id) {
      _notify(NotificationKind.ready, 'Tvoja knjiga je stigla!',
          '„${book.title}“ je slobodna i čeka te na šalteru do ${_date(until)}.',
          bookId: book.id);
    }
    return memberById(nextMemberId);
  }

  void _notify(NotificationKind kind, String title, String body,
      {String? bookId}) {
    notifications.add(AppNotification(
      id: nextId('n'),
      kind: kind,
      title: title,
      body: body,
      time: now,
      bookId: bookId,
    ));
  }

  static String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}.';
}

String suggestionStatusLabel(SuggestionStatus s) {
  switch (s) {
    case SuggestionStatus.pending:
      return 'Na čekanju';
    case SuggestionStatus.approved:
      return 'Odobreno';
    case SuggestionStatus.ordered:
      return 'Naručeno';
    case SuggestionStatus.rejected:
      return 'Odbijeno';
  }
}

/// Jedna instanca stanja za cijelu aplikaciju (dovoljno za prototip).
final store = LibraryStore();
