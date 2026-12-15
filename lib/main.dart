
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

