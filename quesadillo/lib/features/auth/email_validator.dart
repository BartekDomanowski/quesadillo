class EmailValidator() {
  static String? validate(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'Podaj e-mail.';
    }
    if (!email.contains('@') || !email.contains('.')) {
      return 'Podaj poprawny e-mail.';
    }
    return null;
  }
}
