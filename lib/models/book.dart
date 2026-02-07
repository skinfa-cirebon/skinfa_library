class Book {
  final String id;
  final String title;
  final String author;
  final String category;
  final String coverUrl;
  final int availableCopies;
  final double rating;
  final bool isFeatured;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.coverUrl,
    required this.availableCopies,
    this.rating = 0.0,
    this.isFeatured = false,
  });
}

class Loan {
  final String id;
  final Book book;
  final DateTime loanDate;
  final DateTime dueDate;
  final String status; // 'active', 'overdue', 'returned'

  Loan({
    required this.id,
    required this.book,
    required this.loanDate,
    required this.dueDate,
    required this.status,
  });

  int get daysRemaining => dueDate.difference(DateTime.now()).inDays;
}