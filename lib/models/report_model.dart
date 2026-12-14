
enum ReportStatus { hilang, ditemukan, selesai }

extension ReportStatusX on ReportStatus {
  String get label {
    switch (this) {
      case ReportStatus.hilang:
        return 'Hilang';
      case ReportStatus.ditemukan:
        return 'Ditemukan';
      case ReportStatus.selesai:
        return 'Selesai';
    }
  }
}

class UserAccount {
  final String name;
  final String nim;
  final String whatsapp;

  const UserAccount({
    required this.name,
    required this.nim,
    required this.whatsapp,
  });

  String get initial => name.isNotEmpty ? name[0].toUpperCase() : '?';

  static const List<UserAccount> quickAccounts = [
    UserAccount(name: 'Andi', nim: '5053251004', whatsapp: '081234567890'),
    UserAccount(name: 'Sinta', nim: '5053251044', whatsapp: '081298765432'),
  ];
}

class ItemReport {
  final String id;
  final String title;
  final String category;
  final String location;
  final DateTime date;
  final String description;
  final ReportStatus status;
  final String reporterName;
  final String reporterNim;
  final String reporterWhatsapp;
  final String? imageUrl;

  const ItemReport({
    required this.id,
    required this.title,
    required this.category,
    required this.location,
    required this.date,
    required this.description,
    required this.status,
    required this.reporterName,
    required this.reporterNim,
    required this.reporterWhatsapp,
    this.imageUrl,
  });

  ItemReport copyWith({
    String? id,
    String? title,
    String? category,
    String? location,
    DateTime? date,
    String? description,
    ReportStatus? status,
    String? reporterName,
    String? reporterNim,
    String? reporterWhatsapp,
    String? imageUrl,
  }) {
    return ItemReport(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      location: location ?? this.location,
      date: date ?? this.date,
      description: description ?? this.description,
      status: status ?? this.status,
      reporterName: reporterName ?? this.reporterName,
      reporterNim: reporterNim ?? this.reporterNim,
      reporterWhatsapp: reporterWhatsapp ?? this.reporterWhatsapp,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  String get formattedDate {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final day = date.day.toString().padLeft(2, '0');
    final month = months[date.month - 1];
    return '$day $month ${date.year}';
  }
}