/// ASCII code for '0'. Used to convert digit characters to numeric values.
const int asciiZero = 48;

/// Extracts only ASCII digits from [input].
String digitsOnly(String input) => input.replaceAll(RegExp(r'\D'), '');

/// Alias for [digitsOnly] when removing mask characters.
String unmask(String input) => digitsOnly(input);

/// Extracts CNPJ characters, removing masks and normalizing letters to uppercase.
String cnpjAlphanumericOnly(String input) =>
    input.toUpperCase().replaceAll(RegExp(r'[^0-9A-Z]'), '');
