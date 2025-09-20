class ExpenseModel {
  String id;
  String title;
  double amount;
  String category;
  DateTime date;
  String? note;
  String userId;

  ExpenseModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.note,
    required this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
      'note': note,
      'userId': userId,
    };
  }

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    return ExpenseModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      category: map['category'] ?? '',
      date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
      note: map['note'],
      userId: map['userId'] ?? '',
    );
  }

  @override
  String toString() {
    return 'ExpenseModel(id: $id, title: $title, amount: $amount, category: $category, date: $date)';
  }
}
