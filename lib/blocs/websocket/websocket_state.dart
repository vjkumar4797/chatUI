import 'package:equatable/equatable.dart';
import 'package:stomp_dart_client/stomp.dart';

abstract class WebSocketState extends Equatable {
  const WebSocketState();

  @override
  List<Object?> get props => [];
}

class WebSocketInitial extends WebSocketState {}

class WebSocketConnecting extends WebSocketState {}

class WebSocketConnected extends WebSocketState {
  final StompClient stompClient;

  const WebSocketConnected(this.stompClient);

  @override
  List<Object?> get props => [stompClient];
}

class WebSocketDisconnected extends WebSocketState {}

class WebSocketError extends WebSocketState {
  final String message;

  const WebSocketError(this.message);

  @override
  List<Object?> get props => [message];
}
