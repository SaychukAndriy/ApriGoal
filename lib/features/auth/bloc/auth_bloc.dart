import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../repository/auth_repository.dart';

sealed class AuthEvent {}

final class AuthSubscriptionRequested extends AuthEvent {}

/// Оновлення з [FirebaseAuth.authStateChanges] — обробляється всередині bloc,
/// щоб emit() завжди викликався з активного EventHandler (не з колбека Stream).
final class AuthFirebaseUserChanged extends AuthEvent {
  AuthFirebaseUserChanged(this.user);
  final User? user;
}

final class AuthSignInRequested extends AuthEvent {
  AuthSignInRequested({required this.email, required this.password});
  final String email;
  final String password;
}

final class AuthSignUpRequested extends AuthEvent {
  AuthSignUpRequested({required this.email, required this.password});
  final String email;
  final String password;
}

final class AuthSignOutRequested extends AuthEvent {}

final class AuthDeleteAccountRequested extends AuthEvent {}

final class GoogleSignInRequested extends AuthEvent {}

sealed class AuthState {}

final class AuthInitial extends AuthState {}

final class AuthLoading extends AuthState {}

final class AuthAuthenticated extends AuthState {
  AuthAuthenticated(this.user);
  final User user;
}

final class AuthUnauthenticated extends AuthState {}

final class AuthError extends AuthState {
  AuthError({required this.errorCode, this.fallback});

  /// Firebase [FirebaseAuthException.code] or app-specific code
  /// (e.g. `timeout-exceeded`, `unknown`).
  final String errorCode;
  final String? fallback;
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required AuthRepository repository})
      : _repository = repository,
        super(AuthInitial()) {
    on<AuthFirebaseUserChanged>(_onFirebaseUserChanged);
    on<AuthSubscriptionRequested>(_onSubscribe);
    on<AuthSignInRequested>(_onSignIn);
    on<GoogleSignInRequested>(_onGoogleSignIn);
    on<AuthSignUpRequested>(_onSignUp);
    on<AuthSignOutRequested>(_onSignOut);
    on<AuthDeleteAccountRequested>(_onDeleteAccount);
    add(AuthSubscriptionRequested());
  }

  final AuthRepository _repository;
  StreamSubscription<User?>? _authSub;

  Future<void> _onSubscribe(
    AuthSubscriptionRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _authSub?.cancel();
    _authSub = _repository.authStateChanges.listen((user) {
      if (!isClosed) add(AuthFirebaseUserChanged(user));
    });
  }

  void _onFirebaseUserChanged(
    AuthFirebaseUserChanged event,
    Emitter<AuthState> emit,
  ) {
    final user = event.user;
    if (user != null) {
      emit(AuthAuthenticated(user));
    } else {
      emit(AuthUnauthenticated());
    }
  }

  @override
  Future<void> close() {
    _authSub?.cancel();
    return super.close();
  }

  Future<void> _onSignIn(
    AuthSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await _repository.signInWithEmailAndPassword(
        email: event.email,
        password: event.password,
      );
    } on FirebaseAuthException catch (e) {
      emit(AuthError(errorCode: e.code));
      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthError(errorCode: 'unknown', fallback: e.toString()));
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onGoogleSignIn(
    GoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await _repository.signInWithGoogle().timeout(
        const Duration(seconds: 30),
        onTimeout: () => throw const _TimeoutExceeded(),
      );
    } on FirebaseAuthException catch (e) {
      emit(AuthError(errorCode: e.code));
      emit(AuthUnauthenticated());
    } on _TimeoutExceeded {
      emit(AuthError(errorCode: 'timeout-exceeded'));
      emit(AuthUnauthenticated());
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('googleSignInCancelled')) {
        emit(AuthError(errorCode: 'googleSignInCancelled'));
      } else {
        emit(AuthError(errorCode: 'unknown', fallback: msg));
      }
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onSignUp(
    AuthSignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await _repository.createUserWithEmailAndPassword(
        email: event.email,
        password: event.password,
      );
    } on FirebaseAuthException catch (e) {
      emit(AuthError(errorCode: e.code));
      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthError(errorCode: 'unknown', fallback: e.toString()));
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onSignOut(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    await _repository.signOut();
    if (!isClosed) emit(AuthUnauthenticated());
  }

  Future<void> _onDeleteAccount(
    AuthDeleteAccountRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await _repository.deleteAccount();
      if (!isClosed) emit(AuthUnauthenticated());
    } on FirebaseAuthException catch (e) {
      emit(AuthError(errorCode: e.code));
      final u = FirebaseAuth.instance.currentUser;
      if (!isClosed) {
        if (u != null) {
          emit(AuthAuthenticated(u));
        } else {
          emit(AuthUnauthenticated());
        }
      }
    } catch (e) {
      emit(AuthError(errorCode: 'unknown', fallback: e.toString()));
      final u = FirebaseAuth.instance.currentUser;
      if (!isClosed) {
        if (u != null) {
          emit(AuthAuthenticated(u));
        } else {
          emit(AuthUnauthenticated());
        }
      }
    }
  }
}

class _TimeoutExceeded implements Exception {
  const _TimeoutExceeded();
}
