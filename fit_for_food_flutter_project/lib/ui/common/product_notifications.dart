import 'package:flutter/material.dart';

class NotificationsProductsServices {
  // No  necesita redibujar, solo métodos y propiedades estáticas
  // Mantener estado de una llave
  static GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  static void showSnackBar(String message) {
    String mensajelocal = 'Producto registrado!';
    mensajelocal = message;
    debugPrint('hola');
    final snackbar = SnackBar(
        content: Text(mensajelocal,
            style: TextStyle(color: Colors.white, fontSize: 20)));
    messengerKey.currentState?.showSnackBar(snackbar);
  }
}
