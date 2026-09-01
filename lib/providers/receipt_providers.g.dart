// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'receipt_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(People)
final peopleProvider = PeopleProvider._();

final class PeopleProvider extends $NotifierProvider<People, List<Person>> {
  PeopleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'peopleProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$peopleHash();

  @$internal
  @override
  People create() => People();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Person> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Person>>(value),
    );
  }
}

String _$peopleHash() => r'78d4aa839e141196303f1d79234e061acf0fa54b';

abstract class _$People extends $Notifier<List<Person>> {
  List<Person> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<Person>, List<Person>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<Person>, List<Person>>,
              List<Person>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ActivePerson)
final activePersonProvider = ActivePersonProvider._();

final class ActivePersonProvider
    extends $NotifierProvider<ActivePerson, String?> {
  ActivePersonProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activePersonProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activePersonHash();

  @$internal
  @override
  ActivePerson create() => ActivePerson();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$activePersonHash() => r'7cebcec10ab3a46b536e9ac48305e12f2e4fb419';

abstract class _$ActivePerson extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ReceiptItems)
final receiptItemsProvider = ReceiptItemsProvider._();

final class ReceiptItemsProvider
    extends $NotifierProvider<ReceiptItems, List<ReceiptItem>> {
  ReceiptItemsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'receiptItemsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$receiptItemsHash();

  @$internal
  @override
  ReceiptItems create() => ReceiptItems();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<ReceiptItem> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<ReceiptItem>>(value),
    );
  }
}

String _$receiptItemsHash() => r'c42c00c2dc333b6d7f5d743fcca246bc4310bf76';

abstract class _$ReceiptItems extends $Notifier<List<ReceiptItem>> {
  List<ReceiptItem> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<ReceiptItem>, List<ReceiptItem>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<ReceiptItem>, List<ReceiptItem>>,
              List<ReceiptItem>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
