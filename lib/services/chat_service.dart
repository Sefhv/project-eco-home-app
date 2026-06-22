import 'package:socket_io_client/socket_io_client.dart' as io;
import '../config/api_config.dart';
import 'auth_service.dart';

class ChatService {
  io.Socket? _socket;
  Function(List<dynamic>)? onMessagesHistory;
  Function(Map<String, dynamic>)? onNewMessage;
  Function(Map<String, dynamic>)? onUserConnected;
  Function(Map<String, dynamic>)? onUserDisconnected;
  Function(String)? onError;

  /// Conectar al servidor de chat con JWT
  Future<void> connect() async {
    final token = await AuthService.getToken();
    if (token == null) {
      onError?.call('No hay token de autenticación');
      return;
    }

    _socket = io.io(
      ApiConfig.chatUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .disableAutoConnect()
          .build(),
    );

    _socket!.onConnect((_) {
      print('[Chat Flutter] Conectado al servidor');
    });

    _socket!.on('messages', (data) {
      onMessagesHistory?.call(List<dynamic>.from(data));
    });

    _socket!.on('new-message', (data) {
      onNewMessage?.call(Map<String, dynamic>.from(data));
    });

    _socket!.on('user-connected', (data) {
      onUserConnected?.call(Map<String, dynamic>.from(data));
    });

    _socket!.on('user-disconnected', (data) {
      onUserDisconnected?.call(Map<String, dynamic>.from(data));
    });

    _socket!.onConnectError((error) {
      onError?.call('Error de conexión: $error');
    });

    _socket!.onDisconnect((_) {
      print('[Chat Flutter] Desconectado del servidor');
    });

    _socket!.connect();
  }

  /// Enviar mensaje
  void sendMessage(String text) {
    if (_socket != null && text.trim().isNotEmpty) {
      _socket!.emit('new-message', {'text': text.trim()});
    }
  }

  /// Desconectar
  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }
}
