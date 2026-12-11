import 'package:dio/dio.dart';
import 'package:sintonia_mobile/features/contacts/models/contact.dart';

/// Agenda do app: GET/POST /api/v1/contacts e DELETE /api/v1/contacts/{id}.
class ContactsService {
  ContactsService({required this.dio}) : _useMockData = false;

  ContactsService.mock() : dio = null, _useMockData = true;

  static final List<Contact> _mockContacts = [
    Contact(id: 1, name: 'Gustavo', phone: '5547999561612'),
    Contact(
      id: 2,
      name: 'Beatriz Lima',
      email: 'beatriz.lima@example.com',
      phone: '5511998765432',
    ),
    Contact(
      id: 3,
      name: 'Camila Rocha',
      email: 'camila.rocha@example.com',
      phone: '5548998765432',
    ),
    Contact(
      id: 4,
      name: 'Lucas Martins',
      email: 'lucas.martins@example.com',
      phone: '5521998765432',
    ),
    Contact(
      id: 5,
      name: 'Mariana Costa',
      email: 'mariana.costa@example.com',
      phone: '5531998765432',
    ),
  ];
  static int _nextMockId = 6;

  final Dio? dio;
  final bool _useMockData;

  Future<List<Contact>> fetch() async {
    if (_useMockData) return List.unmodifiable(_mockContacts);
    final response = await dio!.get<List<dynamic>>('contacts');
    return (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(Contact.fromApi)
        .toList(growable: false);
  }

  Future<Contact> create(Contact contact) async {
    if (_useMockData) {
      final saved = Contact(
        id: _nextMockId++,
        name: contact.name,
        email: contact.email,
        phone: contact.phone,
      );
      _mockContacts.add(saved);
      return saved;
    }
    final response = await dio!.post<Map<String, dynamic>>(
      'contacts',
      data: {
        'name': contact.name,
        if (contact.email.isNotEmpty) 'email': contact.email,
        if (contact.phone != null) 'phone': contact.phone,
      },
    );
    return Contact.fromApi(response.data ?? const {});
  }

  Future<void> delete(int id) async {
    if (_useMockData) {
      _mockContacts.removeWhere((contact) => contact.id == id);
      return;
    }
    await dio!.delete<void>('contacts/$id');
  }

  /// Mapa WhatsApp (dígitos) → nome, para exibir nos protocolos.
  static Map<String, String> namesByPhone(List<Contact> contacts) {
    final names = <String, String>{};
    for (final contact in contacts) {
      final phone = contact.phone;
      if (phone == null) continue;
      final digits = phone.replaceAll(RegExp(r'\D'), '');
      names[digits] = contact.name;
      if (digits.startsWith('55') && digits.length == 13) {
        names['55${digits.substring(2, 4)}${digits.substring(5)}'] =
            contact.name;
      } else if (digits.startsWith('55') && digits.length == 12) {
        names['55${digits.substring(2, 4)}9${digits.substring(4)}'] =
            contact.name;
      }
    }
    return names;
  }
}
