// 语音/文本任务解析测试：时间提取、优先级关键词、标签与负责人提取
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_task_assistant/models/task.dart';
import 'package:smart_task_assistant/services/ai_service.dart';

void main() {
  late AIService service;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    service = AIService();
  });

  group('parseTaskLocal 时间解析', () {
    test('明天下午3点 → 明天 15:00，标题保留会议', () {
      final r = service.parseTaskLocal('明天下午3点开会');
      final now = DateTime.now();
      final expected = DateTime(now.year, now.month, now.day + 1);
      expect(r.dueTime, isNotNull);
      expect(r.dueTime!.year, expected.year);
      expect(r.dueTime!.month, expected.month);
      expect(r.dueTime!.day, expected.day);
      expect(r.dueTime!.hour, 15);
      expect(r.title, contains('开会'));
    });

    test('汉字数字：下午四点 → 16:00', () {
      final r = service.parseTaskLocal('下午四点提交周报');
      expect(r.dueTime, isNotNull);
      expect(r.dueTime!.hour, 16);
    });

    test('无时间输入 → dueTime 为空', () {
      final r = service.parseTaskLocal('随便记一笔');
      expect(r.dueTime, isNull);
    });
  });

  group('parseTaskLocal 优先级关键词', () {
    test('紧急 → 高优先级，且关键词从标题移除', () {
      final r = service.parseTaskLocal('紧急修复登录');
      expect(r.priority, TaskPriority.high);
      expect(r.title.contains('紧急'), isFalse);
    });

    test('不急 → 低优先级（优先于"急"字判断）', () {
      final r = service.parseTaskLocal('这件事不急着做');
      expect(r.priority, TaskPriority.low);
    });

    test('默认中等优先级', () {
      final r = service.parseTaskLocal('明天下午3点开会');
      expect(r.priority, TaskPriority.medium);
    });
  });

  group('parseTaskLocal 标签与负责人', () {
    test('#工作 标签提取且不进标题', () {
      final r = service.parseTaskLocal('明天下午3点开会#工作');
      expect(r.tags, contains('工作'));
      expect(r.title.contains('#'), isFalse);
    });

    test('@张三 负责人提取', () {
      final r = service.parseTaskLocal('@张三 明天对齐需求');
      expect(r.assignee, '张三');
    });
  });
}
