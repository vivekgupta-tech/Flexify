import 'package:flutter_bloc/flutter_bloc.dart';
import 'session_manager.dart';

/// Holds the authenticated user's ID as a reactive string.
/// Emits once on startup after reading from secure storage.
/// Stays stable for the rest of the session.
class CurrentUserCubit extends Cubit<String> {
  CurrentUserCubit(SessionManager session) : super('') {
    session.userId.then((id) {
      if (!isClosed && id != null && id.isNotEmpty) emit(id);
    });
  }
}