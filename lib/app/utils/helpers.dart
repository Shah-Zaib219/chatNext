

bool isSameDay(DateTime a, DateTime b){
 return a.year ==b.year && a.month==b.month && a.day==a.day;
}

bool isYesterday(DateTime date){
  final yesterday=DateTime.now().subtract(const Duration(days: 1));
  return isSameDay(date, yesterday);
}