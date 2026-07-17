/// FNV-1a 32-bit hash function as specified in the QE-SR v1 rules.
/// Returns an unsigned 32-bit integer.
int fnv1a32(String input) {
  int hash = 0x811C9DC5;
  for (int i = 0; i < input.length; i++) {
    hash ^= input.codeUnitAt(i);
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}
