/// Simple field validators (no GetX). Prefer AppLocalizations at call site when possible.
class Validator {
  Validator();

  String? email(String? value) {
    final pattern = r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+';
    if (!RegExp(pattern).hasMatch(value ?? '')) {
      return 'Invalid email';
    }
    return null;
  }

  String? password(String? value) {
    if (!RegExp(r'^.{6,}$').hasMatch(value ?? '')) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? name(String? value) {
    final pattern = r"^[a-zA-Z]+(([',. -][a-zA-Z ])?[a-zA-Z]*)*$";
    if (!RegExp(pattern).hasMatch(value ?? '')) {
      return 'Invalid name';
    }
    return null;
  }

  String? username(String? value) {
    if (!RegExp(r'^[a-zA-Z0-9._@]+$').hasMatch(value ?? '')) {
      return 'Invalid username';
    }
    return null;
  }

  String? number(String? value) {
    final pattern = r'^\D?(\d{3})\D?\D?(\d{3})\D?(\d{4})$';
    if (!RegExp(pattern).hasMatch(value ?? '')) {
      return 'Invalid number';
    }
    return null;
  }

  String? amount(String? value) {
    if (!RegExp(r'^\d+$').hasMatch(value ?? '')) {
      return 'Invalid amount';
    }
    return null;
  }

  String? notEmpty(String? value) {
    if (!RegExp(r'^\S+$').hasMatch(value ?? '')) {
      return 'Required';
    }
    return null;
  }
}
