import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../models/category_model.dart';
import '../models/deal_model.dart';
import '../models/product_model.dart';
import '../services/menu_service.dart';
import '../services/photo_service.dart';
import '../utils/app_strings.dart';
import '../utils/firestore_writes.dart';
import '../utils/menu_photo_picker.dart';
import '../utils/validators.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/product_picker_sheet.dart';

/// Figma "Create a Deal" (edit mode: "Edit Deal"): Title, photo, Select
/// Items (at least 2, bottom-sheet checklist), Set Price, Discount.
///
/// Route argument: the [DealModel] to edit, or none. Saving follows the
/// admin write pattern (validate → start → back → snackbar) for every
/// deal, the seeded one included.
class DealFormController extends GetxController {
  DealFormController(this._menu, this._photos, {DealModel? editing})
    : editing =
          editing ??
          (Get.arguments is DealModel ? Get.arguments as DealModel : null);

  final MenuService _menu;
  final PhotoService _photos;

  /// Minimum number of items in a deal.
  static const int minItems = 2;

  final DealModel? editing;
  bool get isEdit => editing != null;

  final formKey = GlobalKey<FormState>();
  late final titleController = TextEditingController(text: editing?.title);
  late final priceController = TextEditingController(
    text: editing == null ? null : '${editing!.price}',
  );
  late final discountController = TextEditingController(
    text: (editing?.discount ?? 0) > 0 ? '${editing!.discount}' : null,
  );

  final products = <ProductModel>[].obs;
  final categories = <CategoryModel>[].obs;

  /// Chosen product ids, in pick order.
  late final selectedIds = <String>[...?editing?.productIds].obs;

  /// "Select at least 2 items" after a failed save, cleared on pick.
  final itemsError = RxnString();

  late final imageBase64 = RxnString(editing?.imageBase64);
  String? get imageAsset => editing?.imageAsset;

  StreamSubscription<List<ProductModel>>? _productsSub;
  StreamSubscription<List<CategoryModel>>? _categoriesSub;

  @override
  void onInit() {
    super.onInit();
    _productsSub = _menu.watchProducts().listen(
      products.assignAll,
      onError: (Object _) {},
    );
    _categoriesSub = _menu.watchCategories().listen(
      categories.assignAll,
      onError: (Object _) {},
    );
  }

  /// Names of the chosen items: the live product name, else the name saved
  /// on the deal (e.g. a product since deleted).
  List<String> get selectedNames {
    final saved = <String, String>{
      if (editing != null)
        for (var i = 0; i < editing!.productIds.length; i++)
          if (i < editing!.itemNames.length)
            editing!.productIds[i]: editing!.itemNames[i],
    };
    return [
      for (final id in selectedIds)
        products.firstWhereOrNull((p) => p.id == id)?.name ?? saved[id] ?? id,
    ];
  }

  /// "Peri Peri Pizza Small, Zinger Burger" ('' = hint). Read inside Obx.
  String get selectedText => selectedNames.join(', ');

  void setSelected(List<String> ids) {
    selectedIds.assignAll(ids);
    if (ids.length >= minItems) itemsError.value = null;
  }

  /// Searchable checklist grouped by category; "Done" returns the ids.
  Future<void> openItemPicker() async {
    final result = await Get.bottomSheet<List<String>>(
      ProductPickerSheet(
        products: List.of(products),
        categories: List.of(categories),
        selectedIds: List.of(selectedIds),
      ),
      isScrollControlled: true,
    );
    if (result != null) setSelected(result);
  }

  String? validateDiscount(String? value) =>
      Validators.menuDiscount(value, priceController.text);

  Future<void> pickPhoto() async {
    final encoded = await MenuPhotoPicker.pick(_photos);
    if (encoded != null) imageBase64.value = encoded;
  }

  /// The deal the form describes (call only after validation).
  DealModel buildDeal() => DealModel(
    id: editing?.id ?? '',
    title: titleController.text.trim(),
    productIds: List.of(selectedIds),
    itemNames: selectedNames,
    price: int.parse(priceController.text.trim()),
    discount: int.tryParse(discountController.text.trim()) ?? 0,
    imageAsset: editing?.imageAsset,
    imageBase64: imageBase64.value,
    isActive: editing?.isActive ?? true,
    createdAt: editing?.createdAt,
  );

  /// Set once the screen is closing (a double tap must not write twice).
  bool _closed = false;

  void save() {
    if (_closed) return;
    final fieldsOk = formKey.currentState?.validate() ?? false;
    final itemsOk = selectedIds.length >= minItems;
    itemsError.value = itemsOk ? null : AppStrings.selectAtLeastTwo;
    if (!fieldsOk || !itemsOk) return;
    final deal = buildDeal();
    _closed = true;
    FirestoreWrites.fireAndReport(
      isEdit ? _menu.updateDeal(deal) : _menu.addDeal(deal),
      close: Get.back,
      successTitle: isEdit ? AppStrings.dealUpdated : AppStrings.dealCreated,
      successMessage: deal.title,
    );
  }

  /// Edit mode "Delete Deal": confirm → start the delete → back → snackbar.
  Future<void> deleteDeal() async {
    final deal = editing;
    if (deal == null || _closed) return;
    final ok = await AppDialogs.confirm(
      title: AppStrings.deleteDealTitle,
      message: AppStrings.deleteDealMessage(deal.title),
      confirmText: AppStrings.delete,
      destructive: true,
    );
    if (!ok || _closed) return;
    _closed = true;
    FirestoreWrites.fireAndReport(
      _menu.deleteDeal(deal.id),
      close: Get.back,
      successTitle: AppStrings.dealDeleted,
      successMessage: deal.title,
    );
  }

  void goBack() => Get.back();

  @override
  void onClose() {
    _productsSub?.cancel();
    _categoriesSub?.cancel();
    titleController.dispose();
    priceController.dispose();
    discountController.dispose();
    super.onClose();
  }
}
