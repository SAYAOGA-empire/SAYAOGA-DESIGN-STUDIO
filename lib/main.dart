
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  runApp(const SayaogaApp());
}

const navy = Color(0xFF101B35);
const gold = Color(0xFFD6B66D);

class SayaogaApp extends StatelessWidget {
  const SayaogaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SAYAOGA DESIGN STUDIO',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A1020),
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const EditorPage(),
    );
  }
}

enum LayerKind { text, rectangle, circle, image }

class DesignLayer {
  DesignLayer({
    required this.kind,
    this.text = '',
    this.color = Colors.white,
    this.x = 0.5,
    this.y = 0.5,
    this.fontSize = 30,
    this.imageBytes,
  });

  final LayerKind kind;
  String text;
  Color color;
  double x;
  double y;
  double fontSize;
  Uint8List? imageBytes;
}

class EditorPage extends StatefulWidget {
  const EditorPage({super.key});

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  final GlobalKey canvasKey = GlobalKey();
  final ImagePicker picker = ImagePicker();

  final List<DesignLayer> layers = [];

  Color background = const Color(0xFF172747);
  int? selected;

  Future<void> addText() async {
    final controller = TextEditingController();

    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter un texte'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Votre texte ici',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              context,
              controller.text.trim(),
            ),
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );

    if (value != null && value.isNotEmpty) {
      setState(() {
        layers.add(
          DesignLayer(
            kind: LayerKind.text,
            text: value,
          ),
        );
        selected = layers.length - 1;
      });
    }
  }

  Future<void> addImage() async {
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );

    if (file == null) return;

    final bytes = await file.readAsBytes();

    setState(() {
      layers.add(
        DesignLayer(
          kind: LayerKind.image,
          imageBytes: bytes,
        ),
      );
      selected = layers.length - 1;
    });
  }

  void addShape(LayerKind kind) {
    setState(() {
      layers.add(
        DesignLayer(
          kind: kind,
          color: gold,
        ),
      );
      selected = layers.length - 1;
    });
  }

  Future<void> changeBackground() async {
    const colors = [
      Color(0xFF172747),
      Color(0xFF101010),
      Color(0xFF6B2337),
      Color(0xFF174C43),
      Colors.white,
      Color(0xFFFFD166),
    ];

    final result = await showModalBottomSheet<Color>(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Wrap(
          spacing: 15,
          runSpacing: 15,
          children: colors.map((color) {
            return InkWell(
              onTap: () => Navigator.pop(context, color),
              child: CircleAvatar(
                radius: 25,
                backgroundColor: color,
              ),
            );
          }).toList(),
        ),
      ),
    );

    if (result != null) {
      setState(() => background = result);
    }
  }

  void deleteSelected() {
    if (selected == null) return;

    setState(() {
      layers.removeAt(selected!);
      selected = null;
    });
  }

  Future<void> exportPNG() async {
    try {
      final boundary = canvasKey.currentContext!
          .findRenderObject() as RenderRepaintBoundary;

      final ui.Image image = await boundary.toImage(
        pixelRatio: 3,
      );

      final data = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (data == null) return;

      final bytes = data.buffer.asUint8List();

      final directory = await getApplicationDocumentsDirectory();

      final file = File(
        '${directory.path}/sayaoga_design.png',
      );

      await file.writeAsBytes(bytes);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Création exportée en PNG !'),
        ),
      );

      await Share.shareXFiles([
        XFile(file.path),
      ]);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $error'),
        ),
      );
    }
  }

  Widget buildLayer(
    DesignLayer layer,
    int index,
    double width,
    double height,
  ) {
    Widget child;

    switch (layer.kind) {
      case LayerKind.text:
        child = Text(
          layer.text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: layer.color,
            fontSize: layer.fontSize,
            fontWeight: FontWeight.bold,
          ),
        );
        break;

      case LayerKind.rectangle:
        child = Container(
          width: 110,
          height: 70,
          decoration: BoxDecoration(
            color: layer.color,
            borderRadius: BorderRadius.circular(8),
          ),
        );
        break;

      case LayerKind.circle:
        child = Container(
          width: 85,
          height: 85,
          decoration: BoxDecoration(
            color: layer.color,
            shape: BoxShape.circle,
          ),
        );
        break;

      case LayerKind.image:
        child = layer.imageBytes == null
            ? const Icon(Icons.image)
            : Image.memory(
                layer.imageBytes!,
                width: 150,
                height: 150,
                fit: BoxFit.contain,
              );
        break;
    }

    return Positioned(
      left: layer.x * width - 65,
      top: layer.y * height - 40,
      child: GestureDetector(
        onTap: () {
          setState(() => selected = index);
        },
        onPanUpdate: (details) {
          setState(() {
            layer.x = (layer.x +
                    details.delta.dx / width)
                .clamp(0.05, 0.95);

            layer.y = (layer.y +
                    details.delta.dy / height)
                .clamp(0.05, 0.95);

            selected = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: selected == index
              ? BoxDecoration(
                  border: Border.all(
                    color: gold,
                    width: 1.5,
                  ),
                )
              : null,
          child: child,
        ),
      ),
    );
  }

  Widget tool(
    IconData icon,
    String label,
    VoidCallback action,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: OutlinedButton(
        onPressed: action,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: gold),
            Text(
              label,
              style: const TextStyle(fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget toolbar() {
    return Container(
      color: navy,
      padding: const EdgeInsets.all(8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            tool(Icons.text_fields, 'Texte', addText),
            tool(
              Icons.crop_square,
              'Rectangle',
              () => addShape(LayerKind.rectangle),
            ),
            tool(
              Icons.circle_outlined,
              'Cercle',
              () => addShape(LayerKind.circle),
            ),
            tool(
              Icons.photo_library,
              'Photo',
              addImage,
            ),
            tool(
              Icons.palette,
              'Fond',
              changeBackground,
            ),
            tool(
              Icons.delete,
              'Supprimer',
              deleteSelected,
            ),
            tool(
              Icons.download,
              'Exporter',
              exportPNG,
            ),
          ],
        ),
      ),
    );
  }

  Widget layerControls() {
    if (selected == null ||
        selected! >= layers.length) {
      return const SizedBox.shrink();
    }

    final layer = layers[selected!];

    return Container(
      color: navy,
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          const Text('Taille'),
          Expanded(
            child: Slider(
              min: 12,
              max: 64,
              value: layer.fontSize.clamp(12, 64),
              onChanged: layer.kind == LayerKind.text
                  ? (value) {
                      setState(() {
                        layer.fontSize = value;
                      });
                    }
                  : null,
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                layer.color = gold;
              });
            },
            icon: const Icon(
              Icons.format_color_fill,
              color: gold,
            ),
          ),
          IconButton(
            onPressed: deleteSelected,
            icon: const Icon(
              Icons.delete,
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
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
              'SAYAOGA DESIGN STUDIO',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'EDITOR • VERSION 1.0',
              style: TextStyle(
                fontSize: 10,
                color: gold,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 4 / 5,
                  child: RepaintBoundary(
                    key: canvasKey,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Container(
                          color: background,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              for (int i = 0;
                                  i < layers.length;
                                  i++)
                                buildLayer(
                                  layers[i],
                                  i,
                                  constraints.maxWidth,
                                  constraints.maxHeight,
                                ),
                              if (layers.isEmpty)
                                const Center(
                                  child: Text(
                                    'SAYAOGA DESIGN STUDIO\n'
                                    'VOTRE CRÉATION COMMENCE ICI',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white70,
                                      letterSpacing: 2,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            toolbar(),
            layerControls(),
          ],
        ),
      ),
    );
  }
}


import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  runApp(const SayaogaApp());
}

const navy = Color(0xFF101B35);
const gold = Color(0xFFD6B66D);

class SayaogaApp extends StatelessWidget {
  const SayaogaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SAYAOGA DESIGN STUDIO',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A1020),
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const EditorPage(),
    );
  }
}

enum LayerKind { text, rectangle, circle, image }

class DesignLayer {
  DesignLayer({
    required this.kind,
    this.text = '',
    this.color = Colors.white,
    this.x = 0.5,
    this.y = 0.5,
    this.fontSize = 30,
    this.imageBytes,
  });

  final LayerKind kind;
  String text;
  Color color;
  double x;
  double y;
  double fontSize;
  Uint8List? imageBytes;
}

class EditorPage extends StatefulWidget {
  const EditorPage({super.key});

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  final GlobalKey canvasKey = GlobalKey();
  final ImagePicker picker = ImagePicker();

  final List<DesignLayer> layers = [];

  Color background = const Color(0xFF172747);
  int? selected;

  Future<void> addText() async {
    final controller = TextEditingController();

    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter un texte'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Votre texte ici',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              context,
              controller.text.trim(),
            ),
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );

    if (value != null && value.isNotEmpty) {
      setState(() {
        layers.add(
          DesignLayer(
            kind: LayerKind.text,
            text: value,
          ),
        );
        selected = layers.length - 1;
      });
    }
  }

  Future<void> addImage() async {
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );

    if (file == null) return;

    final bytes = await file.readAsBytes();

    setState(() {
      layers.add(
        DesignLayer(
          kind: LayerKind.image,
          imageBytes: bytes,
        ),
      );
      selected = layers.length - 1;
    });
  }

  void addShape(LayerKind kind) {
    setState(() {
      layers.add(
        DesignLayer(
          kind: kind,
          color: gold,
        ),
      );
      selected = layers.length - 1;
    });
  }

  Future<void> changeBackground() async {
    const colors = [
      Color(0xFF172747),
      Color(0xFF101010),
      Color(0xFF6B2337),
      Color(0xFF174C43),
      Colors.white,
      Color(0xFFFFD166),
    ];

    final result = await showModalBottomSheet<Color>(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Wrap(
          spacing: 15,
          runSpacing: 15,
          children: colors.map((color) {
            return InkWell(
              onTap: () => Navigator.pop(context, color),
              child: CircleAvatar(
                radius: 25,
                backgroundColor: color,
              ),
            );
          }).toList(),
        ),
      ),
    );

    if (result != null) {
      setState(() => background = result);
    }
  }

  void deleteSelected() {
    if (selected == null) return;

    setState(() {
      layers.removeAt(selected!);
      selected = null;
    });
  }

  Future<void> exportPNG() async {
    try {
      final boundary = canvasKey.currentContext!
          .findRenderObject() as RenderRepaintBoundary;

      final ui.Image image = await boundary.toImage(
        pixelRatio: 3,
      );

      final data = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (data == null) return;

      final bytes = data.buffer.asUint8List();

      final directory = await getApplicationDocumentsDirectory();

      final file = File(
        '${directory.path}/sayaoga_design.png',
      );

      await file.writeAsBytes(bytes);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Création exportée en PNG !'),
        ),
      );

      await Share.shareXFiles([
        XFile(file.path),
      ]);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $error'),
        ),
      );
    }
  }

  Widget buildLayer(
    DesignLayer layer,
    int index,
    double width,
    double height,
  ) {
    Widget child;

    switch (layer.kind) {
      case LayerKind.text:
        child = Text(
          layer.text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: layer.color,
            fontSize: layer.fontSize,
            fontWeight: FontWeight.bold,
          ),
        );
        break;

      case LayerKind.rectangle:
        child = Container(
          width: 110,
          height: 70,
          decoration: BoxDecoration(
            color: layer.color,
            borderRadius: BorderRadius.circular(8),
          ),
        );
        break;

      case LayerKind.circle:
        child = Container(
          width: 85,
          height: 85,
          decoration: BoxDecoration(
            color: layer.color,
            shape: BoxShape.circle,
          ),
        );
        break;

      case LayerKind.image:
        child = layer.imageBytes == null
            ? const Icon(Icons.image)
            : Image.memory(
                layer.imageBytes!,
                width: 150,
                height: 150,
                fit: BoxFit.contain,
              );
        break;
    }

    return Positioned(
      left: layer.x * width - 65,
      top: layer.y * height - 40,
      child: GestureDetector(
        onTap: () {
          setState(() => selected = index);
        },
        onPanUpdate: (details) {
          setState(() {
            layer.x = (layer.x +
                    details.delta.dx / width)
                .clamp(0.05, 0.95);

            layer.y = (layer.y +
                    details.delta.dy / height)
                .clamp(0.05, 0.95);

            selected = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: selected == index
              ? BoxDecoration(
                  border: Border.all(
                    color: gold,
                    width: 1.5,
                  ),
                )
              : null,
          child: child,
        ),
      ),
    );
  }

  Widget tool(
    IconData icon,
    String label,
    VoidCallback action,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: OutlinedButton(
        onPressed: action,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: gold),
            Text(
              label,
              style: const TextStyle(fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget toolbar() {
    return Container(
      color: navy,
      padding: const EdgeInsets.all(8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            tool(Icons.text_fields, 'Texte', addText),
            tool(
              Icons.crop_square,
              'Rectangle',
              () => addShape(LayerKind.rectangle),
            ),
            tool(
              Icons.circle_outlined,
              'Cercle',
              () => addShape(LayerKind.circle),
            ),
            tool(
              Icons.photo_library,
              'Photo',
              addImage,
            ),
            tool(
              Icons.palette,
              'Fond',
              changeBackground,
            ),
            tool(
              Icons.delete,
              'Supprimer',
              deleteSelected,
            ),
            tool(
              Icons.download,
              'Exporter',
              exportPNG,
            ),
          ],
        ),
      ),
    );
  }

  Widget layerControls() {
    if (selected == null ||
        selected! >= layers.length) {
      return const SizedBox.shrink();
    }

    final layer = layers[selected!];

    return Container(
      color: navy,
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          const Text('Taille'),
          Expanded(
            child: Slider(
              min: 12,
              max: 64,
              value: layer.fontSize.clamp(12, 64),
              onChanged: layer.kind == LayerKind.text
                  ? (value) {
                      setState(() {
                        layer.fontSize = value;
                      });
                    }
                  : null,
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                layer.color = gold;
              });
            },
            icon: const Icon(
              Icons.format_color_fill,
              color: gold,
            ),
          ),
          IconButton(
            onPressed: deleteSelected,
            icon: const Icon(
              Icons.delete,
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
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
              'SAYAOGA DESIGN STUDIO',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'EDITOR • VERSION 1.0',
              style: TextStyle(
                fontSize: 10,
                color: gold,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 4 / 5,
                  child: RepaintBoundary(
                    key: canvasKey,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Container(
                          color: background,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              for (int i = 0;
                                  i < layers.length;
                                  i++)
                                buildLayer(
                                  layers[i],
                                  i,
                                  constraints.maxWidth,
                                  constraints.maxHeight,
                                ),
                              if (layers.isEmpty)
                                const Center(
                                  child: Text(
                                    'SAYAOGA DESIGN STUDIO\n'
                                    'VOTRE CRÉATION COMMENCE ICI',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white70,
                                      letterSpacing: 2,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            toolbar(),
            layerControls(),
          ],
        ),
      ),
    );
  }
}


import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';

void main() {
  runApp(const SayoagaApp());
}

const navy = Color(0xFF101B35);
const gold = Color(0xFFD6B66D);

class SayoagaApp extends StatelessWidget {
  const SayoagaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SAYAOGA DESIGN STUDIO',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: navy,
          primary: navy,
          secondary: gold,
        ),
        useMaterial3: true,
      ),
      home: const StudioPage(),
    );
  }
}

class StudioPage extends StatefulWidget {
  const StudioPage({super.key});

  @override
  State<StudioPage> createState() => _StudioPageState();
}

class _StudioPageState extends State<StudioPage> {
  final GlobalKey previewKey = GlobalKey();
  final ImagePicker picker = ImagePicker();

  String title = 'VOTRE GRAND ÉVÉNEMENT';
  String subtitle = 'Vision – Innovation – Excellence';
  Color background = navy;
  Color textColor = Colors.white;
  String shape = 'none';
  XFile? selectedImage;

  final List<Color> colors = [
    navy,
    Colors.white,
    const Color(0xFF173F35),
    const Color(0xFF7A2020),
    const Color(0xFF33204F),
    const Color(0xFFD6B66D),
  ];

  Future<void> editText(bool mainTitle) async {
    final controller = TextEditingController(
      text: mainTitle ? title : subtitle,
    );

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(mainTitle ? 'Modifier le titre' : 'Modifier le texte'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Saisissez votre texte',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              setState(() {
                if (mainTitle) {
                  title = controller.text;
                } else {
                  subtitle = controller.text;
                }
              });
              Navigator.pop(context);
            },
            child: const Text('Valider'),
          ),
        ],
      ),
    );
  }

  Future<void> addImage() async {
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );

    if (image != null) {
      setState(() => selectedImage = image);
    }
  }

  Future<void> exportDesign() async {
    try {
      final boundary = previewKey.currentContext!
          .findRenderObject() as RenderRepaintBoundary;

      final ui.Image image = await boundary.toImage(pixelRatio: 3);
      final byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (byteData == null) return;

      final Uint8List bytes = byteData.buffer.asUint8List();
      final directory = await getTemporaryDirectory();
      final file = File(
        '${directory.path}/sayaoga_design.png',
      );

      await file.writeAsBytes(bytes);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Création réalisée avec SAYAOGA DESIGN STUDIO',
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur exportation : $e')),
      );
    }
  }

  Widget toolButton(
    IconData icon,
    String label,
    VoidCallback action,
  ) {
    return InkWell(
      onTap: action,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: navy,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: gold, size: 27),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F5),
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        title: const Text(
          'SAYAOGA DESIGN STUDIO',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: exportDesign,
            icon: const Icon(Icons.file_download_outlined),
            tooltip: 'Exporter',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'MON ESPACE DE CRÉATION',
            style: TextStyle(
              color: navy,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),

          RepaintBoundary(
            key: previewKey,
            child: AspectRatio(
              aspectRatio: 4 / 5,
              child: Container(
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: gold, width: 3),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (selectedImage != null)
                      Opacity(
                        opacity: 0.35,
                        child: Image.file(
                          File(selectedImage!.path),
                          fit: BoxFit.cover,
                        ),
                      ),

                    if (shape == 'circle')
                      Align(
                        alignment: Alignment.topRight,
                        child: Container(
                          width: 110,
                          height: 110,
                          margin: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: gold,
                              width: 5,
                            ),
                          ),
                        ),
                      ),

                    if (shape == 'rectangle')
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          height: 70,
                          margin: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: gold,
                              width: 4,
                            ),
                          ),
                        ),
                      ),

                    Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.auto_awesome,
                            color: gold,
                            size: 42,
                          ),
                          const SizedBox(height: 30),
                          Text(
                            title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 27,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            height: 3,
                            width: 100,
                            color: gold,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            subtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 16,
                            ),
                          ),
                          const Spacer(),
                          const Text(
                            'SAYAOGA EMPIRE',
                            style: TextStyle(
                              color: gold,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 3,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 22),
          const Text(
            'OUTILS DE CRÉATION',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 12),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              toolButton(
                Icons.title,
                'Modifier titre',
                () => editText(true),
              ),
              toolButton(
                Icons.text_fields,
                'Modifier texte',
                () => editText(false),
              ),
              toolButton(
                Icons.image,
                'Ajouter photo',
                addImage,
              ),
              toolButton(
                Icons.circle_outlined,
                'Cercle',
                () => setState(() => shape = 'circle'),
              ),
              toolButton(
                Icons.rectangle_outlined,
                'Rectangle',
                () => setState(() => shape = 'rectangle'),
              ),
              toolButton(
                Icons.layers_clear,
                'Sans forme',
                () => setState(() => shape = 'none'),
              ),
            ],
          ),

          const SizedBox(height: 22),
          const Text(
            'COULEURS DU DESIGN',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 12),

          Wrap(
            spacing: 14,
            children: colors.map((color) {
              return GestureDetector(
                onTap: () => setState(() => background = color),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: gold,
                      width: 2,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 15),
          OutlinedButton.icon(
            onPressed: () => setState(() {
              textColor = textColor == Colors.white
                  ? navy
                  : Colors.white;
            }),
            icon: const Icon(Icons.format_color_text),
            label: const Text('Changer la couleur du texte'),
          ),

          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: exportDesign,
            icon: const Icon(Icons.share),
            label: const Text('EXPORTER MON AFFICHE'),
            style: FilledButton.styleFrom(
              backgroundColor: navy,
              foregroundColor: gold,
              padding: const EdgeInsets.all(17),
            ),
          ),

          const SizedBox(height: 20),
          const Center(
            child: Text(
              'SAYAOGA DESIGN STUDIO • VERSION 1.0',
              style: TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}
