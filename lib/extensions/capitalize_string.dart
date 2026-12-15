/// Extension on String to capitalize the first letter of every word.
extension CapitalizeString on String {
  /// Lookbehind regex to match the start of each word.
  ///
  /// Matches the first non-whitespace character of each word.
  static final _wordStartRegex = RegExp(r'(?<=^|\s)\S');

  /// Capitalizes the first letter of every word in the string.
  ///
  /// Returns a new string with the first letter of each word capitalized.
  String capitalizeEveryWord() {
    if (isEmpty) return this;
    return replaceAllMapped(_wordStartRegex, (m) => m[0]!.toUpperCase());
  }
}
