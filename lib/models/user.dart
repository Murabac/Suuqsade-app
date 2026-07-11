class User {
  const User({
    required this.id,
    required this.phoneNumber,
    required this.name,
    required this.language,
    this.deliveryAddress,
  });

  final int id;
  final String phoneNumber;
  final String name;
  final String language;
  final String? deliveryAddress;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      phoneNumber: json['phone_number'] as String,
      name: json['name'] as String,
      language: json['language'] as String? ?? 'en',
      deliveryAddress: json['delivery_address'] as String?,
    );
  }

  Map<String, dynamic> toUpdateJson() => {
        if (name.isNotEmpty) 'name': name,
        'language': language,
        'delivery_address': deliveryAddress,
      };

  User copyWith({
    String? name,
    String? language,
    String? deliveryAddress,
  }) {
    return User(
      id: id,
      phoneNumber: phoneNumber,
      name: name ?? this.name,
      language: language ?? this.language,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
    );
  }
}
