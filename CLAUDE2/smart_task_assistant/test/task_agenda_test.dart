import 'package:flutter_test/flutter_test.dart';
import 'package:smart_task_assistant/models/task.dart';
import 'package:smart_task_assistant/utils/task_agenda.dart';

void main() {
  final now = DateTime(2026, 12, 31, 12);
  final overdue = Task(id: '1', title: '逾期项目', dueTime: DateTime(2026, 12, 30));
  final today = Task(id: '2', title: '今天会议', dueTime: now);
  final next = Task(
      id: '3',
      title: '明天会议',
      dueTime: DateTime(2027),
      priority: TaskPriority.high);
  final note = Task(id: '4', title: '记录');
  final done = Task(
      id: '5', title: '已完成项目', status: TaskStatus.completed, completedAt: now);
  final cancelled = Task(id: '6', title: '取消项目', status: TaskStatus.cancelled);
  final tasks = [done, next, cancelled, note, today, overdue];

  test('单次日期、无日期和明确不重复不会开启周期', () {
    for (final input in ['买牛奶', '星期五开会', '下礼拜三', '不要每天提醒，只提醒一次']) {
      expect(repeatRuleFor(input), isNull);
    }
  });
  test('区分日周月年周期', () {
    expect(['每日', '每星期五', '每个月', '每年'].map(repeatRuleFor),
        ['daily', 'weekly', 'monthly', 'yearly']);
  });
  test('逾期和今天先于明天高优先级，排除已完成和取消', () {
    expect(agendaFor(tasks, now), [overdue, today, next, note]);
  });
  test('收集箱只显示无安排的有效任务', () {
    expect(tasks.where(inInbox), [note]);
    expect(inInbox(note.copyWith(startTime: now)), isFalse);
    expect(inInbox(note.copyWith(archivedAt: now)), isFalse);
  });
  test('简报跨年边界正确并排除已取消项', () {
    final report = dailyReport(tasks, now);
    for (final task in [overdue, today, next, done]) {
      expect(report, contains(task.title));
    }
    expect(report, isNot(contains(cancelled.title)));
    expect(report, contains('明天安排（1）'));
  });
}
