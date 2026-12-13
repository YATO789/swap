// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../app_review_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appReviewRepository)
final appReviewRepositoryProvider = AppReviewRepositoryProvider._();

final class AppReviewRepositoryProvider
    extends
        $FunctionalProvider<
          AppReviewRepository,
          AppReviewRepository,
          AppReviewRepository
        >
    with $Provider<AppReviewRepository> {
  AppReviewRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appReviewRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appReviewRepositoryHash();

  @$internal
  @override
  $ProviderElement<AppReviewRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AppReviewRepository create(Ref ref) {
    return appReviewRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppReviewRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppReviewRepository>(value),
    );
  }
}

String _$appReviewRepositoryHash() =>
    r'86f60f16144323979eed1bbcc14184d4cbeb0faf';
