import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../domains/app_review/review_milestone.dart';
import '../../../infrastructures/repositories/app_review_repository.dart';
import '../../../l10n/l10n.dart';

/// 開発中だけ出るリボンから開く、動きを試すための操作を集めたページ。
class DebugPage extends HookConsumerWidget {
  const DebugPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final appReview = ref.watch(appReviewRepositoryProvider);
    final diaryWrittenCount = useState(appReview.diaryWrittenCount);

    /// 日記を書いた回数を入れ直す。次に書いた1回で数が1つ増え、レビューを頼む回数なら頼む。
    Future<void> editDiaryWrittenCount() async {
      final count = await showDialog<int>(
        context: context,
        builder: (_) {
          return _CountDialog(initialCount: diaryWrittenCount.value);
        },
      );
      if (count == null) return;
      await appReview.saveDiaryWrittenCount(count);
      diaryWrittenCount.value = count;
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.debugTitle)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.star_outline),
            title: Text(l10n.debugDiaryWrittenCount),
            subtitle: Text(
              l10n.debugDiaryWrittenCountDescription(
                diaryWrittenCount.value,
                nextReviewMilestone(diaryWrittenCount.value),
              ),
            ),
            onTap: editDiaryWrittenCount,
          ),
        ],
      ),
    );
  }
}

/// 日記を書いた回数を入れるダイアログ。保存したら入れた回数を返す。
class _CountDialog extends HookWidget {
  const _CountDialog({required this.initialCount});

  final int initialCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final controller = useTextEditingController(text: '$initialCount');
    final count = int.tryParse(useValueListenable(controller).text);

    void save() {
      if (count == null) return;
      Navigator.of(context).pop(count);
    }

    return AlertDialog(
      title: Text(l10n.debugDiaryWrittenCount),
      content: TextField(
        controller: controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onSubmitted: (_) => save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: count == null ? null : save,
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }
}
