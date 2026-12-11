import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/core/api/api_client.dart';
import 'package:sintonia_mobile/features/contacts/services/contacts_service.dart';
import 'package:sintonia_mobile/core/routes/app_route_paths.dart';
import 'package:sintonia_mobile/features/contacts/models/contact.dart';
import 'package:sintonia_mobile/features/contacts/widgets/contact_card.dart';
import 'package:sintonia_mobile/features/contacts/widgets/contact_form_dialog.dart';
import 'package:sintonia_mobile/features/contacts/widgets/contacts_search_field.dart';
import 'package:sintonia_mobile/shared/conversations/widgets/app_conversations_navigation_bar.dart';
import 'package:sintonia_mobile/shared/conversations/widgets/app_conversations_page_header.dart';
import 'package:sintonia_mobile/shared/widgets/app_colors.dart';

class ContactsPage extends StatefulWidget {
  ContactsPage({super.key});

  static final route = AppRoutePaths.contacts;

  @override
  State<ContactsPage> createState() => ContactsPageState();
}

class ContactsPageState extends State<ContactsPage> {
  final ContactsService _service = ContactsService.mock();
  List<Contact> contactsList = [];
  String searchQuery = '';
  String? errorMessage;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final contacts = await _service.fetch();
      if (!mounted) return;
      setState(() {
        contactsList = contacts.toList();
        errorMessage = null;
        isLoading = false;
      });
    } on DioException catch (error) {
      if (!mounted || error.response?.statusCode == 401) return;
      setState(() {
        isLoading = false;
        errorMessage = describeApiError(
          error,
          'Não foi possível carregar os contatos.',
        );
      });
    }
  }

  Future<void> _delete(Contact contact) async {
    final id = contact.id;
    if (id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Excluir contato?'),
        content: Text(contact.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await _service.delete(id);
      if (mounted) setState(() => contactsList.removeWhere((c) => c.id == id));
    } on DioException catch (error) {
      if (!mounted || error.response?.statusCode == 401) return;
      _notify(describeApiError(error, 'Não foi possível excluir o contato.'));
    }
  }

  void _notify(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  List<Contact> get visibleContacts {
    final query = searchQuery.trim().toLowerCase();
    return contactsList
        .where(
          (contact) =>
              contact.name.toLowerCase().contains(query) ||
              contact.email.toLowerCase().contains(query) ||
              (contact.phone?.contains(query) ?? false),
        )
        .toList()
      ..sort((first, second) => first.name.compareTo(second.name));
  }

  Future<void> addContact() async {
    final contact = await showDialog<Contact>(
      context: context,
      builder: (context) => ContactFormDialog(),
    );
    if (contact == null || !mounted) return;
    try {
      final saved = await _service.create(contact);
      if (mounted) setState(() => contactsList.add(saved));
    } on DioException catch (error) {
      if (!mounted || error.response?.statusCode == 401) return;
      _notify(describeApiError(error, 'Não foi possível salvar o contato.'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final contacts = visibleContacts;
    return Scaffold(
      backgroundColor: AppColors.deepViolet,
      body: SafeArea(
        bottom: false,
        child: DefaultTextStyle(
          style: TextStyle(fontFamily: 'Inter'),
          child: Column(
            children: [
              AppConversationsPageHeader(title: 'Contatos', bottomPadding: 12),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.whiteText,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(26),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(16, 17, 16, 17),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Agenda de contatos',
                                    style: TextStyle(
                                      color: AppColors.darkPurple,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    '${contactsList.length} contatos cadastrados',
                                    style: TextStyle(
                                      color: AppColors.mutedText,
                                      fontSize: 12,
                                    ),
                                  ),
                                  SizedBox(height: 3),
                                  Text(
                                    'Dados de demonstração',
                                    style: TextStyle(
                                      color: AppColors.mutedText,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: addContact,
                              icon: Icon(Icons.add, size: 17),
                              label: Text(
                                'Novo contato',
                                style: TextStyle(fontSize: 12),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.violet,
                                foregroundColor: AppColors.whiteText,
                                elevation: 0,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 13,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(13),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(14, 0, 14, 18),
                        child: ContactsSearchField(
                          onChanged: (value) =>
                              setState(() => searchQuery = value),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(16, 0, 16, 9),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Todos os contatos',
                                style: TextStyle(
                                  color: AppColors.darkPurple,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              'Nome: A–Z',
                              style: TextStyle(
                                color: AppColors.mutedText,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: isLoading
                            ? Center(child: CircularProgressIndicator())
                            : contacts.isEmpty
                            ? Center(
                                child: Text(
                                  errorMessage ?? 'Nenhum contato encontrado',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: AppColors.mutedText),
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: _load,
                                child: ListView.separated(
                                  padding: EdgeInsets.fromLTRB(14, 0, 14, 8),
                                  itemCount: contacts.length,
                                  separatorBuilder: (context, index) =>
                                      SizedBox(height: 8),
                                  itemBuilder: (context, index) => ContactCard(
                                    contact: contacts[index],
                                    colorIndex: index,
                                    onDelete: () => _delete(contacts[index]),
                                  ),
                                ),
                              ),
                      ),
                      AppConversationsNavigationBar(
                        bottomInset: MediaQuery.viewPaddingOf(context).bottom,
                        selectedLabel: 'Contatos',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
