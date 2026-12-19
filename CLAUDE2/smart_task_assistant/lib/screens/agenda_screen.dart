import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';
import '../utils/task_agenda.dart';
import 'add_task_screen.dart';

class AgendaScreen extends StatelessWidget {
  const AgendaScreen({super.key, required this.inbox});
  final bool inbox;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final tasks = provider.tasks;
    final items = tasks.where(inInbox).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final report = inbox
        ? ''
        : dailyReport([...tasks, ...provider.archivedTasks], DateTime.now());
    return Scaffold(
      appBar: AppBar(
          title: Text(inbox ? '收集箱（${items.length}）' : '每日简报'),
          actions: [
            if (!inbox)
              TextButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: report));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(content: Text('简报已复制')));
                  }
                },
                icon: const Icon(Icons.copy),
                label: const Text('复制'),
              ),
          ]),
      body: SafeArea(
          child: !inbox
              ? SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: SelectableText(report,
                      style: const TextStyle(fontSize: 16, height: 1.7)))
              : ListView.builder(
                  itemCount: items.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(items.isEmpty
                              ? '没有待安排的任务'
                              : '点击任务安排时间，保存后会自动移出收集箱。'));
                    }
                    final task = items[index - 1];
                    return ListTile(
                      leading: const Icon(Icons.inbox_outlined),
                      title: Text(task.title),
                      trailing: const Icon(Icons.edit_calendar_outlined),
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => AddTaskScreen(task: task))),
                    );
                  })),
    );
  }
}
