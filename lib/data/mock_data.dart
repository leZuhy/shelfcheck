import '../models/models.dart';
import 'library_store.dart';

/// Izmišljeni (demo) podaci za prototip. Knjige su stvarni naslovi,
/// a članovi, posudbe i prijedlozi su primjeri za demonstraciju toka.
class MockData {
  static void seed(LibraryStore s) {
    final now = DateTime.now();
    DateTime days(int d) => now.add(Duration(days: d));

    // --- Članovi ---
    s.members.addAll(const [
      Member(id: 'm1', fullName: 'Amar Beganović', cardNumber: 'SC-000142'),
      Member(id: 'm2', fullName: 'Lejla Hodžić', cardNumber: 'SC-000087'),
      Member(id: 'm3', fullName: 'Kenan Mujić', cardNumber: 'SC-000215'),
      Member(id: 'm4', fullName: 'Selma Karić', cardNumber: 'SC-000033'),
      Member(id: 'm5', fullName: 'Haris Delić', cardNumber: 'SC-000198'),
    ]);
    s.currentMember = s.members.first;

    // --- Knjige ---
    s.books.addAll([
      Book(
        id: 'b1',
        title: 'Na Drini ćuprija',
        author: 'Ivo Andrić',
        genre: 'Lektira',
        year: 1945,
        totalCopies: 6,
        availableCopies: 2,
        description:
            'Hronika višegradskog mosta i ljudi koji su kroz četiri stoljeća živjeli uz njega.',
      ),
      Book(
        id: 'b2',
        title: 'Derviš i smrt',
        author: 'Meša Selimović',
        genre: 'Lektira',
        year: 1966,
        totalCopies: 5,
        availableCopies: 1,
        description:
            'Šejh Ahmed Nurudin preispituje vjeru, vlast i pravdu nakon hapšenja brata.',
      ),
      Book(
        id: 'b3',
        title: 'Tvrđava',
        author: 'Meša Selimović',
        genre: 'Roman',
        year: 1970,
        totalCopies: 3,
        availableCopies: 0,
        waitlist: ['m4'],
        description:
            'Ahmet Šabo se vraća iz rata i pokušava sačuvati ljudskost u svijetu straha.',
      ),
      Book(
        id: 'b4',
        title: 'Prokleta avlija',
        author: 'Ivo Andrić',
        genre: 'Lektira',
        year: 1954,
        totalCopies: 4,
        availableCopies: 3,
        description:
            'Priča o istanbulskom zatvoru i sudbinama ljudi koji se u njemu susreću.',
      ),
      Book(
        id: 'b5',
        title: '1984',
        author: 'George Orwell',
        genre: 'Roman',
        year: 1949,
        totalCopies: 4,
        availableCopies: 0,
        waitlist: ['m2', 'm3', 'm5'],
        description:
            'Distopija o državi koja nadzire svaki korak i misao svojih građana.',
      ),
      Book(
        id: 'b6',
        title: 'Mali princ',
        author: 'Antoine de Saint-Exupéry',
        genre: 'Lektira',
        year: 1943,
        totalCopies: 5,
        availableCopies: 4,
        description:
            'Pilot u pustinji upoznaje dječaka s druge planete i uči šta je zaista važno.',
      ),
      Book(
        id: 'b7',
        title: 'Zločin i kazna',
        author: 'Fjodor Dostojevski',
        genre: 'Roman',
        year: 1866,
        totalCopies: 3,
        availableCopies: 1,
        description:
            'Student Raskoljnikov počini ubistvo i bori se s posljedicama u vlastitoj savjesti.',
      ),
      Book(
        id: 'b8',
        title: 'Hobit',
        author: 'J. R. R. Tolkien',
        genre: 'Fantastika',
        year: 1937,
        totalCopies: 3,
        availableCopies: 0,
        description:
            'Bilbo Baggins kreće na nepredviđeno putovanje sa patuljcima i čarobnjakom.',
      ),
      Book(
        id: 'b9',
        title: 'Harry Potter i Kamen mudraca',
        author: 'J. K. Rowling',
        genre: 'Fantastika',
        year: 1997,
        totalCopies: 4,
        availableCopies: 0,
        waitlist: ['m3', 'm2'],
        description:
            'Dječak saznaje da je čarobnjak i počinje školovanje u Hogwartsu.',
      ),
      Book(
        id: 'b10',
        title: 'Ubiti pticu rugalicu',
        author: 'Harper Lee',
        genre: 'Roman',
        year: 1960,
        totalCopies: 2,
        availableCopies: 2,
        description:
            'Odrastanje u malom gradu na američkom jugu kroz oči djevojčice Scout.',
      ),
      Book(
        id: 'b11',
        title: 'Sapiens',
        author: 'Yuval Noah Harari',
        genre: 'Publicistika',
        year: 2011,
        totalCopies: 2,
        availableCopies: 1,
        description: 'Kratka historija čovječanstva od kamenog doba do danas.',
      ),
      Book(
        id: 'b12',
        title: 'Dizajn svakodnevnih stvari',
        author: 'Don Norman',
        genre: 'Stručna literatura',
        year: 1988,
        totalCopies: 2,
        availableCopies: 0,
        waitlist: ['m4', 'm1'],
        description:
            'Klasik o upotrebljivosti: zašto su neki predmeti laki, a neki teški za korištenje.',
      ),
      Book(
        id: 'b13',
        title: 'Čist kod',
        author: 'Robert C. Martin',
        genre: 'Stručna literatura',
        year: 2008,
        totalCopies: 3,
        availableCopies: 2,
        description: 'Principi pisanja čitljivog i održivog programskog koda.',
      ),
      Book(
        id: 'b14',
        title: 'Uvod u algoritme',
        author: 'Thomas H. Cormen',
        genre: 'Stručna literatura',
        year: 1990,
        totalCopies: 2,
        availableCopies: 1,
        description: 'Standardni univerzitetski udžbenik o algoritmima i strukturama podataka.',
      ),
      Book(
        id: 'b15',
        title: 'Alhemičar',
        author: 'Paulo Coelho',
        genre: 'Roman',
        year: 1988,
        totalCopies: 3,
        availableCopies: 3,
        description:
            'Mladi pastir Santiago putuje u potrazi za blagom i vlastitom sudbinom.',
      ),
      Book(
        id: 'b16',
        title: 'Proces',
        author: 'Franz Kafka',
        genre: 'Roman',
        year: 1925,
        totalCopies: 2,
        availableCopies: 1,
        description:
            'Josef K. je uhapšen, a niko mu ne želi reći za šta je optužen.',
      ),
    ]);

    // --- Rezervacije ---
    s.reservations.addAll([
      // Član m1: Hobit spreman za preuzimanje
      Reservation(
        id: 'r1',
        bookId: 'b8',
        memberId: 'm1',
        status: ReservationStatus.ready,
        createdAt: days(-1),
        readyUntil: days(2),
      ),
      // Član m1 je 2. na listi za "Dizajn svakodnevnih stvari"
      Reservation(
        id: 'r2',
        bookId: 'b12',
        memberId: 'm1',
        status: ReservationStatus.waiting,
        createdAt: days(-4),
      ),
      Reservation(
        id: 'r3',
        bookId: 'b12',
        memberId: 'm4',
        status: ReservationStatus.waiting,
        createdAt: days(-6),
      ),
      Reservation(
        id: 'r4',
        bookId: 'b3',
        memberId: 'm4',
        status: ReservationStatus.waiting,
        createdAt: days(-3),
      ),
      Reservation(
        id: 'r5',
        bookId: 'b8',
        memberId: 'm2',
        status: ReservationStatus.ready,
        createdAt: days(-2),
        readyUntil: days(1),
      ),
      Reservation(
        id: 'r6',
        bookId: 'b1',
        memberId: 'm5',
        status: ReservationStatus.ready,
        createdAt: days(-1),
        readyUntil: days(2),
      ),
    ]);
    // Liste čekanja koje imaju rezervacije u gornjoj listi
    for (final id in ['m2', 'm3', 'm5']) {
      s.reservations.add(Reservation(
          id: 'r-b5-$id',
          bookId: 'b5',
          memberId: id,
          status: ReservationStatus.waiting,
          createdAt: days(-5)));
    }
    for (final id in ['m3', 'm2']) {
      s.reservations.add(Reservation(
          id: 'r-b9-$id',
          bookId: 'b9',
          memberId: id,
          status: ReservationStatus.waiting,
          createdAt: days(-5)));
    }

    // --- Posudbe ---
    s.loans.addAll([
      // m1: rok uskoro ističe (podsjetnik)
      Loan(
        id: 'l1',
        bookId: 'b2',
        memberId: 'm1',
        issuedAt: days(-19),
        dueDate: days(2),
      ),
      // m1: ima vremena, već jednom produženo
      Loan(
        id: 'l2',
        bookId: 'b13',
        memberId: 'm1',
        issuedAt: days(-20),
        dueDate: days(15),
        extensions: 1,
      ),
      // m1: posudba knjige na koju drugi čekaju (ne može se produžiti)
      Loan(
        id: 'l3',
        bookId: 'b5',
        memberId: 'm1',
        issuedAt: days(-10),
        dueDate: days(11),
      ),
      // m1: historija
      Loan(
        id: 'l4',
        bookId: 'b6',
        memberId: 'm1',
        issuedAt: days(-60),
        dueDate: days(-39),
        returnedAt: days(-41),
      ),
      Loan(
        id: 'l5',
        bookId: 'b7',
        memberId: 'm1',
        issuedAt: days(-120),
        dueDate: days(-99),
        returnedAt: days(-95),
      ),
      // drugi članovi – neki kasne
      Loan(id: 'l6', bookId: 'b3', memberId: 'm2', issuedAt: days(-30), dueDate: days(-9)),
      Loan(id: 'l7', bookId: 'b9', memberId: 'm4', issuedAt: days(-25), dueDate: days(-4)),
      Loan(id: 'l8', bookId: 'b12', memberId: 'm3', issuedAt: days(-22), dueDate: days(-1)),
      Loan(id: 'l9', bookId: 'b12', memberId: 'm5', issuedAt: days(-5), dueDate: days(16)),
      Loan(id: 'l10', bookId: 'b5', memberId: 'm4', issuedAt: days(-8), dueDate: days(13)),
      Loan(id: 'l11', bookId: 'b8', memberId: 'm3', issuedAt: days(-12), dueDate: days(9)),
      Loan(id: 'l12', bookId: 'b9', memberId: 'm5', issuedAt: days(-14), dueDate: days(7)),
    ]);

    // --- Prijedlozi nabavke ---
    s.suggestions.addAll([
      Suggestion(
        id: 's1',
        title: 'Atomske navike',
        author: 'James Clear',
        createdBy: 'm2',
        createdAt: days(-12),
        supporters: {'m2', 'm3', 'm4', 'm5'},
        status: SuggestionStatus.approved,
      ),
      Suggestion(
        id: 's2',
        title: 'Dina',
        author: 'Frank Herbert',
        createdBy: 'm3',
        createdAt: days(-6),
        supporters: {'m3', 'm5'},
      ),
      Suggestion(
        id: 's3',
        title: 'Pragmatični programer',
        author: 'Andrew Hunt, David Thomas',
        createdBy: 'm1',
        createdAt: days(-3),
        supporters: {'m1'},
      ),
      Suggestion(
        id: 's4',
        title: 'Gospodar prstenova',
        author: 'J. R. R. Tolkien',
        createdBy: 'm5',
        createdAt: days(-20),
        supporters: {'m5', 'm2', 'm1'},
        status: SuggestionStatus.ordered,
        librarianNote: 'Stiže početkom sljedećeg mjeseca',
      ),
    ]);

    // --- Obavijesti za m1 ---
    s.notifications.addAll([
      AppNotification(
        id: 'n1',
        kind: NotificationKind.reminder,
        title: 'Rok za vraćanje uskoro ističe',
        body: '„Derviš i smrt“ treba vratiti za 2 dana. Možeš i produžiti rok.',
        time: now.subtract(const Duration(hours: 3)),
        bookId: 'b2',
      ),
      AppNotification(
        id: 'n2',
        kind: NotificationKind.ready,
        title: 'Knjiga je spremna za preuzimanje',
        body: '„Hobit“ te čeka na šalteru još 2 dana.',
        time: now.subtract(const Duration(days: 1)),
        bookId: 'b8',
      ),
      AppNotification(
        id: 'n3',
        kind: NotificationKind.suggestion,
        title: 'Tvoj prijedlog je naručen',
        body: '„Gospodar prstenova“ stiže početkom sljedećeg mjeseca.',
        time: now.subtract(const Duration(days: 4)),
        read: true,
      ),
    ]);
  }
}
