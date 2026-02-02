import 'dart:async';

mixin Validators11 {
  final validarEmail = StreamTransformer<String, String>.fromHandlers(
    handleData: (password, sink) {
      Pattern pattern =
          r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';
      RegExp regExp = RegExp(pattern.toString());
      if (regExp.hasMatch(password)) {
        sink.add(password);
      } else {
        sink.addError('El correo no es correcto');
      }
    },
  );
  final validarPassword = StreamTransformer<String, String>.fromHandlers(
    handleData: (password, sink) {
      if (password.length >= 6) {
        sink.add(password);
      } else {
        sink.addError('La contraseña debe de ser de al menos 6 caracteres');
      }
    },
  );
}
