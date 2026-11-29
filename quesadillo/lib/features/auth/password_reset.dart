import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:quesadillo/features/auth/auth_cubit.dart';

class PasswordReset() {
  static Future<void> send(BuildContext context, String email) async {
    final messenger = ScaffoldMessenger.of(context);
    final sent = await context.read<AuthCubit>().sendPasswordReset(email);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          sent
              ? 'Jeśli konto istnieje, wysłaliśmy link do zmiany hasła.'
              : 'Nie udało się wysłać e-maila. Spróbuj ponownie.',
        ),
      ),
    );
  }
}
