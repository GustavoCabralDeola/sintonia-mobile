import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sintonia_mobile/features/conversations/models/conversation_session.dart';
import 'package:sintonia_mobile/features/conversations/services/conversations_service.dart';

class ConversationsController extends ChangeNotifier {
  ConversationsController({required this.service});

  final ConversationsService service;

  List<ConversationSession> sessions = [];
  ConversationStatus? selectedStatus;
  String searchQuery = '';
  String? errorMessage;
  bool isLoading = false;
  bool isUsingDemoData = false;
  bool isHumanSupportSelected = false;

  int get transferredCount => countFor(ConversationStatus.transferred);

  bool get canOpenHumanSupport => transferredCount > 0;

  int countFor(ConversationStatus? status) {
    if (status == null) return sessions.length;
    return sessions.where((session) => session.status == status).length;
  }

  List<ConversationSession> get visibleSessions {
    final query = searchQuery.trim().toLowerCase();
    final statusFilter = isHumanSupportSelected
        ? ConversationStatus.transferred
        : selectedStatus;
    return sessions
        .where((session) {
          final matchesStatus =
              statusFilter == null || session.status == statusFilter;
          final matchesQuery =
              query.isEmpty ||
              session.customerName.toLowerCase().contains(query) ||
              session.lastMessage.toLowerCase().contains(query);
          return matchesStatus && matchesQuery;
        })
        .toList(growable: false);
  }

  void selectStatus(ConversationStatus? status) {
    selectedStatus = status;
    if (status != ConversationStatus.transferred) {
      isHumanSupportSelected = false;
    }
    notifyListeners();
  }

  void selectHumanSupport(bool selected) {
    if (selected && !canOpenHumanSupport) return;
    isHumanSupportSelected = selected;
    notifyListeners();
  }

  void setSearchQuery(String value) {
    searchQuery = value;
    notifyListeners();
  }

  Future<void> loadSessions() async {
    if (!service.isConfigured) {
      final now = DateTime.now();
      sessions = [
        ConversationSession(
          sessionId: 'demo-mariana',
          customerName: 'Mariana Alves',
          lastMessage: 'Dá para fazer uma demonstração amanhã às 10h?',
          updatedAt: now.subtract(Duration(minutes: 12)),
          status: ConversationStatus.transferred,
          unreadCount: 2,
          team: 'Suporte Técnico Humano',
          protocol: '#148203',
        ),
        ConversationSession(
          sessionId: 'demo-lucas',
          customerName: 'Lucas Ferreira',
          lastMessage: 'Obrigado pelo retorno!',
          updatedAt: now.subtract(Duration(minutes: 24)),
          status: ConversationStatus.queue,
          unreadCount: 1,
          team: 'Suporte',
          protocol: '#148204',
        ),
        ConversationSession(
          sessionId: 'demo-camila',
          customerName: 'Camila Rocha',
          lastMessage: 'Consegui acessar, obrigada.',
          updatedAt: now.subtract(Duration(minutes: 38)),
          status: ConversationStatus.unresolved,
          unreadCount: 0,
          team: 'Comercial',
          protocol: '#148205',
        ),
        ConversationSession(
          sessionId: 'demo-rafael',
          customerName: 'Rafael Souza',
          lastMessage: 'Atendimento finalizado.',
          updatedAt: now.subtract(Duration(hours: 2)),
          status: ConversationStatus.resolved,
          unreadCount: 0,
          team: 'Financeiro',
          protocol: '#148206',
        ),
        ConversationSession(
          sessionId: 'demo-beatriz',
          customerName: 'Beatriz Lima',
          lastMessage: 'Pode me ajudar com essa solicitação?',
          updatedAt: now.subtract(Duration(minutes: 50)),
          status: ConversationStatus.expired,
          unreadCount: 0,
          team: 'Comercial',
          protocol: '#148207',
        ),
        ConversationSession(
          sessionId: 'demo-pedro',
          customerName: 'Pedro Santos',
          lastMessage: 'Preciso falar com uma pessoa do suporte.',
          updatedAt: now.subtract(Duration(minutes: 8)),
          status: ConversationStatus.transferred,
          unreadCount: 1,
          team: 'Suporte Técnico Humano',
          protocol: '#148208',
        ),
      ];
      isUsingDemoData = true;
      errorMessage = null;
      notifyListeners();
      return;
    }

    isUsingDemoData = false;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      sessions = await service.fetchSessions();
    } on DioException catch (error) {
      errorMessage = error.message == null
          ? 'Não foi possível carregar as conversas.'
          : 'Não foi possível carregar as conversas: ${error.message}';
    } on FormatException catch (error) {
      errorMessage = 'Resposta inválida da API: ${error.message}';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
