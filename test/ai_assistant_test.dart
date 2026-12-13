import 'dart:async';
import 'dart:convert';

import 'package:bagsak_ani/models/ai_chat.dart';
import 'package:bagsak_ani/screens/assistant/ai_assistant_screen.dart';
import 'package:bagsak_ani/screens/home/home_screen.dart';
import 'package:bagsak_ani/screens/seller/seller_dashboard_screen.dart';
import 'package:bagsak_ani/services/ai_chat_controller.dart';
import 'package:bagsak_ani/services/ai_chat_service.dart';
import 'package:bagsak_ani/services/api_service.dart';
import 'package:bagsak_ani/services/auth_provider.dart';
import 'package:bagsak_ani/theme/app_colors.dart';
import 'package:bagsak_ani/theme/theme_controller.dart';
import 'package:bagsak_ani/widgets/ai_assistant_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'responsive_overflow_test.dart' show hostApp, installFakeImageHttp, kLongProfile;

Map<String, dynamic> replyJson(String text,
        {String conversationId = 'c-1',
        int messageId = 2,
        String status = 'answered',
        List<Map<String, dynamic>> sources = const [],
        List<Map<String, dynamic>> cards = const [],
        Map<String, dynamic>? clarification,
        String general = '',
        bool verified = true}) =>
    {
      'conversation_id': conversationId,
      'message_id': messageId,
      'status': status,
      'reply': text,
      'intent': 'help_docs',
      'verified': verified,
      'sources': sources,
      'cards': cards,
      'clarification': clarification,
      'general_information': general,
      'unsupported_reason': null,
      'tools_used': [],
      'data': [],
      'created_at': '2026-11-09T07:40:12Z',
    };

/// Scripted stand-in for the backend.
class FakeAiService extends AiChatService {
  FakeAiService() : super(api: ApiService());

  final List<({String message, String? conversationId})> sent = [];
  final List<FutureOr<AiChatReply> Function(String message)> replies = [];
  final List<String> deleted = [];
  List<AiConversationSummary> history = [];
  Map<String, List<AiChatMessage>> conversations = {};
  Object? loadError;

  void reply(Map<String, dynamic> json) => replies.add((_) => AiChatReply.fromJson(json));
  void fail(AiChatException error) => replies.add((_) => throw error);
  void wait(Completer<AiChatReply> completer) => replies.add((_) => completer.future);

  @override
  Future<AiChatReply> send(String message, {String? conversationId}) async {
    sent.add((message: message, conversationId: conversationId));
    final next = replies.isNotEmpty ? replies.removeAt(0) : (_) => AiChatReply.fromJson(replyJson('OK'));
    return await next(message);
  }

  /// Conversations per history page (the server uses 20).
  int historyPageSize = 20;
  final List<int> historyPagesRequested = [];
  final List<({String id, int? before})> messageRequests = [];
  final List<({String id, String title})> renamed = [];

  @override
  Future<AiConversationPage> listConversations({int page = 1}) async {
    historyPagesRequested.add(page);
    final start = (page - 1) * historyPageSize;
    final items = history.skip(start).take(historyPageSize).toList();
    return AiConversationPage(items: items, hasMore: start + historyPageSize < history.length);
  }

  /// Pages of 30, newest first, like the server; message ids are their index + 1.
  @override
  Future<AiMessagePage> loadMessages(String id, {int? before, int limit = 30}) async {
    messageRequests.add((id: id, before: before));
    if (loadError != null) throw loadError!;
    final all = conversations[id] ?? const <AiChatMessage>[];
    final end = before == null ? all.length : (before - 1).clamp(0, all.length);
    final start = (end - limit).clamp(0, end);
    return AiMessagePage(
      messages: all.sublist(start, end),
      hasMore: start > 0,
      nextBefore: start > 0 ? start + 1 : null,
    );
  }

  @override
  Future<AiConversationSummary> renameConversation(String id, String title) async {
    renamed.add((id: id, title: title));
    return AiConversationSummary(id: id, title: title, messageCount: 2, updatedAt: DateTime(2026, 11, 9));
  }

  @override
  Future<void> deleteConversation(String id) async => deleted.add(id);
}

/// [count] alternating messages "History n" (oldest first), for paging tests.
List<AiChatMessage> historyMessages(int count) => [
      for (var i = 0; i < count; i++)
        AiChatMessage(
          localId: 'server-${i + 1}',
          role: i.isEven ? AiMessageRole.user : AiMessageRole.assistant,
          text: 'History $i',
          createdAt: DateTime(2026, 11, 8, 9, i % 60),
        ),
    ];

Future<void> pumpChat(WidgetTester tester, FakeAiService service,
    {double width = 390, double height = 800, bool sellerMode = false}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = Size(width, height);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(hostApp(AiAssistantScreen(service: service, sellerMode: sellerMode)));
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> typeAndSend(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const ValueKey('ai-input')), text);
  await tester.pump();
  await tester.tap(find.byKey(const ValueKey('ai-send')));
  await tester.pump();
}

void main() {
  installFakeImageHttp();

  setUp(() {
    authProvider.debugSeedUserData(kLongProfile, mode: 'buyer');
  });

  // ── Service: real ApiService, fake HTTP ─────────────────────────────

  group('AiChatService', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({'auth_access_token': 'access-1', 'auth_refresh_token': 'refresh-1'});
    });

    test('posts to /api/ai/chat/ with the stored JWT and the conversation id', () async {
      late http.Request seen;
      final reply = await http.runWithClient(
        () => AiChatService(api: ApiService()).send('How do I pay?', conversationId: 'c-9'),
        () => MockClient((request) async {
          seen = request;
          return http.Response(jsonEncode(replyJson('Pay in cash.', sources: [
            {'type': 'knowledge_base', 'title': 'Help Center FAQ', 'section': 'Help Center FAQ > How do I pay?'}
          ])), 200, headers: {'content-type': 'application/json'});
        }),
      );
      expect(seen.method, 'POST');
      expect(seen.url.path, '/api/ai/chat/');
      expect(seen.url.toString(), startsWith(ApiService.baseUrl));
      expect(seen.headers['Authorization'], 'Bearer access-1');
      expect(jsonDecode(seen.body), {'message': 'How do I pay?', 'conversation_id': 'c-9'});
      expect(reply.conversationId, 'c-1');
      expect(reply.message.text, 'Pay in cash.');
      expect(reply.message.sources.single.label, 'Help Center FAQ');
    });

    test('an expired token is refreshed once by the existing ApiService flow', () async {
      final auths = <String?>[];
      final reply = await http.runWithClient(
        () => AiChatService(api: ApiService()).send('hi'),
        () => MockClient((request) async {
          if (request.url.path == '/api/auth/token/refresh/') {
            return http.Response(jsonEncode({'access': 'access-2'}), 200);
          }
          auths.add(request.headers['Authorization']);
          if (auths.length == 1) return http.Response(jsonEncode({'detail': 'Token expired'}), 401);
          return http.Response(jsonEncode(replyJson('Hello!')), 200);
        }),
      );
      expect(auths, ['Bearer access-1', 'Bearer access-2']);
      expect(reply.message.text, 'Hello!');
    });

    test('backend errors become safe, specific messages', () async {
      Future<AiChatException> failWith(int status, Object body) async {
        try {
          await http.runWithClient(() => AiChatService(api: ApiService()).send('hi'),
              () => MockClient((_) async => http.Response(jsonEncode(body), status)));
        } on AiChatException catch (error) {
          return error;
        }
        fail('expected an AiChatException');
      }

      final busy = await failWith(503, {'code': 'AI_BUSY', 'error': 'The assistant is busy. Please try again in a minute.'});
      expect((busy.code, busy.message, busy.retryable),
          ('AI_BUSY', 'The assistant is busy. Please try again in a minute.', true));
      final tooLong = await failWith(400, {'code': 'MESSAGE_TOO_LONG', 'error': 'Please keep your message under 1000 characters.'});
      expect((tooLong.code, tooLong.retryable), ('MESSAGE_TOO_LONG', false));
      final limited = await failWith(429, {'detail': 'Too many requests. Please try again later.'});
      expect(limited.code, 'RATE_LIMITED');
      final html = await failWith(502, '<html>Bad gateway</html>');
      expect(html.message, 'The assistant could not answer right now. Please try again.');
    });

    test('network failures are reported as retryable', () async {
      try {
        await http.runWithClient(() => AiChatService(api: ApiService()).send('hi'),
            () => MockClient((_) async => throw http.ClientException('Connection refused')));
        fail('expected an error');
      } on AiChatException catch (error) {
        expect((error.code, error.retryable), ('NETWORK', true));
      }
    });

    test('history pages, message pages, rename and delete use the conversation endpoints', () async {
      final requests = <String>[];
      final service = AiChatService(api: ApiService());
      await http.runWithClient(() async {
        final list = await service.listConversations(page: 2);
        expect((list.items.single.title, list.hasMore), ('Who sells mangoes?', true));
        final page = await service.loadMessages('c-1', before: 41);
        expect(page.messages.map((m) => m.role), [AiMessageRole.user, AiMessageRole.assistant]);
        expect(page.messages.last.cards.single.type, 'seller');
        expect((page.hasMore, page.nextBefore), (true, 11));
        final renamed = await service.renameConversation('c-1', 'Mangoes');
        expect(renamed.title, 'Mangoes');
        await service.deleteConversation('c-1');
      }, () => MockClient((request) async {
            requests.add('${request.method} ${request.url.path}?${request.url.query}'
                '${request.body.isEmpty ? '' : ' ${request.body}'}');
            if (request.method == 'DELETE') return http.Response('', 204);
            if (request.method == 'PATCH') {
              return http.Response(jsonEncode({'id': 'c-1', 'title': 'Mangoes', 'message_count': 2,
                'created_at': '2026-11-09T07:00:00Z', 'updated_at': '2026-11-09T07:40:00Z'}), 200);
            }
            if (request.url.path.endsWith('/messages/')) {
              return http.Response(jsonEncode({'conversation_id': 'c-1', 'has_more': true, 'next_before': 11,
                'results': [
                  {'id': 11, 'role': 'user', 'content': 'Who sells mangoes?', 'created_at': '2026-11-09T07:00:00Z'},
                  {'id': 12, 'role': 'assistant', 'content': 'Calinog Fruits.', 'status': 'answered',
                   'cards': [{'type': 'seller', 'id': 3}], 'sources': [], 'created_at': '2026-11-09T07:00:05Z'},
                ]}), 200);
            }
            return http.Response(jsonEncode({'count': 21, 'next': 'https://x/?page=3', 'results': [
              {'id': 'c-1', 'title': 'Who sells mangoes?', 'message_count': 2,
               'created_at': '2026-11-09T07:00:00Z', 'updated_at': '2026-11-09T07:40:00Z'}
            ]}), 200);
          }));
      expect(requests, [
        'GET /api/ai/conversations/?page=2',
        'GET /api/ai/conversations/c-1/messages/?limit=30&before=41',
        'PATCH /api/ai/conversations/c-1/? {"title":"Mangoes"}',
        'DELETE /api/ai/conversations/c-1/?',
      ]);
    });
  });

  // ── Controller ──────────────────────────────────────────────────────

  group('AiChatController', () {
    test('repeated sends while a reply is loading are ignored', () async {
      final service = FakeAiService();
      final completer = Completer<AiChatReply>();
      service.wait(completer);
      final chat = AiChatController(service: service);
      final first = chat.send('Who sells rice?');
      expect(await chat.send('Who sells rice?'), isFalse);
      expect(await chat.send('another'), isFalse);
      completer.complete(AiChatReply.fromJson(replyJson('Passi Harvest Co-op.')));
      await first;
      expect(service.sent.length, 1);
      expect(chat.messages.map((m) => m.text), ['Who sells rice?', 'Passi Harvest Co-op.']);
      expect(chat.conversationId, 'c-1');
    });

    test('follow-ups reuse the conversation id; empty and oversized messages are not sent', () async {
      final service = FakeAiService();
      final chat = AiChatController(service: service);
      await chat.send('one');
      await chat.send('two');
      expect(service.sent.map((s) => s.conversationId), [null, 'c-1']);
      expect(await chat.send('   '), isFalse);
      expect(await chat.send('x' * 1001), isFalse);
      expect(service.sent.length, 2);
    });

    test('a failed message can be retried without duplicating it', () async {
      final service = FakeAiService()
        ..fail(const AiChatException('Cannot connect to BagsakAni.', code: 'NETWORK'));
      final chat = AiChatController(service: service);
      await chat.send('Where is my order?');
      expect(chat.messages.single.isFailed, isTrue);
      expect(chat.messages.single.errorMessage, 'Cannot connect to BagsakAni.');
      await chat.retry(chat.messages.single);
      expect(chat.messages.length, 2);
      expect(chat.messages.first.isFailed, isFalse);
      expect(service.sent.map((s) => s.message), ['Where is my order?', 'Where is my order?']);
    });

    test('a vanished conversation continues in a new one', () async {
      final service = FakeAiService();
      final chat = AiChatController(service: service);
      await chat.send('first');
      service
        ..fail(const AiChatException('That conversation was not found.', code: 'CONVERSATION_NOT_FOUND'))
        ..reply(replyJson('Fresh start', conversationId: 'c-2'));
      await chat.send('second');
      expect(service.sent.map((s) => s.conversationId), [null, 'c-1', null]);
      expect(chat.conversationId, 'c-2');
      expect(chat.messages.last.text, 'Fresh start');
    });

    test('clearing deletes the conversation on the server', () async {
      final service = FakeAiService();
      final chat = AiChatController(service: service);
      await chat.send('hi');
      await chat.clearConversation();
      expect(service.deleted, ['c-1']);
      expect(chat.isEmpty, isTrue);
      expect(chat.conversationId, isNull);
    });
  });

  // ── Screen ──────────────────────────────────────────────────────────

  group('AiAssistantScreen', () {
    testWidgets('welcome screen with suggestions; a suggestion is sent', (tester) async {
      final service = FakeAiService()..reply(replyJson('Pay in cash when you receive your order.'));
      await pumpChat(tester, service);
      expect(find.byKey(const ValueKey('ai-welcome')), findsOneWidget);
      expect(find.text("Hi! I'm Anita 🌱"), findsOneWidget);
      expect(find.text(kBuyerSuggestions.first), findsOneWidget);
      await tester.ensureVisible(find.text('How do I pay?'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('How do I pay?'));
      await tester.pumpAndSettle();
      expect(service.sent.single.message, 'How do I pay?');
      expect(find.text('Pay in cash when you receive your order.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('seller mode offers store questions', (tester) async {
      await pumpChat(tester, FakeAiService(), sellerMode: true);
      expect(find.text(kSellerSuggestions.first), findsOneWidget);
      expect(find.text(kBuyerSuggestions.first), findsNothing);
    });

    testWidgets('an over-long message is kept, not cleared and dropped (BUG-3 regression)', (tester) async {
      final service = FakeAiService();
      await pumpChat(tester, service);
      final long = 'a' * 1001;
      await tester.enterText(find.byKey(const ValueKey('ai-input')), long);
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.send); // keyboard Send key
      await tester.tap(find.byKey(const ValueKey('ai-send')));
      await tester.pump();
      expect(service.sent, isEmpty);
      expect(tester.widget<TextField>(find.byKey(const ValueKey('ai-input'))).controller!.text, long);
      expect(find.textContaining('under 1000 characters'), findsOneWidget);
      // Shortening it lets it through.
      await tester.enterText(find.byKey(const ValueKey('ai-input')), 'a' * 1000);
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();
      expect(service.sent.single.message.length, 1000);
    });

    testWidgets('a burst of Send taps and Enter presses sends one message', (tester) async {
      final service = FakeAiService();
      final completer = Completer<AiChatReply>();
      service.wait(completer);
      await pumpChat(tester, service);
      await tester.enterText(find.byKey(const ValueKey('ai-input')), 'Who sells rice?');
      await tester.pump();
      for (var i = 0; i < 5; i++) {
        await tester.tap(find.byKey(const ValueKey('ai-send')), warnIfMissed: false);
        await tester.testTextInput.receiveAction(TextInputAction.send);
      }
      await tester.pump();
      completer.complete(AiChatReply.fromJson(replyJson('Passi Harvest Co-op.')));
      await tester.pumpAndSettle();
      expect(service.sent.length, 1);
      expect(find.text('Who sells rice?'), findsOneWidget);
    });

    testWidgets('loading shows the typing indicator and blocks a second send', (tester) async {
      final service = FakeAiService();
      final completer = Completer<AiChatReply>();
      service.wait(completer);
      await pumpChat(tester, service);
      await typeAndSend(tester, 'Who sells mangoes?');
      expect(find.byKey(const ValueKey('ai-typing')), findsOneWidget);
      expect(find.text('Who sells mangoes?'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('ai-input')), 'again');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('ai-send')));
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pump();
      expect(service.sent.length, 1);
      completer.complete(AiChatReply.fromJson(replyJson('Calinog Fruits sells mangoes.')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('ai-typing')), findsNothing);
      expect(find.text('Calinog Fruits sells mangoes.'), findsOneWidget);
    });

    testWidgets('sources, cards, general information and clarification options are shown', (tester) async {
      final service = FakeAiService()
        ..reply(replyJson('Tomato from Dingle Green Farm is ₱60.00 per kg.',
            sources: [
              {'type': 'marketplace_data', 'tool': 'search_products', 'as_of': '2026-11-09T15:40:00+08:00'},
              {'type': 'knowledge_base', 'title': 'Help Center FAQ', 'section': 'Help Center FAQ > How do I pay?'},
            ],
            cards: [{'type': 'product', 'id': 12}, {'type': 'seller', 'id': 3}],
            general: 'Store ripe tomatoes at room temperature.'))
        ..reply(replyJson('Which product?', status: 'clarification',
            clarification: {'question': 'Which product?', 'options': ['Rice', 'Mango']}))
        ..reply(replyJson('Mango is ₱120.00 per kg.'));
      await pumpChat(tester, service);
      await typeAndSend(tester, 'Cheapest tomatoes?');
      await tester.pumpAndSettle();
      expect(find.text('Marketplace data'), findsOneWidget);
      expect(find.text('Help Center FAQ'), findsOneWidget);
      expect(find.byKey(const ValueKey('ai-card-product-12')), findsOneWidget);
      expect(find.byKey(const ValueKey('ai-card-seller-3')), findsOneWidget);
      expect(find.text('General information · not BagsakAni data'), findsOneWidget);

      await tester.tap(find.text('Help Center FAQ'));
      await tester.pumpAndSettle();
      expect(find.text('Official BagsakAni help: Help Center FAQ > How do I pay?'), findsOneWidget);
      Navigator.of(tester.element(find.text('Official BagsakAni help: Help Center FAQ > How do I pay?'))).pop();
      await tester.pumpAndSettle();

      await typeAndSend(tester, 'How much is it?');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mango'));
      await tester.pumpAndSettle();
      expect(service.sent.last.message, 'Mango');
      expect(find.text('Mango is ₱120.00 per kg.'), findsOneWidget);
    });

    testWidgets('errors show the reason and retry works', (tester) async {
      final service = FakeAiService()
        ..fail(const AiChatException('The assistant is busy. Please try again in a minute.', code: 'AI_BUSY'))
        ..reply(replyJson('Here you go.'));
      await pumpChat(tester, service);
      await typeAndSend(tester, 'Top sellers?');
      await tester.pumpAndSettle();
      expect(find.text('The assistant is busy. Please try again in a minute.'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Here you go.'), findsOneWidget);
      expect(find.text('Top sellers?'), findsOneWidget); // retried in place, not duplicated
      expect(service.sent.length, 2);
    });

    testWidgets('clear conversation asks first, deletes, and returns to the welcome screen', (tester) async {
      final service = FakeAiService();
      await pumpChat(tester, service);
      await typeAndSend(tester, 'hi');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ai-clear')));
      await tester.pumpAndSettle();
      expect(find.text('Clear this conversation?'), findsOneWidget);
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();
      expect(service.deleted, ['c-1']);
      expect(find.byKey(const ValueKey('ai-welcome')), findsOneWidget);
    });

    testWidgets('history opens a saved conversation', (tester) async {
      final service = FakeAiService()
        ..history = [AiConversationSummary(id: 'c-7', title: 'Who sells mangoes?', messageCount: 2,
            updatedAt: DateTime(2026, 11, 8, 9))]
        ..conversations = {
          'c-7': [
            AiChatMessage(localId: 'a', role: AiMessageRole.user, text: 'Who sells mangoes?',
                createdAt: DateTime(2026, 11, 8, 9)),
            AiChatMessage(localId: 'b', role: AiMessageRole.assistant, text: 'Calinog Fruits sells mangoes.',
                createdAt: DateTime(2026, 11, 8, 9)),
          ]
        };
      await pumpChat(tester, service);
      await tester.tap(find.byKey(const ValueKey('ai-history')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ai-history-c-7')));
      await tester.pumpAndSettle();
      expect(find.text('Calinog Fruits sells mangoes.'), findsOneWidget);
      await typeAndSend(tester, 'Do they deliver?');
      await tester.pumpAndSettle();
      expect(service.sent.single.conversationId, 'c-7');
    });

    testWidgets('a conversation that fails to load offers retry', (tester) async {
      final service = FakeAiService()
        ..history = [AiConversationSummary(id: 'c-8', title: 'Old', messageCount: 2, updatedAt: DateTime(2026))]
        ..loadError = const AiChatException('Cannot connect to BagsakAni.', code: 'NETWORK');
      await pumpChat(tester, service);
      await tester.tap(find.byKey(const ValueKey('ai-history')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ai-history-c-8')));
      await tester.pumpAndSettle();
      expect(find.text("Couldn't open this conversation"), findsOneWidget);
      service.loadError = null;
      service.conversations = {'c-8': [AiChatMessage(localId: 'x', role: AiMessageRole.assistant,
          text: 'Back again.', createdAt: DateTime(2026))]};
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Back again.'), findsOneWidget);
    });

    testWidgets('a long saved conversation opens on its newest page and loads earlier ones on request',
        (tester) async {
      final service = FakeAiService()
        ..history = [AiConversationSummary(id: 'c-long', title: 'Rice prices', messageCount: 75,
            updatedAt: DateTime(2026, 11, 8, 9))]
        ..conversations = {'c-long': historyMessages(75)};
      await pumpChat(tester, service);
      await tester.tap(find.byKey(const ValueKey('ai-history')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ai-history-c-long')));
      await tester.pumpAndSettle();

      // Only the newest 30 were requested and shown; the title is in the app bar.
      expect(service.messageRequests, [(id: 'c-long', before: null)]);
      expect(find.text('History 74'), findsOneWidget);
      expect(find.text('History 44'), findsNothing);
      expect(tester.widget<Text>(find.byKey(const ValueKey('ai-subtitle'))).data, 'Rice prices');

      // Scroll to the top, load the previous page, and stay at the same message.
      await tester.drag(find.byKey(const ValueKey('ai-messages')), const Offset(0, 20000));
      await tester.pumpAndSettle();
      final anchor = tester.getTopLeft(find.text('History 45')).dy;
      await tester.tap(find.byKey(const ValueKey('ai-load-earlier')));
      await tester.pumpAndSettle();
      expect(service.messageRequests.last, (id: 'c-long', before: 46));
      expect(tester.getTopLeft(find.text('History 45')).dy, closeTo(anchor, 2));

      // Third page reaches the start; the button disappears.
      await tester.drag(find.byKey(const ValueKey('ai-messages')), const Offset(0, 20000));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ai-load-earlier')));
      await tester.pumpAndSettle();
      await tester.drag(find.byKey(const ValueKey('ai-messages')), const Offset(0, 20000));
      await tester.pumpAndSettle();
      expect(find.text('History 0'), findsOneWidget);
      expect(find.byKey(const ValueKey('ai-load-earlier')), findsNothing);
      expect(service.messageRequests.length, 3);
    });

    testWidgets('conversations can be renamed from history', (tester) async {
      final service = FakeAiService()
        ..history = [AiConversationSummary(id: 'c-7', title: 'Who sells mangoes?', messageCount: 2,
            updatedAt: DateTime(2026, 11, 8, 9))]
        ..conversations = {'c-7': historyMessages(2)};
      await pumpChat(tester, service);
      await tester.tap(find.byKey(const ValueKey('ai-history')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ai-history-menu-c-7')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rename'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('ai-rename-field')), '  Mango sellers  ');
      await tester.tap(find.byKey(const ValueKey('ai-rename-save')));
      await tester.pumpAndSettle();
      expect(service.renamed.single, (id: 'c-7', title: 'Mango sellers'));
      expect(find.text('Mango sellers'), findsOneWidget);

      // Opening it shows the new name in the app bar.
      await tester.tap(find.byKey(const ValueKey('ai-history-c-7')));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(const ValueKey('ai-subtitle'))).data, 'Mango sellers');
    });

    testWidgets('history is loaded a page at a time', (tester) async {
      final service = FakeAiService()
        ..historyPageSize = 5
        ..history = [
          for (var i = 0; i < 7; i++)
            AiConversationSummary(id: 'c-$i', title: 'Talk $i', messageCount: 2, updatedAt: DateTime(2026, 11, 8, 9))
        ];
      await pumpChat(tester, service, height: 1000);
      await tester.tap(find.byKey(const ValueKey('ai-history')));
      await tester.pumpAndSettle();
      expect(find.text('Talk 4'), findsOneWidget);
      expect(find.text('Talk 5'), findsNothing);
      await tester.ensureVisible(find.byKey(const ValueKey('ai-history-more')));
      await tester.tap(find.byKey(const ValueKey('ai-history-more')));
      await tester.pumpAndSettle();
      expect(find.text('Talk 6'), findsOneWidget);
      expect(find.byKey(const ValueKey('ai-history-more')), findsNothing);
      expect(service.historyPagesRequested, [1, 2]);
    });

    testWidgets('long conversations scroll to the latest message', (tester) async {
      final service = FakeAiService();
      for (var i = 0; i < 12; i++) {
        service.reply(replyJson('Answer $i ${'with more words ' * 8}', messageId: 100 + i));
      }
      await pumpChat(tester, service, height: 640);
      for (var i = 0; i < 12; i++) {
        await typeAndSend(tester, 'Question $i');
        await tester.pumpAndSettle();
      }
      expect(find.textContaining('Answer 11'), findsOneWidget);
      expect(tester.getRect(find.textContaining('Answer 11')).bottom,
          lessThan(tester.getRect(find.byKey(const ValueKey('ai-input'))).top));
      await tester.drag(find.byKey(const ValueKey('ai-messages')), const Offset(0, 2000));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('ai-jump-latest')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('ai-jump-latest')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Answer 11'), findsOneWidget);
    });

    testWidgets('fits small phones, tablets and the on-screen keyboard without overflow', (tester) async {
      for (final size in const [Size(320, 568), Size(768, 1024), Size(1280, 800)]) {
        final service = FakeAiService()
          ..reply(replyJson('A long answer about prices and sellers. ' * 12,
              sources: [{'type': 'knowledge_base', 'title': 'A very long help document title for testing wrap'}],
              cards: [{'type': 'product', 'id': 1}, {'type': 'seller', 'id': 2}, {'type': 'order', 'id': 3}]));
        await pumpChat(tester, service, width: size.width, height: size.height);
        await typeAndSend(tester, 'Long question ' * 10);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$size');
      }
      tester.view.viewInsets = const FakeViewPadding(bottom: 300); // keyboard open
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.byKey(const ValueKey('ai-input'))).bottom, lessThanOrEqualTo(1024 - 300 + 1));
      tester.view.resetViewInsets();
    });

    testWidgets('dark mode uses the dark palette', (tester) async {
      await themeController.setDark(true);
      addTearDown(() async {
        await themeController.setDark(false);
        AppColors.usePalette(AppPalette.light);
      });
      final service = FakeAiService()..reply(replyJson('Dark answer'));
      await pumpChat(tester, service);
      await typeAndSend(tester, 'hello');
      await tester.pumpAndSettle();
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(scaffold.backgroundColor, AppPalette.dark.primaryBackground);
      expect(tester.takeException(), isNull);
    });
  });

  // ── Entry points ────────────────────────────────────────────────────

  group('Entry point', () {
    testWidgets('buyer Home has Anita in the bottom bar, never over the list (360px)', (tester) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(360, 690);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(hostApp(const HomeScreen()));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(AiAssistantButton.buttonKey), findsOneWidget);
      for (final key in const ['top-nav-cart', 'top-nav-messages', 'top-nav-notifications']) {
        expect(find.byKey(ValueKey(key)), findsOneWidget);
      }
      for (final label in const ['Buy', 'Orders', 'Map', 'Profile']) {
        expect(find.byKey(ValueKey('buyer-nav-$label')), findsOneWidget);
      }
      // In the bar's row, below every scrolling list: it can never cover an
      // Add to cart button, however far she scrolls.
      final button = tester.getRect(find.byKey(AiAssistantButton.buttonKey));
      final nav = tester.getRect(find.byKey(const ValueKey('buyer-nav-Buy')));
      expect(button.center.dy, closeTo(nav.center.dy, nav.height / 2));
      // The visible content area ends above the bar (inner lists are clipped by it).
      final content = tester.getRect(find.byType(RefreshIndicator).first);
      expect(content.overlaps(button), isFalse, reason: 'Anita must sit outside the scrolling content');
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(AiAssistantButton.buttonKey));
      await tester.pumpAndSettle();
      expect(find.byType(AiAssistantScreen), findsOneWidget);
      expect(find.text(kBuyerSuggestions.first), findsOneWidget);
    });

    testWidgets('stays in the bar on the other tabs too', (tester) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(412, 860);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(hostApp(const HomeScreen()));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byKey(const ValueKey('buyer-nav-Profile')));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(AiAssistantButton.buttonKey), findsOneWidget);
    });

    testWidgets('seller dashboard opens the assistant with store suggestions', (tester) async {
      authProvider.debugSeedUserData(kLongProfile, mode: 'seller');
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(412, 860);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(hostApp(const SellerDashboardScreen()));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byTooltip('Messages'), findsOneWidget);
      expect(find.byTooltip('Notifications'), findsOneWidget);
      await tester.tap(find.byKey(AiAssistantButton.buttonKey));
      await tester.pumpAndSettle();
      expect(find.text(kSellerSuggestions.first), findsOneWidget);
    });
  });
}
