import 'package:flutter/material.dart';

void main() => runApp(const WidgetLabApp());

class WidgetLabApp extends StatelessWidget {
  const WidgetLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '오늘 지출',
      theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
      home: const SpendScreen(),
    );
  }
}

/// 카테고리 하나: 이름, 아이콘, 한 번 누를 때 더할 금액.
class Category {
  const Category(this.name, this.icon, this.price);
  final String name;
  final IconData icon;
  final int price;
}

const categories = [
  Category('식비', Icons.restaurant, 8000),
  Category('배달', Icons.delivery_dining, 20000),
  Category('교통', Icons.directions_bus, 1500),
  Category('게임 과금', Icons.sports_esports, 5500),
];

String won(int v) =>
    '${v.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',')}원';

/// 카테고리를 누르면 오늘 쓴 돈이 늘고, 초기화하면 0원이 되는 화면.
class SpendScreen extends StatefulWidget {
  const SpendScreen({super.key});

  @override
  State<SpendScreen> createState() => _SpendScreenState();
}

class _SpendScreenState extends State<SpendScreen> {
  int _total = 0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('오늘 지출')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(Icons.account_balance_wallet, size: 40, color: scheme.primary),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('오늘 쓴 돈'),
                    Text(
                      won(_total),
                      key: const Key('total'),
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                for (final c in categories)
                  ListTile(
                    leading: Icon(c.icon),
                    title: Text(c.name),
                    subtitle: Text('누를 때마다 ${won(c.price)}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.add_circle),
                      tooltip: '${c.name} 추가',
                      onPressed: () => setState(() => _total += c.price),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: OutlinedButton.icon(
              onPressed: () => setState(() => _total = 0),
              icon: const Icon(Icons.refresh),
              label: const Text('초기화'),
            ),
          ),
        ],
      ),
    );
  }
}
