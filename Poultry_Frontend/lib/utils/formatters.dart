
class AppFormatters {
  AppFormatters._();

  // Format date as YYYY-MM-DD.
  static String formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  // Format date as readable date.
  static String formatReadableDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  // Format amount with two decimal places.
  static String formatAmount(dynamic amount) {
    final value = double.tryParse(amount.toString()) ?? 0.0;

    return '₱${value.toStringAsFixed(2)}';
  }

  // Convert API date string to readable date.
  static String formatDateString(String? dateString) {
    if (dateString == null || dateString.isEmpty) {
      return 'N/A';
    }

    final date = DateTime.tryParse(dateString);

    if (date == null) {
      return dateString;
    }

    return formatReadableDate(date);
  }
}
