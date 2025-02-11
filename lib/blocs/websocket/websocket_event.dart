import 'package:equatable/equatable.dart';

abstract class WebSocketEvent extends Equatable {
  const WebSocketEvent();

  @override
  List<Object?> get props => [];
}

class ConnectWebSocket extends WebSocketEvent {
  final String username;

  const ConnectWebSocket(this.username);

  @override
  List<Object?> get props => [username];
}

class DisconnectWebSocket extends WebSocketEvent {}

class SubscribeToGroup extends WebSocketEvent {
  final String groupId;

  const SubscribeToGroup(this.groupId);

  @override
  List<Object?> get props => [groupId];
}

class UnsubscribeFromGroup extends WebSocketEvent {
  final String groupId;

  const UnsubscribeFromGroup(this.groupId);

  @override
  List<Object?> get props => [groupId];
}
