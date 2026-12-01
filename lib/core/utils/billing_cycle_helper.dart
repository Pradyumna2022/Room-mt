import 'package:intl/intl.dart';

class BillingCycleHelper {
  static const int cycleDurationDays = 30;

  /// Adds exactly 1 calendar month to [date] (e.g. 30/12/2026 -> 30/01/2027),
  /// clamping to the last valid day of shorter months (e.g. 31/01 -> 28/02).
  static DateTime addOneMonth(DateTime date) {
    final nextMonthFirst = DateTime(date.year, date.month + 1, 1);
    final daysInTargetMonth =
        DateTime(nextMonthFirst.year, nextMonthFirst.month + 1, 0).day;
    final clampedDay =
        date.day > daysInTargetMonth ? daysInTargetMonth : date.day;
    return DateTime(nextMonthFirst.year, nextMonthFirst.month, clampedDay);
  }

  /// Calculates the next due date based on the tenant's check-in date.
  static DateTime calculateCurrentCycleDueDate(DateTime checkInDate, DateTime lastPaidCycleEndDate) {
    DateTime baseDate = lastPaidCycleEndDate.isAfter(checkInDate)
        ? lastPaidCycleEndDate
        : checkInDate;
    return addOneMonth(baseDate);
  }

  /// Days remaining until rent is due.
  /// If negative, it means overdue by X days.
  static int getDaysRemaining(DateTime dueDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return target.difference(today).inDays;
  }

  /// Formatted date string (e.g. 15 Oct, 2026)
  static String formatDate(DateTime date) {
    return DateFormat('dd MMM, yyyy').format(date);
  }

  /// Cycle status purely based on monthly due date (triggers exactly 2 days before due date)
  static CycleExpiryStatus getCycleExpiryStatus(DateTime dueDate) {
    final daysRemaining = getDaysRemaining(dueDate);
    if (daysRemaining < 0) {
      return CycleExpiryStatus.expired;
    } else if (daysRemaining <= 2) {
      return CycleExpiryStatus.endingSoon;
    }
    return CycleExpiryStatus.active;
  }

  /// Combined status badge label & color type
  static BillingStatus getBillingStatus({
    required DateTime dueDate,
    required double pendingAmount,
  }) {
    final daysRemaining = getDaysRemaining(dueDate);
    if (daysRemaining < 0) {
      return BillingStatus.overdue;
    } else if (daysRemaining <= 2) {
      return BillingStatus.dueSoon;
    }
    if (pendingAmount <= 0) {
      return BillingStatus.paid;
    }
    return BillingStatus.active;
  }
}

enum CycleExpiryStatus {
  active,
  endingSoon,
  expired,
}

enum BillingStatus {
  paid,
  active,
  dueSoon,
  overdue,
}
