// Dono dates ek hi din ki hain?
bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

// Kal ki date hai?
bool isYesterday(DateTime date) {
  final now = DateTime.now();
  final yesterday = DateTime(now.year, now.month, now.day - 1);
  return isSameDay(date, yesterday);
}

// 9:05 PM
String formatTime(DateTime date) {
  int hour = date.hour % 12;
  if (hour == 0) hour = 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final amPm = date.hour < 12 ? 'AM' : 'PM';
  return '$hour:$minute $amPm';
}

// 18/12/2026
String formatDate(DateTime date) {
  return '${date.day}/${date.month}/${date.year}';
}

// Chat list ka time: aaj "9:05 PM", kal "Yesterday", warna date
String formatChatTime(DateTime date) {
  if (isSameDay(date, DateTime.now())) return formatTime(date);
  if (isYesterday(date)) return 'Yesterday';
  return formatDate(date);
}

// Messages ke beech wali chip: "Today", "Yesterday" ya date
String formatDayLabel(DateTime date) {
  if (isSameDay(date, DateTime.now())) return 'Today';
  if (isYesterday(date)) return 'Yesterday';
  return formatDate(date);
}

// "last seen today at 9:05 PM"
String formatLastSeen(DateTime date) {
  if (isSameDay(date, DateTime.now())) {
    return 'last seen today at ${formatTime(date)}';
  }
  if (isYesterday(date)) {
    return 'last seen yesterday at ${formatTime(date)}';
  }
  return 'last seen ${formatDate(date)}';
}
