import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/admin_deals_controller.dart';
import '../../utils/app_assets.dart';
import '../../utils/app_sizes.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/back_title_bar.dart';
import '../../widgets/deal_card.dart';
import '../../widgets/square_icon_button.dart';

/// Admin "Deals" (drawer → Deals): back 40 · "Deals" · greenplus (→ Create
/// a Deal). Deal cards (sides 16, 10 apart) with the active switch and the
/// edit circle (→ Edit Deal).
class DealsListView extends GetView<AdminDealsController> {
  const DealsListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSizes.adminCatTopBarTop),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.homePaddingH,
              ),
              child: BackTitleBar(
                title: AppStrings.deals,
                buttonSize: AppSizes.adminMenuButtonSize,
                onBack: controller.goBack,
                trailing: SquareIconButton(
                  key: const ValueKey('admin-add-deal'),
                  asset: AppAssets.iconGreenPlus,
                  iconSize: AppSizes.adminPlusIconSize,
                  semanticLabel: AppStrings.addDeal,
                  onTap: controller.openCreate,
                ),
              ),
            ),
            const SizedBox(height: AppSizes.dealsListTop),
            Expanded(
              child: Obx(() {
                final deals = controller.deals;
                if (deals.isEmpty) {
                  return const Center(
                    child: Text(
                      AppStrings.noDealsYet,
                      style: AppTextStyles.emptyState,
                      textAlign: TextAlign.center,
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.adminOrdersPaddingH,
                    0,
                    AppSizes.adminOrdersPaddingH,
                    AppSizes.adminListBottom,
                  ),
                  itemCount: deals.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSizes.adminOrderCardGap),
                  itemBuilder: (_, i) => DealCard(
                    key: ValueKey('deal-card-${deals[i].id}'),
                    deal: deals[i],
                    onActiveChanged: (v) =>
                        controller.toggleActive(deals[i], v),
                    onEdit: () => controller.openEdit(deals[i]),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
