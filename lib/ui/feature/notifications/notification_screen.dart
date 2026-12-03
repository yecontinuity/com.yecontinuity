import 'package:material_ui/material_ui.dart';

class NotificationScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: colors.primary),
        title: Text(
          'Notifications',
          style: TextStyle(color: colors.primary),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: Icon(
              Icons.settings,
              color: colors.primary,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            spacing: 8,
            children: [
              NotificationItem(),
              NotificationItem(),
              NotificationItem(),
            ],
          ),
        ),
      ),
    );
  }
}

class NotificationItem extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.onPrimary,
        borderRadius: BorderRadius.circular(5),
        border: BoxBorder.all(color: colors.primary, width: 0.1),
        boxShadow: [
          BoxShadow(
            color: colors.onSecondary,
            blurStyle: BlurStyle.inner,
            blurRadius: 5,
            spreadRadius: 0.5,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: ListTile(
        leading: Icon(
          Icons.notifications_active,
          color: colors.primary,
        ),
        title: Row(
          children: [
            Text(
              'Nova mensagem 1',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: colors.primary,
              ),
            ),
            Spacer(),
            Text(
              '02 dez 2026',
              style: TextStyle(fontSize: 12, color: colors.primary),
            ),
            SizedBox(width: 5),
            Icon(
              Icons.circle,
              size: 12,
              color: colors.error,
            ),
          ],
        ),
        subtitle: RichText(
          text: TextSpan(
            text: "Olá, o artigo ainda está disponível? Olá, o artigo ainda está disponível?",
            style: TextStyle(color: colors.primary),
          ),
        ),
      ),
    );
  }
}
