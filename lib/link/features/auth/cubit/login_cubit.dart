// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'login_state.dart';
// import '../services/login_service.dart';

// class LoginCubit extends Cubit<LoginState> 
// {
//   final LoginService _loginService;

//   LoginCubit(this._loginService) : super(LoginInitial());

//   Future<void> login(String email, String password) async 
//   {
//     emit(LoginLoading());
//     try 
//     {
//       await _loginService.login(email, password);
//       emit(LoginSuccess());
//     } 
//     catch (e) 
//     {
//       emit(LoginFailure(e.toString()));
//     }
//   }
// }