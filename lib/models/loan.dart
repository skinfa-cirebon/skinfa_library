import 'package:flutter/material.dart';
import 'book.dart';

/// Enum untuk status peminjaman
enum LoanStatus {
  active('Aktif', Icons.check_circle, Colors.green),
  overdue('Terlambat', Icons.warning, Colors.red),
  returned('Dikembalikan', Icons.done_all, Colors.blue),
  reserved('Dipesan', Icons.access_time, Colors.orange),
  cancelled('Dibatalkan', Icons.cancel, Colors.grey);

  final String displayName;
  final IconData icon;
  final Color color;

  const LoanStatus(this.displayName, this.icon, this.color);
}

/// Enum untuk tipe peminjaman
enum LoanType {
  physical('Fisik', Icons.book),
  digital('Digital', Icons.laptop),
  extended('Perpanjangan', Icons.update);

  final String displayName;
  final IconData icon;

  const LoanType(this.displayName, this.icon);
}

/// Model utama untuk data peminjaman
class Loan {
  final String id;
  final String loanNumber;
  final Book book;
  final String userId;
  final String userName;
  final DateTime loanDate;
  final DateTime dueDate;
  DateTime? returnDate;
  final LoanStatus status;
  final LoanType type;
  final int renewalCount;
  final double? fineAmount;
  final String? fineReason;
  final DateTime? finePaidDate;
  final String? notes;

  Loan({
    required this.id,
    required this.loanNumber,
    required this.book,
    required this.userId,
    required this.userName,
    required this.loanDate,
    required this.dueDate,
    this.returnDate,
    required this.status,
    this.type = LoanType.physical,
    this.renewalCount = 0,
    this.fineAmount,
    this.fineReason,
    this.finePaidDate,
    this.notes,
  });

  /// Factory constructor dari JSON
  factory Loan.fromJson(Map<String, dynamic> json, Book book) {
    return Loan(
      id: json['id'] ?? '',
      loanNumber: json['loanNumber'] ?? '',
      book: book,
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      loanDate: DateTime.parse(json['loanDate']),
      dueDate: DateTime.parse(json['dueDate']),
      returnDate: json['returnDate'] != null 
          ? DateTime.parse(json['returnDate']) 
          : null,
      status: _parseStatus(json['status'] ?? 'active'),
      type: _parseType(json['type'] ?? 'physical'),
      renewalCount: json['renewalCount'] ?? 0,
      fineAmount: json['fineAmount']?.toDouble(),
      fineReason: json['fineReason'],
      finePaidDate: json['finePaidDate'] != null 
          ? DateTime.parse(json['finePaidDate']) 
          : null,
      notes: json['notes'],
    );
  }

  /// Convert ke JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'loanNumber': loanNumber,
      'bookId': book.id,
      'userId': userId,
      'userName': userName,
      'loanDate': loanDate.toIso8601String(),
      'dueDate': dueDate.toIso8601String(),
      'returnDate': returnDate?.toIso8601String(),
      'status': status.name,
      'type': type.name,
      'renewalCount': renewalCount,
      'fineAmount': fineAmount,
      'fineReason': fineReason,
      'finePaidDate': finePaidDate?.toIso8601String(),
      'notes': notes,
    };
  }

  /// Hitung hari tersisa
  int get daysRemaining {
    final now = DateTime.now();
    final difference = dueDate.difference(now);
    return difference.inDays;
  }

  /// Cek apakah telat
  bool get isOverdue => daysRemaining < 0;

  /// Hitung denda berdasarkan hari keterlambatan
  double calculateFine({double dailyFineRate = 2000}) {
    if (status != LoanStatus.active || !isOverdue) return 0;
    
    final overdueDays = -daysRemaining;
    return overdueDays * dailyFineRate;
  }

  /// Dapatkan warna berdasarkan status
  Color get statusColor {
    if (isOverdue) return Colors.red;
    
    return switch (status) {
      LoanStatus.active => daysRemaining <= 3 
          ? Colors.orange 
          : Colors.green,
      LoanStatus.overdue => Colors.red,
      LoanStatus.returned => Colors.blue,
      LoanStatus.reserved => Colors.orange,
      LoanStatus.cancelled => Colors.grey,
    };
  }

  /// Dapatkan icon berdasarkan status
  IconData get statusIcon {
    return switch (status) {
      LoanStatus.active => isOverdue 
          ? Icons.warning 
          : Icons.check_circle,
      LoanStatus.overdue => Icons.warning,
      LoanStatus.returned => Icons.done_all,
      LoanStatus.reserved => Icons.access_time,
      LoanStatus.cancelled => Icons.cancel,
    };
  }

  /// Format tanggal untuk display
  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  /// Durasi peminjaman dalam hari
  int get loanDuration => dueDate.difference(loanDate).inDays;

  /// Dapatkan progress peminjaman (0-100)
  double get progressPercentage {
    if (status != LoanStatus.active) return 100;
    
    final totalDays = loanDuration;
    final passedDays = DateTime.now().difference(loanDate).inDays;
    
    if (passedDays >= totalDays) return 100;
    return (passedDays / totalDays * 100);
  }

  /// Cek apakah bisa diperpanjang
  bool get canRenew {
    if (status != LoanStatus.active) return false;
    if (isOverdue) return false;
    if (renewalCount >= 2) return false; // Maksimal 2x perpanjangan
    if (daysRemaining > 7) return false; // Minimal 7 hari sebelum due date
    
    return true;
  }

  /// Buat salinan dengan perubahan
  Loan copyWith({
    String? id,
    String? loanNumber,
    Book? book,
    String? userId,
    String? userName,
    DateTime? loanDate,
    DateTime? dueDate,
    DateTime? returnDate,
    LoanStatus? status,
    LoanType? type,
    int? renewalCount,
    double? fineAmount,
    String? fineReason,
    DateTime? finePaidDate,
    String? notes,
  }) {
    return Loan(
      id: id ?? this.id,
      loanNumber: loanNumber ?? this.loanNumber,
      book: book ?? this.book,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      loanDate: loanDate ?? this.loanDate,
      dueDate: dueDate ?? this.dueDate,
      returnDate: returnDate ?? this.returnDate,
      status: status ?? this.status,
      type: type ?? this.type,
      renewalCount: renewalCount ?? this.renewalCount,
      fineAmount: fineAmount ?? this.fineAmount,
      fineReason: fineReason ?? this.fineReason,
      finePaidDate: finePaidDate ?? this.finePaidDate,
      notes: notes ?? this.notes,
    );
  }

  @override
  String toString() {
    return 'Loan $loanNumber: ${book.title} (${status.displayName})';
  }
}

/// Model untuk data perpanjangan peminjaman
class LoanRenewal {
  final String id;
  final String loanId;
  final DateTime renewalDate;
  final DateTime newDueDate;
  final String processedBy;
  final String? reason;

  LoanRenewal({
    required this.id,
    required this.loanId,
    required this.renewalDate,
    required this.newDueDate,
    required this.processedBy,
    this.reason,
  });

  factory LoanRenewal.fromJson(Map<String, dynamic> json) {
    return LoanRenewal(
      id: json['id'] ?? '',
      loanId: json['loanId'] ?? '',
      renewalDate: DateTime.parse(json['renewalDate']),
      newDueDate: DateTime.parse(json['newDueDate']),
      processedBy: json['processedBy'] ?? '',
      reason: json['reason'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'loanId': loanId,
      'renewalDate': renewalDate.toIso8601String(),
      'newDueDate': newDueDate.toIso8601String(),
      'processedBy': processedBy,
      'reason': reason,
    };
  }
}

/// Model untuk data denda
class Fine {
  final String id;
  final String loanId;
  final String userId;
  final double amount;
  final String reason;
  final DateTime issuedDate;
  DateTime? paidDate;
  final String? paymentMethod;
  final String? transactionId;

  Fine({
    required this.id,
    required this.loanId,
    required this.userId,
    required this.amount,
    required this.reason,
    required this.issuedDate,
    this.paidDate,
    this.paymentMethod,
    this.transactionId,
  });

  bool get isPaid => paidDate != null;

  factory Fine.fromJson(Map<String, dynamic> json) {
    return Fine(
      id: json['id'] ?? '',
      loanId: json['loanId'] ?? '',
      userId: json['userId'] ?? '',
      amount: json['amount']?.toDouble() ?? 0,
      reason: json['reason'] ?? '',
      issuedDate: DateTime.parse(json['issuedDate']),
      paidDate: json['paidDate'] != null 
          ? DateTime.parse(json['paidDate']) 
          : null,
      paymentMethod: json['paymentMethod'],
      transactionId: json['transactionId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'loanId': loanId,
      'userId': userId,
      'amount': amount,
      'reason': reason,
      'issuedDate': issuedDate.toIso8601String(),
      'paidDate': paidDate?.toIso8601String(),
      'paymentMethod': paymentMethod,
      'transactionId': transactionId,
    };
  }

  Fine copyWith({
    String? id,
    String? loanId,
    String? userId,
    double? amount,
    String? reason,
    DateTime? issuedDate,
    DateTime? paidDate,
    String? paymentMethod,
    String? transactionId,
  }) {
    return Fine(
      id: id ?? this.id,
      loanId: loanId ?? this.loanId,
      userId: userId ?? this.userId,
      amount: amount ?? this.amount,
      reason: reason ?? this.reason,
      issuedDate: issuedDate ?? this.issuedDate,
      paidDate: paidDate ?? this.paidDate,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      transactionId: transactionId ?? this.transactionId,
    );
  }
}

/// Model untuk statistik peminjaman
class LoanStatistics {
  final int totalLoans;
  final int activeLoans;
  final int overdueLoans;
  final int returnedThisMonth;
  final double totalFines;
  final double paidFines;
  final Map<String, int> loansByCategory;
  final Map<String, int> monthlyTrend;

  LoanStatistics({
    required this.totalLoans,
    required this.activeLoans,
    required this.overdueLoans,
    required this.returnedThisMonth,
    required this.totalFines,
    required this.paidFines,
    required this.loansByCategory,
    required this.monthlyTrend,
  });

  /// Persentase pengembalian tepat waktu
  double get onTimeReturnRate {
    if (totalLoans == 0) return 0;
    return ((totalLoans - overdueLoans) / totalLoans * 100);
  }

  /// Persentase denda yang sudah dibayar
  double get finePaymentRate {
    if (totalFines == 0) return 0;
    return (paidFines / totalFines * 100);
  }

  factory LoanStatistics.fromJson(Map<String, dynamic> json) {
    return LoanStatistics(
      totalLoans: json['totalLoans'] ?? 0,
      activeLoans: json['activeLoans'] ?? 0,
      overdueLoans: json['overdueLoans'] ?? 0,
      returnedThisMonth: json['returnedThisMonth'] ?? 0,
      totalFines: json['totalFines']?.toDouble() ?? 0,
      paidFines: json['paidFines']?.toDouble() ?? 0,
      loansByCategory: Map<String, int>.from(json['loansByCategory'] ?? {}),
      monthlyTrend: Map<String, int>.from(json['monthlyTrend'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalLoans': totalLoans,
      'activeLoans': activeLoans,
      'overdueLoans': overdueLoans,
      'returnedThisMonth': returnedThisMonth,
      'totalFines': totalFines,
      'paidFines': paidFines,
      'loansByCategory': loansByCategory,
      'monthlyTrend': monthlyTrend,
    };
  }
}

/// Helper functions
LoanStatus _parseStatus(String status) {
  return switch (status.toLowerCase()) {
    'active' => LoanStatus.active,
    'overdue' => LoanStatus.overdue,
    'returned' => LoanStatus.returned,
    'reserved' => LoanStatus.reserved,
    'cancelled' => LoanStatus.cancelled,
    _ => LoanStatus.active,
  };
}

LoanType _parseType(String type) {
  return switch (type.toLowerCase()) {
    'digital' => LoanType.digital,
    'extended' => LoanType.extended,
    _ => LoanType.physical,
  };
}

/// Extension untuk DateTime
extension DateTimeExtension on DateTime {
  /// Format tanggal ke string Indonesia
  String toIndonesianDate() {
    const monthNames = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    
    return '$day ${monthNames[month - 1]} $year';
  }

  /// Format tanggal dan waktu ke string Indonesia
  String toIndonesianDateTime() {
    const monthNames = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    
    final hour = this.hour.toString().padLeft(2, '0');
    final minute = this.minute.toString().padLeft(2, '0');
    
    return '$day ${monthNames[month - 1]} $year, $hour:$minute';
  }
}