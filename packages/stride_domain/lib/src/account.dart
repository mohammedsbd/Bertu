class Account {
  const Account({required this.id, required this.name, this.email});

  factory Account.fromJson(Map<String, dynamic> json) => Account(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String?,
  );

  final String id;

  /// Empty for a guest who has not told us their name.
  final String name;

  /// Null for a guest.
  final String? email;

  bool get isGuest => email == null;

  Account copyWith({String? name}) =>
      Account(id: id, name: name ?? this.name, email: email);

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'email': email};
}
