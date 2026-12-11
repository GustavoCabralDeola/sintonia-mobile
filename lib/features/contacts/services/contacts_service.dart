import 'package:dio/dio.dart';
import 'package:sintonia_mobile/features/contacts/models/contact.dart';

/// Agenda do app: GET/POST /api/v1/contacts e DELETE /api/v1/contacts/{id}.
class ContactsService {
  ContactsService({required this.dio});

  final Dio dio;

  Future<List<Contact>> fetch() async {
    final response = await dio.get<List<dynamic>>('contacts');
    return (response.data ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(Contact.fromApi)
        .toList(growable: false);
  }

  Future<Contact> create(Contact contact) async {
    final response = await dio.post<Map<String, dynamic>>(
      'contacts',
      data: {
        'name': contact.name,
        'email': contact.email,
        if (contact.phone != null) 'phone': contact.phone,
      },
    );
    return Contact.fromApi(response.data ?? const {});
  }

  Future<void> delete(int id) => dio.delete<void>('contacts/$id');

  /// Mapa WhatsApp (dígitos) → nome, para exibir nos protocolos.
  static Map<String, String> namesByPhone(List<Contact> contacts) => {
    for (final c in contacts)
      if (c.phone != null) c.phone!: c.name,
  };
}
