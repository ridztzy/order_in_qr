// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'table_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(tableStream)
const tableStreamProvider = TableStreamProvider._();

final class TableStreamProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TableModel>>,
          List<TableModel>,
          Stream<List<TableModel>>
        >
    with $FutureModifier<List<TableModel>>, $StreamProvider<List<TableModel>> {
  const TableStreamProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tableStreamProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tableStreamHash();

  @$internal
  @override
  $StreamProviderElement<List<TableModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TableModel>> create(Ref ref) {
    return tableStream(ref);
  }
}

String _$tableStreamHash() => r'6d0e906778b4dd104a04902a503c561dfc5fae48';

@ProviderFor(TableController)
const tableControllerProvider = TableControllerProvider._();

final class TableControllerProvider
    extends $NotifierProvider<TableController, AsyncValue<void>> {
  const TableControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tableControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tableControllerHash();

  @$internal
  @override
  TableController create() => TableController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$tableControllerHash() => r'1b9a4b0b4899710e109a172baa9b535e57c76e4c';

abstract class _$TableController extends $Notifier<AsyncValue<void>> {
  AsyncValue<void> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final created = build();
    final ref = this.ref as $Ref<AsyncValue<void>, AsyncValue<void>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, AsyncValue<void>>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    element.handleValue(ref, created);
  }
}
