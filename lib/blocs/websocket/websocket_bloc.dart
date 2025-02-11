import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stomp_dart_client/stomp.dart';
import 'package:stomp_dart_client/stomp_config.dart';
import 'websocket_event.dart';
import 'websocket_state.dart';
import 'dart:io' show Platform;

class WebSocketBloc extends Bloc<WebSocketEvent, WebSocketState> {
  StompClient? _stompClient;
  final Map<String, Function> _subscriptions = {};
  final _completer = Completer<void>();

  WebSocketBloc() : super(WebSocketInitial()) {
    print('[WebSocketBloc] Initialized');
    on<ConnectWebSocket>(_onConnect);
    on<DisconnectWebSocket>(_onDisconnect);
    on<SubscribeToGroup>(_onSubscribeToGroup);
  }

  Future<void> _onConnect(
      ConnectWebSocket event, Emitter<WebSocketState> emit) async {
    print('[WebSocketBloc] Connecting with username: ${event.username}');
    emit(WebSocketConnecting());

    try {
      _stompClient = StompClient(
        config: StompConfig.SockJS(
          url: Platform.isAndroid
              ? 'http://10.0.2.2:8080/chat'
              : 'http://localhost:8080/chat',
          onConnect: (frame) {
            print('[WebSocketBloc] Connected successfully');
            emit(WebSocketConnected(_stompClient!));
            if (!_completer.isCompleted) {
              _completer.complete();
            }
          },
          onDisconnect: (frame) {
            print('[WebSocketBloc] Disconnected');
            if (!emit.isDone) {
              emit(WebSocketDisconnected());
            }
          },
          onWebSocketError: (dynamic error) {
            print('[WebSocketBloc] WebSocket error: $error');
            if (!emit.isDone) {
              emit(WebSocketError('WebSocket connection error: $error'));
            }
          },
          onStompError: (error) {
            print('[WebSocketBloc] STOMP error: ${error}');
            if (!emit.isDone) {
              emit(WebSocketError('STOMP error: ${error}'));
            }
          },
          onDebugMessage: (String msg) {
            print('[WebSocketBloc] Debug: $msg');
          },
          stompConnectHeaders: {'username': event.username},
        ),
      );

      print('[WebSocketBloc] Activating STOMP client');
      _stompClient?.activate();

      // Wait for connection to complete
      await _completer.future.timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          throw TimeoutException('Connection timeout');
        },
      );

      // Subscribe to general messages after connection
      _stompClient?.subscribe(
        destination: '/topic/messages',
        callback: (frame) {
          print('[WebSocketBloc] Received message: ${frame.body}');
        },
      );

      // Emit connected state after successful connection
      // emit(WebSocketConnected(_stompClient!));
    } catch (e, stackTrace) {
      print('[WebSocketBloc] Error during connection: $e');
      print('[WebSocketBloc] Stack trace: $stackTrace');
      emit(WebSocketError('Failed to connect: $e'));
    }
  }

  Future<void> _onDisconnect(
      DisconnectWebSocket event, Emitter<WebSocketState> emit) async {
    print('[WebSocketBloc] Disconnecting');
    _stompClient?.deactivate();
    _subscriptions.clear();
    emit(WebSocketDisconnected());
  }

  Future<void> _onSubscribeToGroup(
      SubscribeToGroup event, Emitter<WebSocketState> emit) async {
    print('[WebSocketBloc] Subscribing to group: ${event.groupId}');
    if (_stompClient == null) {
      print('[WebSocketBloc] Cannot subscribe: StompClient is null');
      return;
    }

    if (!_subscriptions.containsKey(event.groupId)) {
      try {
        final subscription = _stompClient?.subscribe(
          destination: '/topic/group/${event.groupId}',
          callback: (frame) {
            print(
                '[WebSocketBloc] Received message in group ${event.groupId}: ${frame.body}');
          },
        );

        if (subscription != null) {
          _subscriptions[event.groupId] = subscription;
          print(
              '[WebSocketBloc] Successfully subscribed to group: ${event.groupId}');
        }
      } catch (e) {
        print('[WebSocketBloc] Error subscribing to group: $e');
      }
    }
  }

  @override
  Future<void> close() async {
    print('[WebSocketBloc] Closing');
    _stompClient?.deactivate();
    return super.close();
  }
}
