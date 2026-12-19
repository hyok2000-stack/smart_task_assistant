import 'package:flutter_test/flutter_test.dart';
import 'package:smart_task_assistant/models/task.dart';
import 'package:smart_task_assistant/utils/task_filter.dart';

void main() {
  final tasks = [
    Task(id: '1', title: 'Alpha'),
    Task(id: '2', title: '报告', content: 'Alpha'),
    Task(id: '3', title: '会议', assignee: 'Alpha'),
    Task(id: '4', title: '评审', tagIds: ['a']),
    Task(id: '5', title: '其他', tagIds: ['alpha']),
  ];

  test('忽略首尾空白和大小写，按标签名而非标签 ID 匹配', () {
    final result = TaskFilter.searchByKeyword(
      tasks,
      '  ALpH ',
      tagNames: {'a': 'Alpha组'},
    );
    expect(result, tasks.take(4).toList());
  });

  test('纯空白保留全部任务', () {
    expect(TaskFilter.searchByKeyword(tasks, '  '), tasks);
  });
}
