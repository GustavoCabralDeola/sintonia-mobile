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

  int countFor(ConversationStatus? status) {
    if (status == null) return sessions.length;
    return sessions.where((session) => session.status == status).length;
  }

  List<ConversationSession> get visibleSessions {
    final query = searchQuery.trim().toLowerCase();
    return sessions
        .where((session) {
          final matchesStatus =
              selectedStatus == null || session.status == selectedStatus;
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
    notifyListeners();
  }

  void setSearchQuery(String value) {
    searchQuery = value;
    notifyListeners();
  }

  Future<void> loadSessions() async {
    if (!service.isConfigured) {
      errorMessage = 'Configure a URL do endpoint de conversas no service.';
      notifyListeners();
      return;
    }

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
