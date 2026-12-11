class Contact {
  Contact({required this.name, required this.email});

  final String name;
  final String email;

  String get initials {
    final names = name.trim().split(RegExp(r'\s+'));
    if (names.length == 1) return names.first.substring(0, 1).toUpperCase();
    return '${names.first.substring(0, 1)}${names.last.substring(0, 1)}'
        .toUpperCase();
  }
}
