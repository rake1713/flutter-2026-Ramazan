String? validateEmail(String? v) {
  final value = v?.trim() ?? '';
  if (value.isEmpty) {
    return 'Email is required';
  }
  final atIndex = value.indexOf('@');
  final dotIndex = value.lastIndexOf('.');
  if (atIndex <= 0 || dotIndex <= atIndex + 1 || dotIndex == value.length - 1) {
    return 'Enter a valid email';
  }
  return null;
}

String? validatePassword(String? v) {
  final value = v ?? '';
  if (value.isEmpty) {
    return 'Password is required';
  }
  if (value.length < 6) {
    return 'Password must be at least 6 characters';
  }
  return null;
}