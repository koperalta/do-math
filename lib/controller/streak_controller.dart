class StreakController {

  int calculateStreak({
    required int currentStreak,
    required DateTime? lastPlayedDate,
  }) {
    if (lastPlayedDate == null) {
      return 1;
    }

    final DateTime currentDate = _getCalendarDate((DateTime.now()).toLocal());
    final DateTime lastDate = _getCalendarDate(lastPlayedDate.toLocal());
    final int daysSinceLastPlay = currentDate.difference(lastDate).inDays;

    if (daysSinceLastPlay == 0) {
      //Already played today
      return currentStreak == 0 ? 1 : currentStreak;
    } else if (daysSinceLastPlay == 1) {
      //Played yesterday
      return currentStreak + 1;
    } else if (daysSinceLastPlay > 1) {
      //Missed at least one day
      return 1;
    } else {
      //Negative diff
      return currentStreak == 0 ? 1 : currentStreak;
    }
  }

  int displayStreak({
    required int currentStreak,
    required DateTime? lastPlayedDate,
  }) {
    if (lastPlayedDate == null || currentStreak == 0) return 0;

    final DateTime currentDate = _getCalendarDate((DateTime.now()).toLocal());
    final DateTime lastDate = _getCalendarDate(lastPlayedDate.toLocal());
    final int daysSinceLastPlay = currentDate.difference(lastDate).inDays;

    return daysSinceLastPlay > 1 ? 0 : currentStreak;
  }

  //Check if played today
  bool hasPlayedToday(DateTime? lastPlayedDate,) {
    if (lastPlayedDate == null) return false;

    final DateTime currentDate = _getCalendarDate((DateTime.now()).toLocal());
    final DateTime lastDate = _getCalendarDate(lastPlayedDate.toLocal());
    return currentDate.difference(lastDate).inDays == 0;
  }

  //Function to strip date
  DateTime _getCalendarDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}