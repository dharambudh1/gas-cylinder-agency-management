import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/models/models.dart';

class AuthCubit extends Cubit<AppUser?> {
  AuthCubit() : super(null);

  void loginAs(AppUser user) => emit(user);

  void logout() => emit(null);

  bool get isAdmin => state?.role == UserRole.admin;
}
