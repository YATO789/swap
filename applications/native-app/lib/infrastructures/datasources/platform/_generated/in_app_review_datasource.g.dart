// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../in_app_review_datasource.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(inAppReviewDatasource)
final inAppReviewDatasourceProvider = InAppReviewDatasourceProvider._();

final class InAppReviewDatasourceProvider
    extends
        $FunctionalProvider<
          InAppReviewDatasource,
          InAppReviewDatasource,
          InAppReviewDatasource
        >
    with $Provider<InAppReviewDatasource> {
  InAppReviewDatasourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inAppReviewDatasourceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inAppReviewDatasourceHash();

  @$internal
  @override
  $ProviderElement<InAppReviewDatasource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  InAppReviewDatasource create(Ref ref) {
    return inAppReviewDatasource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InAppReviewDatasource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InAppReviewDatasource>(value),
    );
  }
}

String _$inAppReviewDatasourceHash() =>
    r'439f011c7d73404f05adbcd20b84b90d8acaf145';
