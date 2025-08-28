import 'package:flutter/material.dart';

class Smartphone {
  final String name;
  final String brand;
  final String chipset;
  final int ramGb;
  final int storageGb;
  final double priceUsd;

  const Smartphone({
    required this.name,
    required this.brand,
    required this.chipset,
    required this.ramGb,
    required this.storageGb,
    required this.priceUsd,
  });

  String details() {
    return '\nBrand: ' + brand +
        '\nChipset: ' + chipset +
        '\nRAM: ' + ramGb.toString() + ' GB' +
        '\nStorage: ' + storageGb.toString() + ' GB' +
        '\nPrice: \$' + priceUsd.toStringAsFixed(2);
  }
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smartphones',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a blue toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Smartphone List'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final List<Smartphone> smartphones = const [
    Smartphone(
      name: 'iPhone 15 Pro',
      brand: 'Apple',
      chipset: 'A17 Pro',
      ramGb: 8,
      storageGb: 256,
      priceUsd: 999,
    ),
    Smartphone(
      name: 'Galaxy S24 Ultra',
      brand: 'Samsung',
      chipset: 'Snapdragon 8 Gen 3',
      ramGb: 12,
      storageGb: 512,
      priceUsd: 1299,
    ),
    Smartphone(
      name: 'Pixel 8 Pro',
      brand: 'Google',
      chipset: 'Tensor G3',
      ramGb: 12,
      storageGb: 256,
      priceUsd: 999,
    ),
    Smartphone(
      name: 'OnePlus 12',
      brand: 'OnePlus',
      chipset: 'Snapdragon 8 Gen 3',
      ramGb: 16,
      storageGb: 512,
      priceUsd: 899,
    ),
    Smartphone(
      name: 'Xiaomi 14 Pro',
      brand: 'Xiaomi',
      chipset: 'Snapdragon 8 Gen 3',
      ramGb: 12,
      storageGb: 256,
      priceUsd: 799,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
    return Scaffold(
      appBar: AppBar(
        // TRY THIS: Try changing the color here to a specific color (to
        // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
        // change color while the other colors stay the same.
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        // Here we take the value from the MyHomePage object that was created by
        // the App.build method, and use it to set our appbar title.
        title: Text(widget.title),
      ),
      body: ListView.builder(
        itemCount: smartphones.length,
        itemBuilder: (context, index) {
          final phone = smartphones[index];
          return ListTile(
            leading: CircleAvatar(child: Text(phone.brand[0])),
            title: Text(phone.name),
            subtitle: Text(phone.brand),
            trailing: TextButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context)
                  ..clearSnackBars()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(phone.name + phone.details()),
                      duration: const Duration(seconds: 3),
                    ),
                  );
              },
              icon: const Icon(Icons.info_outline),
              label: const Text('Details'),
            ),
          );
        },
      ),
    );
  }
}
