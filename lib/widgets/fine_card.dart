class Fine {
  final int id;
  final int userId;
  final int bookId;
  final int amount;
  final bool isPaid;

  Fine({
    required this.id,
    required this.userId,
    required this.bookId,
    required this.amount,
    required this.isPaid,
  });

  factory Fine.fromJson(Map<String, dynamic> json) {
    return Fine(
      id: json['id'],
      userId: json['user_id'],
      bookId: json['book_id'],
      amount: json['amount'],
      isPaid: json['is_paid'],
    );
  }
}
