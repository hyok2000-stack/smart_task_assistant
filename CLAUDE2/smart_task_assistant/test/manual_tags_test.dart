import 'package:flutter_test/flutter_test.dart';
import 'package:smart_task_assistant/models/tag.dart';

void main() {
  test('陌生标签不会自动加入，手动创建后才能匹配', () {
    final tags = <Tag>[];
    const names = [' AlphaTeam ', 'alphateam', ' ', '未知标签'];
    expect(Tag.matchExisting(names, tags), isEmpty);
    tags.add(Tag(id: 'manual', name: 'AlphaTeam'));
    expect(Tag.matchExisting(names, tags), [tags.single]);
    expect(tags, hasLength(1));
  });

  test('保留默认标签', () {
    final tag = Tag.getDefaultTags().first;
    expect(Tag.matchExisting([tag.name], []).single.id, tag.id);
  });
}
