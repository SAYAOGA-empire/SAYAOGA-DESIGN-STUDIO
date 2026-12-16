
import 'package:flutter/material.dart';

void main() {
  runApp(const SayaogaApp());
}

const navy = Color(0xFF101B35);
const gold = Color(0xFFD4AF37);

class SayaogaApp extends StatelessWidget {
  const SayaogaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SAYAOGA DESIGN STUDIO',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: navy,
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          brightness: Brightness.dark,
        ),
      ),
      home: const StudioPage(),
    );
  }
}

class DesignElement {
  String type;
  String text;
  Color color;
  double x;
  double y;

  DesignElement({
    required this.type,
    this.text = '',
    this.color = gold,
    this.x = 30,
    this.y = 30,
  });
}

class StudioPage extends StatefulWidget {
  const StudioPage({super.key});

  @override
  State<StudioPage> createState() => _StudioPageState();
}

class _StudioPageState extends State<StudioPage> {
  final List<DesignElement> elements = [];
  int selected = -1;
  Color background = Colors.white;

  final List<Color> colors = [
    gold,
    Colors.white,
    Colors.black,
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.purple,
  ];

  void addText() async {
    final controller = TextEditingController();

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter un texte'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Votre texte ici...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, controller.text),
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );

    if (result != null && result.trim().isNotEmpty) {
      setState(() {
        elements.add(DesignElement(
          type: 'text',
          text: result,
          x: 30,
          y: 50,
        ));
        selected = elements.length - 1;
      });
    }
  }

  void addShape(String type) {
    setState(() {
      elements.add(DesignElement(
        type: type,
        x: 50,
        y: 80,
      ));
      selected = elements.length - 1;
    });
  }

  void deleteElement() {
    if (selected < 0 || selected >= elements.length) return;
    setState(() {
      elements.removeAt(selected);
      selected = -1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SAYAOGA',
              style: TextStyle(
                color: gold,
                fontWeight: FontWeight.bold,
                letterSpacing: 3,
              ),
            ),
            Text(
              'DESIGN STUDIO',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Supprimer la sélection',
            onPressed: deleteElement,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            child: const Row(
              children: [
                Icon(Icons.auto_awesome, color: gold),
                SizedBox(width: 10),
                Text(
                  'STUDIO DE CRÉATION',
                  style: TextStyle(
                    color: gold,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 0.75,
                child: Container(
                  margin: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: background,
                    border: Border.all(color: gold, width: 2),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black38,
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Stack(
                        clipBehavior: Clip.hardEdge,
                        children: [
                          for (int i = 0;
                              i < elements.length;
                              i++)
                            Positioned(
                              left: elements[i].x,
                              top: elements[i].y,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() => selected = i);
                                },
                                onPanUpdate: (details) {
                                  setState(() {
                                    selected = i;
                                    elements[i].x =
                                        (elements[i].x +
                                                details.delta.dx)
                                            .clamp(
                                                0,
                                                constraints.maxWidth -
                                                    40);
                                    elements[i].y =
                                        (elements[i].y +
                                                details.delta.dy)
                                            .clamp(
                                                0,
                                                constraints.maxHeight -
                                                    40);
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    border: selected == i
                                        ? Border.all(
                                            color: Colors.blue,
                                            width: 2,
                                          )
                                        : null,
                                  ),
                                  child: elements[i].type == 'text'
                                      ? Text(
                                          elements[i].text,
                                          style: TextStyle(
                                            color: elements[i].color,
                                            fontSize: 22,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        )
                                      : Container(
                                          width: 65,
                                          height: 65,
                                          decoration: BoxDecoration(
                                            color: elements[i].color,
                                            shape: elements[i].type ==
                                                    'circle'
                                                ? BoxShape.circle
                                                : BoxShape.rectangle,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          Container(
            color: const Color(0xFF192744),
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                const Text(
                  'OUTILS DE CRÉATION',
                  style: TextStyle(
                    color: gold,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    toolButton(
                      Icons.text_fields,
                      'Texte',
                      addText,
                    ),
                    toolButton(
                      Icons.crop_square,
                      'Carré',
                      () => addShape('rectangle'),
                    ),
                    toolButton(
                      Icons.circle_outlined,
                      'Cercle',
                      () => addShape('circle'),
                    ),
                    toolButton(
                      Icons.delete,
                      'Effacer',
                      deleteElement,
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                const Text(
                  'COULEURS',
                  style: TextStyle(color: gold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  children: [
                    for (final color in colors)
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            if (selected >= 0 &&
                                selected < elements.length) {
                              elements[selected].color = color;
                            } else {
                              background = color;
                            }
                          });
                        },
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: color,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Vision - Innovation - Excellence',
                  style: TextStyle(
                    color: gold,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget toolButton(
    IconData icon,
    String label,
    VoidCallback action,
  ) {
    return FilledButton.tonalIcon(
      onPressed: action,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}

import 'package:flutter/material.dart';

void main() {
  runApp(const SayaogaApp());
}

const navy = Color(0xFF101B35);
const gold = Color(0xFFD4AF37);

class SayaogaApp extends StatelessWidget {
  const SayaogaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SAYAOGA DESIGN STUDIO',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: navy,
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          brightness: Brightness.dark,
        ),
      ),
      home: const StudioPage(),
    );
  }
}

class DesignElement {
  String type;
  String text;
  Color color;
  double x;
  double y;

  DesignElement({
    required this.type,
    this.text = '',
    this.color = gold,
    this.x = 30,
    this.y = 30,
  });
}

class StudioPage extends StatefulWidget {
  const StudioPage({super.key});

  @override
  State<StudioPage> createState() => _StudioPageState();
}

class _StudioPageState extends State<StudioPage> {
  final List<DesignElement> elements = [];
  int selected = -1;
  Color background = Colors.white;

  final List<Color> colors = [
    gold,
    Colors.white,
    Colors.black,
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.purple,
  ];

  void addText() async {
    final controller = TextEditingController();

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter un texte'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Votre texte ici...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, controller.text),
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );

    if (result != null && result.trim().isNotEmpty) {
      setState(() {
        elements.add(DesignElement(
          type: 'text',
          text: result,
          x: 30,
          y: 50,
        ));
        selected = elements.length - 1;
      });
    }
  }

  void addShape(String type) {
    setState(() {
      elements.add(DesignElement(
        type: type,
        x: 50,
        y: 80,
      ));
      selected = elements.length - 1;
    });
  }

  void deleteElement() {
    if (selected < 0 || selected >= elements.length) return;
    setState(() {
      elements.removeAt(selected);
      selected = -1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SAYAOGA',
              style: TextStyle(
                color: gold,
                fontWeight: FontWeight.bold,
                letterSpacing: 3,
              ),
            ),
            Text(
              'DESIGN STUDIO',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Supprimer la sélection',
            onPressed: deleteElement,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            child: const Row(
              children: [
                Icon(Icons.auto_awesome, color: gold),
                SizedBox(width: 10),
                Text(
                  'STUDIO DE CRÉATION',
                  style: TextStyle(
                    color: gold,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 0.75,
                child: Container(
                  margin: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: background,
                    border: Border.all(color: gold, width: 2),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black38,
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Stack(
                        clipBehavior: Clip.hardEdge,
                        children: [
                          for (int i = 0;
                              i < elements.length;
                              i++)
                            Positioned(
                              left: elements[i].x,
                              top: elements[i].y,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() => selected = i);
                                },
                                onPanUpdate: (details) {
                                  setState(() {
                                    selected = i;
                                    elements[i].x =
                                        (elements[i].x +
                                                details.delta.dx)
                                            .clamp(
                                                0,
                                                constraints.maxWidth -
                                                    40);
                                    elements[i].y =
                                        (elements[i].y +
                                                details.delta.dy)
                                            .clamp(
                                                0,
                                                constraints.maxHeight -
                                                    40);
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    border: selected == i
                                        ? Border.all(
                                            color: Colors.blue,
                                            width: 2,
                                          )
                                        : null,
                                  ),
                                  child: elements[i].type == 'text'
                                      ? Text(
                                          elements[i].text,
                                          style: TextStyle(
                                            color: elements[i].color,
                                            fontSize: 22,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        )
                                      : Container(
                                          width: 65,
                                          height: 65,
                                          decoration: BoxDecoration(
                                            color: elements[i].color,
                                            shape: elements[i].type ==
                                                    'circle'
                                                ? BoxShape.circle
                                                : BoxShape.rectangle,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          Container(
            color: const Color(0xFF192744),
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                const Text(
                  'OUTILS DE CRÉATION',
                  style: TextStyle(
                    color: gold,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    toolButton(
                      Icons.text_fields,
                      'Texte',
                      addText,
                    ),
                    toolButton(
                      Icons.crop_square,
                      'Carré',
                      () => addShape('rectangle'),
                    ),
                    toolButton(
                      Icons.circle_outlined,
                      'Cercle',
                      () => addShape('circle'),
                    ),
                    toolButton(
                      Icons.delete,
                      'Effacer',
                      deleteElement,
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                const Text(
                  'COULEURS',
                  style: TextStyle(color: gold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  children: [
                    for (final color in colors)
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            if (selected >= 0 &&
                                selected < elements.length) {
                              elements[selected].color = color;
                            } else {
                              background = color;
                            }
                          });
                        },
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: color,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Vision - Innovation - Excellence',
                  style: TextStyle(
                    color: gold,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget toolButton(
    IconData icon,
    String label,
    VoidCallback action,
  ) {
    return FilledButton.tonalIcon(
      onPressed: action,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}
