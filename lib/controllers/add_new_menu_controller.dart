import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../models/category_model.dart';
import '../models/product_model.dart';
import '../services/menu_service.dart';
import '../services/photo_service.dart';
import '../utils/app_strings.dart';
import '../utils/firestore_writes.dart';
import '../utils/menu_photo_picker.dart';
import '../utils/validators.dart';
import '../widgets/action_sheet.dart';
import '../widgets/app_dialogs.dart';

/// Figma "Add New Menu" (add) / "Edit Menu" (edit): photo (base64), Title,
/// Category (bottom-sheet picker), Set Price, Discount → MenuService.
///
/// Route argument: the [ProductModel] to edit, or [addArguments] (add with
/// a category preselected), or none (add).
class AddNewMenuController extends GetxController {
  AddNewMenuController(this._menu, this._photos);

  final MenuService _menu;
  final PhotoService _photos;

  static const String categoryIdKey = 'categoryId';

  /// Argument for "add with [categoryId] preselected".
  static Map<String, String> addArguments(String categoryId) => {
    categoryIdKey: categoryId,
  };

  /// The product being edited, or null when adding.
  late final ProductModel? editing = Get.arguments is ProductModel
      ? Get.arguments as ProductModel
      : null;

  bool get isEdit => editing != null;

  final formKey = GlobalKey<FormState>();
  late final titleController = TextEditingController(text: editing?.name);
  late final priceController = TextEditingController(
    text: editing == null ? null : '${editing!.price}',
  );
  late final discountController = TextEditingController(
    text: (editing?.discount ?? 0) > 0 ? '${editing!.discount}' : null,
  );

  /// Live categories (picker list).
  final categories = <CategoryModel>[].obs;

  /// Chosen category id (preselected from the argument / edited product).
  final selectedCategoryId = RxnString();

  /// "Please select a category" after a failed Add, cleared on pick.
  final categoryError = RxnString();

  /// Picked / existing upload (base64); the seeded asset is kept as is.
  late final imageBase64 = RxnString(editing?.imageBase64);
  String? get imageAsset => editing?.imageAsset;

  final isSaving = false.obs;

  StreamSubscription<List<CategoryModel>>? _categoriesSub;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    selectedCategoryId.value =
        editing?.categoryId ??
        (args is Map && args[categoryIdKey] is String
            ? args[categoryIdKey] as String
            : null);
    _categoriesSub = _menu.watchCategories().listen(
      categories.assignAll,
      onError: (Object _) {},
    );
  }

  /// The chosen category once the list has it (read in Obx).
  CategoryModel? get selectedCategory {
    final id = selectedCategoryId.value;
    return id == null ? null : categories.firstWhereOrNull((c) => c.id == id);
  }

  void selectCategory(CategoryModel category) {
    selectedCategoryId.value = category.id;
    categoryError.value = null;
  }

  /// Bottom sheet listing every category (text rows).
  void openCategoryPicker() => Get.bottomSheet(
    ActionSheet(
      actions: [
        for (final c in categories)
          SheetAction(label: c.name, onTap: () => selectCategory(c)),
      ],
    ),
    isScrollControlled: true,
  );

  String? validateDiscount(String? value) =>
      Validators.menuDiscount(value, priceController.text);

  /// Gallery (max 600 wide, JPEG 70) → base64; over 700 KB → snackbar.
  Future<void> pickPhoto() async {
    final encoded = await MenuPhotoPicker.pick(_photos);
    if (encoded != null) imageBase64.value = encoded;
  }

  /// The product the form describes (call only after validation).
  ProductModel buildProduct(CategoryModel category) {
    final discount = int.tryParse(discountController.text.trim()) ?? 0;
    return ProductModel(
      id: editing?.id ?? '',
      name: titleController.text.trim(),
      categoryId: category.id,
      categoryName: category.name,
      price: int.parse(priceController.text.trim()),
      discount: discount,
      imageAsset: editing?.imageAsset,
      imageBase64: imageBase64.value,
      isAvailable: editing?.isAvailable ?? true,
      createdAt: editing?.createdAt,
    );
  }

  /// Set once the screen is closing (a double tap must not write twice).
  bool _closed = false;

  /// Validates everything (local, no network), STARTS the create / update
  /// without awaiting the server, goes back, then confirms; a server error
  /// still shows a red snackbar (`FirestoreWrites.fireAndReport`).
  void save() {
    if (_closed || isSaving.value) return;
    final fieldsOk = formKey.currentState?.validate() ?? false;
    final category = selectedCategory;
    categoryError.value = category == null ? AppStrings.categoryRequired : null;
    if (!fieldsOk || category == null) return;
    final product = buildProduct(category);
    isSaving.value = true;
    final write = isEdit
        ? _menu.updateProduct(product)
        : _menu.addProduct(product);
    isSaving.value = false;
    _closed = true;
    FirestoreWrites.fireAndReport(
      write,
      close: Get.back,
      successTitle: isEdit ? AppStrings.itemUpdated : AppStrings.itemAdded,
      successMessage: product.name,
    );
  }

  /// Edit mode "Delete Item": confirm → start the delete → back → snackbar.
  Future<void> deleteItem() async {
    final product = editing;
    if (product == null || _closed) return;
    final ok = await AppDialogs.confirm(
      title: AppStrings.deleteItemTitle,
      message: AppStrings.deleteItemMessage(product.name),
      confirmText: AppStrings.delete,
      destructive: true,
    );
    if (!ok || _closed) return;
    _closed = true;
    FirestoreWrites.fireAndReport(
      _menu.deleteProduct(product.id),
      close: Get.back,
      successTitle: AppStrings.itemDeleted,
      successMessage: product.name,
    );
  }

  void goBack() => Get.back();

  @override
  void onClose() {
    _categoriesSub?.cancel();
    titleController.dispose();
    priceController.dispose();
    discountController.dispose();
    super.onClose();
  }
}
