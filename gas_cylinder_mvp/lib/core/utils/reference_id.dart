class ReferenceId {
  ReferenceId._();

  static String format(String prefix, int sequence) {
    return '$prefix-${sequence.toString().padLeft(6, '0')}';
  }
}
