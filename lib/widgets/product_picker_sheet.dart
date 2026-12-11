import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/category_model.dart';
import '../models/product_model.dart';
import '../utils/app_colors.dart';
import '../utils/app_sizes.dart';
import '../utils/app_strings.dart';
import '../utils/app_text_styles.dart';
import 'search_field.dart';

/// "Select Items" bottom sheet of Create a Deal: search box + checkbox list
/// of every product grouped by category, "Done" returns the checked ids
/// (`Get.back(result: ids)`, in check order). Closing it any other way
/// keeps the previous selection. 80% of the screen high (assumed).
class ProductPickerSheet extends StatefulWidget {
  const ProductPickerSheet({
    super.key,
    required this.products,
    required this.categories,
    required this.selectedIds,
  });

  final List<ProductModel> products;
  final List<CategoryModel> categories;
  final List<String> selectedIds;

  @override
  State<ProductPickerSheet> createState() => _ProductPickerSheetState();
}

class _ProductPickerSheetState extends State<ProductPickerSheet> {
  late final List<String> _selected = List.of(widget.selectedIds);
  String _query = '';

  /// Category name → matching products, in category order (products of an
  /// unknown category last, under their stored categoryName).
  List<(String, List<ProductModel>)> get _groups {
    final q = _query.trim().toLowerCase();
    final matching = widget.products
        .where((p) => q.isEmpty || p.name.toLowerCase().contains(q))
        .toList();
    final groups = <(String, List<ProductModel>)>[];
    final used = <String>{};
    for (final c in widget.categories) {
      final items = matching.where((p) => p.categoryId == c.id).toList();
      used.add(c.id);
      if (items.isNotEmpty) groups.add((c.name, items));
    }
    final rest = <String, List<ProductModel>>{};
    for (final p in matching.where((p) => !used.contains(p.categoryId))) {
      rest.putIfAbsent(p.categoryName, () => []).add(p);
    }
    groups.addAll(rest.entries.map((e) => (e.key, e.value)));
    return groups;
  }

  void _toggle(String id) => setState(() {
    if (!_selected.remove(id)) _selected.add(id);
  });

  @override
  Widget build(BuildContext context) {
    final groups = _groups;
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * AppSizes.pickerHeightFactor,
      // Material (not a coloured DecoratedBox) so the checkbox rows show
      // their ink.
      child: Material(
        color: AppColors.white,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSizes.bottomPanelRadius),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.pickerPadding,
                    AppSizes.pickerPadding,
                    AppSizes.pickerPadding / 2,
                    0,
                  ),
                  child: SizedBox(
                    height: AppSizes.pickerHeaderHeight,
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            AppStrings.selectItems,
                            style: AppTextStyles.aosTitle,
                          ),
                        ),
                        TextButton(
                          key: const ValueKey('picker-done'),
                          onPressed: () => Get.back(result: _selected),
                          child: const Text(
                            AppStrings.done,
                            style: AppTextStyles.pickerDone,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSizes.pickerPadding),
                  child: SearchField(
                    key: const ValueKey('picker-search'),
                    hint: AppStrings.searchItemsHint,
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.only(
                      bottom: AppSizes.pickerPadding,
                    ),
                    children: [
                      for (final (name, items) in groups) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.pickerPadding,
                          ),
                          child: Text(name, style: AppTextStyles.aosTitle),
                        ),
                        for (final p in items)
                          SizedBox(
                            height: AppSizes.pickerRowHeight,
                            child: CheckboxListTile(
                              key: ValueKey('picker-item-${p.id}'),
                              value: _selected.contains(p.id),
                              onChanged: (_) => _toggle(p.id),
                              activeColor: AppColors.primary,
                              dense: true,
                              controlAffinity: ListTileControlAffinity.leading,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: AppSizes.pickerPadding / 2,
                              ),
                              title: Text(
                                p.name,
                                style: AppTextStyles.categoryLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
