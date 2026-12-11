class Contact {
  Contact({required this.name, required this.email, this.phone, this.id});

  final int? id;
  final String name;
  final String email;

  /// WhatsApp só com dígitos e DDI (ex.: 5547999990000). Liga o contato aos
  /// protocolos: o app mostra o nome no lugar do número.
  final String? phone;

  factory Contact.fromApi(Map<String, dynamic> json) {
    final name = json['name'];
    final email = json['email'];
    if (name is! String || email is! String) {
      throw const FormatException('Contato sem nome ou e-mail.');
    }
    final id = json['id'];
    final phone = json['phone'];
    return Contact(
      id: id is num ? id.toInt() : null,
      name: name,
      email: email,
      phone: phone is String && phone.isNotEmpty ? phone : null,
    );
  }

  String get initials {
    final names = name.trim().split(RegExp(r'\s+'));
    if (names.length == 1) return names.first.substring(0, 1).toUpperCase();
    return '${names.first.substring(0, 1)}${names.last.substring(0, 1)}'
        .toUpperCase();
  }
}
