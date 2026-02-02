import 'package:flutter/material.dart';
import 'package:flutter2024_firebase/admin/src/blocs/login_bloc.dart';



class Provider extends InheritedWidget {
  // 1. PROBLEMA: El singleton del Provider causa bugs en Flutter
  // Solución: Eliminar el singleton y crear el Bloc como singleton
  static LoginBloc? _bloc;

  // 2. Constructor simplificado y const-friendly
  const Provider({Key? key, required Widget child})
    : super(key: key, child: child);

  // 3. Getter que crea el Bloc solo una vez (patrón singleton correcto)
  LoginBloc get loginBloc {
    _bloc ??= LoginBloc();
    return _bloc!;
  }

  @override
  bool updateShouldNotify(InheritedWidget oldWidget) => false;

  // 4. Manejo seguro de nulls con mensaje claro
  static LoginBloc of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<Provider>();
    assert(provider != null, '''
    Provider no encontrado. 
    Asegúrate de envolver tu app: 
    Provider(child: MaterialApp(...))
    ''');
    return provider!.loginBloc;
  }
}
