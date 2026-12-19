import '../models/task.dart';

const repeatLabels = {
  'daily': '每天',
  'weekly': '每周',
  'monthly': '每月',
  'yearly': '每年',
};

String? repeatRuleFor(String text) {
  if (RegExp('不重复|仅一次|只提醒一次').hasMatch(text)) return null;
  if (RegExp('每周|每星期|每礼拜').hasMatch(text)) return 'weekly';
  if (RegExp('每月|每个月').hasMatch(text)) return 'monthly';
  if (text.contains('每年')) return 'yearly';
  if (RegExp('每天|每日').hasMatch(text)) return 'daily';
  return null;
}

bool isOpenTask(Task t) =>
    !t.isCompleted && t.status != TaskStatus.cancelled && t.archivedAt == null;

bool inInbox(Task t) =>
    isOpenTask(t) && t.startTime == null && t.dueTime == null;

List<Task> agendaFor(Iterable<Task> tasks, DateTime now) {
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  int rank(Task t) {
    final due = t.dueTime;
    if (due == null) return 3;
    if (due.isBefore(now)) return 0;
    return due.isBefore(tomorrow) ? 1 : 2;
  }

  final result = tasks.where(isOpenTask).toList();
  result.sort((a, b) {
    final group = rank(a).compareTo(rank(b));
    if (group != 0) return group;
    if (a.dueTime != b.dueTime && a.dueTime != null) {
      return a.dueTime!.compareTo(b.dueTime!);
    }
    final priority = b.priority.index.compareTo(a.priority.index);
    return priority != 0 ? priority : b.createdAt.compareTo(a.createdAt);
  });
  return result;
}

String dailyReport(Iterable<Task> tasks, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  final after = DateTime(now.year, now.month, now.day + 2);
  final done = tasks.where((t) =>
      t.isCompleted &&
      t.completedAt != null &&
      !t.completedAt!.isBefore(today) &&
      t.completedAt!.isBefore(tomorrow));
  final planned = agendaFor(tasks.where((t) => t.dueTime != null), now);
  final out = StringBuffer('${now.month}月${now.day}日 工作简报');
  void section(String title, Iterable<Task> entries) {
    out.write('\n\n$title（${entries.length}）');
    for (final t in entries) {
      out.write('\n• ${t.title}');
    }
  }

  section('已逾期', planned.where((t) => t.dueTime!.isBefore(now)));
  section(
      '今天待办',
      planned.where(
          (t) => !t.dueTime!.isBefore(now) && t.dueTime!.isBefore(tomorrow)));
  section('今天完成', done);
  section(
      '明天安排',
      planned.where(
          (t) => !t.dueTime!.isBefore(tomorrow) && t.dueTime!.isBefore(after)));
  return out.toString();
}
