// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'menu_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(menuStream)
const menuStreamProvider = MenuStreamProvider._();

final class MenuStreamProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<MenuModel>>,
          List<MenuModel>,
          Stream<List<MenuModel>>
        >
    with $FutureModifier<List<MenuModel>>, $StreamProvider<List<MenuModel>> {
  const MenuStreamProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'menuStreamProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$menuStreamHash();

  @$internal
  @override
  $StreamProviderElement<List<MenuModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<MenuModel>> create(Ref ref) {
    return menuStream(ref);
  }
}

String _$menuStreamHash() => r'16cdde3d2095258e09bbd79ec3133ade1a75d982';

@ProviderFor(MenuController)
const menuControllerProvider = MenuControllerProvider._();

final class MenuControllerProvider
    extends $NotifierProvider<MenuController, AsyncValue<void>> {
  const MenuControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'menuControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$menuControllerHash();

  @$internal
  @override
  MenuController create() => MenuController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<void> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<void>>(value),
    );
  }
}

String _$menuControllerHash() => r'4611b04cee3c4229bf08fbfa803b297cfef4704e';

abstract class _$MenuController extends $Notifier<AsyncValue<void>> {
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
