bool canAccessInternalChat(String role) {
  return role == 'doctor' ||
      role == 'nurse' ||
      role == 'receptionist';
}
