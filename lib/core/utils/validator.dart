class Validator {
  Validator._();

  static String? validateNotEmpty(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter $fieldName.';
    }
    return null;
  }

  static String? validateLocationName(
    String? value,
    List<String> existingLocationNames, {
    String? currentName,
  }) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter location name.';
    }

    final trimmed = value.trim();

    // If editing and name hasn't changed (case-insensitive)
    if (currentName != null &&
        currentName.trim().toLowerCase() == trimmed.toLowerCase()) {
      return null;
    }

    final isDuplicate = existingLocationNames.any(
      (name) => name.trim().toLowerCase() == trimmed.toLowerCase(),
    );

    if (isDuplicate) {
      return 'Location already exists.';
    }

    return null;
  }
}
