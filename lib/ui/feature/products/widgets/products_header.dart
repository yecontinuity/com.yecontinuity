import 'package:material_ui/material_ui.dart';
import 'package:yecontinuity/routing/router.dart';
import 'package:yecontinuity/ui/feature/products/widgets/search_field.dart';

class ProductsHeader extends StatelessWidget {
  const ProductsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          const Expanded(child: SearchField()),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              // push the notifications screen
              const NotificationsRoute().push(context);
            },
            child: Badge(
              label: Text('9'),
              child: Icon(
                Icons.notifications_outlined,
                color: colors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
