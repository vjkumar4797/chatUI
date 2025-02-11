import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'blocs/websocket/websocket_bloc.dart';
import 'screens/login_screen.dart';

void main() {
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    if (kDebugMode) {
      print('[App Error] ${details.exception}');
      print('[App Stack Trace] ${details.stack}');
    }
  };

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => WebSocketBloc(),
      child: MaterialApp(
        title: 'Chat App',
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        home: const LoginScreen(),
        builder: (context, child) {
          return kDebugMode
              ? Banner(
                  location: BannerLocation.topEnd,
                  message: 'DEBUG',
                  child: child!,
                )
              : child!;
        },
      ),
    );
  }
}
