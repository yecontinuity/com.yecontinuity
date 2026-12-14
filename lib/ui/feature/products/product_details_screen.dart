import 'package:material_ui/material_ui.dart';

/// TODO(temporário): ecrã provisório para confirmar a navegação depois de
/// publicar um artigo. Substituir pelo detalhe real
/// (`GET /api/products/{id}`).
class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: const Center(child: Text('Detalhe do produto')),
    );
  }
}
