import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/cart_controller.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/back_title_bar.dart';
import '../../widgets/cart_item_card.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/link_text.dart';

/// Figma frame "Cart" (Cart tab of HomeView, above its bottom nav).
/// Top bar like Categories · first card top 108 · cards 98 high, 16 apart ·
/// "Add More Food" 30 below the last card · "Proceed to Order" (46 high)
/// fixed 14 above the bottom nav.
class CartView extends GetView<CartController> {
  const CartView({super.key, required this.onBack, required this.onAddMore});

  /// Back button: HomeView switches to the Home tab.
  final VoidCallback onBack;

  /// "Add More Food": HomeView switches to the Home tab.
  final VoidCallback onAddMore;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.homePaddingH),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSizes.catTopBarTop),
            BackTitleBar(title: AppStrings.cart, onBack: onBack),
            Expanded(
              child: Obx(() {
                final items = controller.items;
                if (items.isEmpty) return _EmptyCart(onAddMore: onAddMore);
                return ListView.builder(
                  padding: const EdgeInsets.only(
                    top: AppSizes.cartTopBarToList,
                    bottom: AppSizes.cartListBottomPadding,
                  ),
                  itemCount: items.length + 1,
                  itemBuilder: (_, i) {
                    if (i == items.length) {
                      return Padding(
                        padding: const EdgeInsets.only(
                          top: AppSizes.cartListToAddMore,
                        ),
                        child: Center(child: _AddMoreFood(onTap: onAddMore)),
                      );
                    }
                    final item = items[i];
                    return Padding(
                      padding: EdgeInsets.only(
                        top: i == 0 ? 0 : AppSizes.cartCardSpacing,
                      ),
                      child: CartItemCard(
                        key: ValueKey(item.id),
                        item: item,
                        onIncrement: () => controller.increment(item.id),
                        onDecrement: () => controller.decrement(item.id),
                        onRemove: () => controller.remove(item.id),
                      ),
                    );
                  },
                );
              }),
            ),
            Obx(
              () => controller.isEmpty
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppSizes.proceedButtonBottom,
                      ),
                      child: CustomButton(
                        text: AppStrings.proceedToOrder,
                        onPressed: controller.proceedToOrder,
                        height: AppSizes.proceedButtonHeight,
                        radius: AppSizes.proceedButtonRadius,
                        textStyle: AppTextStyles.proceedButton,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart({required this.onAddMore});

  final VoidCallback onAddMore;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(AppStrings.cartEmpty, style: AppTextStyles.emptyState),
            const SizedBox(height: AppSizes.cartEmptyToLink),
            _AddMoreFood(onTap: onAddMore),
          ],
        ),
      ),
    );
  }
}

/// "Add More Food": Poppins 500 14 teal, no underline.
class _AddMoreFood extends StatelessWidget {
  const _AddMoreFood({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LinkText(
      text: AppStrings.addMoreFood,
      onTap: onTap,
      style: AppTextStyles.addMoreFood,
    );
  }
}
