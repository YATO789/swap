import 'package:flutter/material.dart';
import 'package:swap/infrastructures/datasources/stores/preferences_store.dart';

/// 端末に保存せず、設定をメモリに覚えておく。
class FakePreferencesStore implements PreferencesStore {
  FakePreferencesStore({
    this.diaryBookPaged = true,
    Set<String>? postDiaryBookIds,
    this.pinnedDiaryBookIds = const [],
    this.postHintVisible = true,
    this.themeMode = ThemeMode.system,
    this.updateSkippedAt,
    this.notificationPermissionSkipped = false,
    this.diaryReminderEnabled = true,
    this.diaryReminderTime = const TimeOfDay(hour: 21, minute: 0),
    this.diaryWrittenCount = 0,
  }) : postDiaryBookIds = postDiaryBookIds ?? {};

  bool diaryBookPaged;
  bool diaryReminderEnabled;
  TimeOfDay diaryReminderTime;
  bool notificationPermissionSkipped;
  Set<String> postDiaryBookIds;
  List<String> pinnedDiaryBookIds;
  bool postHintVisible;
  ThemeMode themeMode;
  DateTime? updateSkippedAt;
  int diaryWrittenCount;

  @override
  bool readDiaryBookPaged() => diaryBookPaged;

  @override
  Future<void> saveDiaryBookPaged(bool paged) async {
    diaryBookPaged = paged;
  }

  @override
  Set<String> readPostDiaryBookIds() => postDiaryBookIds;

  @override
  Future<void> savePostDiaryBookIds(Set<String> diaryBookIds) async {
    postDiaryBookIds = diaryBookIds;
  }

  @override
  List<String> readPinnedDiaryBookIds() => pinnedDiaryBookIds;

  @override
  Future<void> savePinnedDiaryBookIds(List<String> diaryBookIds) async {
    pinnedDiaryBookIds = diaryBookIds;
  }

  @override
  bool readPostHintVisible() => postHintVisible;

  @override
  Future<void> savePostHintVisible(bool visible) async {
    postHintVisible = visible;
  }

  @override
  ThemeMode readThemeMode() => themeMode;

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    themeMode = mode;
  }

  @override
  DateTime? readUpdateSkippedAt() => updateSkippedAt;

  @override
  Future<void> saveUpdateSkippedAt(DateTime skippedAt) async {
    updateSkippedAt = skippedAt;
  }

  @override
  bool readNotificationPermissionSkipped() => notificationPermissionSkipped;

  @override
  Future<void> saveNotificationPermissionSkipped(bool skipped) async {
    notificationPermissionSkipped = skipped;
  }

  @override
  bool readDiaryReminderEnabled() => diaryReminderEnabled;

  @override
  Future<void> saveDiaryReminderEnabled(bool enabled) async {
    diaryReminderEnabled = enabled;
  }

  @override
  TimeOfDay readDiaryReminderTime() => diaryReminderTime;

  @override
  Future<void> saveDiaryReminderTime(TimeOfDay time) async {
    diaryReminderTime = time;
  }

  @override
  int readDiaryWrittenCount() => diaryWrittenCount;

  @override
  Future<void> saveDiaryWrittenCount(int count) async {
    diaryWrittenCount = count;
  }
}
