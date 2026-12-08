enum PeriodType {
  yTd('YTD', -1),
  week('1w', 1),
  month('1m', monthDays),
  quaterYear('3m', quarterMonthDays),
  halfYear('6m', 6 * monthDays),
  year('1y', yearDays),
  twoYears('2y', twiceYearDays),
  threeYears('3y', 3 * yearDays),
  fiveYears('5y', 5 * yearDays),
  max('max', -2),
  empty('-', 0);

  const PeriodType(this.value, this.days);
  final String value;
  final int days;

  static const List<PeriodType> defaultChartIntervals = [
    PeriodType.month,
    PeriodType.quaterYear,
    PeriodType.halfYear,
    PeriodType.year,
    PeriodType.threeYears,
    PeriodType.fiveYears,
    PeriodType.max,
  ];

  static const List<PeriodType> customizableIntervals = [
    PeriodType.week,
    PeriodType.month,
    PeriodType.quaterYear,
    PeriodType.halfYear,
    PeriodType.yTd,
    PeriodType.year,
    PeriodType.twoYears,
    PeriodType.threeYears,
    PeriodType.fiveYears,
    PeriodType.max,
  ];

  static List<PeriodType> sanitizeIntervals(List<PeriodType> intervals) {
    final filtered = intervals
        .where((period) => period != PeriodType.empty)
        .toList();
    return filtered.isNotEmpty
        ? filtered
        : List<PeriodType>.from(PeriodType.defaultChartIntervals);
  }

  static PeriodType resolveSelectedPeriod(
    PeriodType candidate,
    List<PeriodType> available,
  ) {
    if (available.contains(candidate)) {
      return candidate;
    }
    return available.first;
  }

  String get label => value.toUpperCase();

  @override
  String toString() => value;
}

const int yearDays = 365;
const int monthDays = 30;
const int weekDays = 7;
const int twiceYearDays = yearDays * 2;
const int twiceMonthDays = monthDays * 2;
const int twiceWeekDays = weekDays * 2;
const int quarterMonthDays = 90;
