import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  runApp(const SayaogaApp());
}

const Color sayaogaNavy = Color(0xFF101B35);
const Color sayaogaGold = Color(0xFFD6B66D);
const Color sayaogaWhite = Color(0xFFF8F7F2);

class SayaogaApp extends StatelessWidget {
  const SayaogaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SAYAOGA DESIGN STUDIO',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: sayaogaNavy,
          primary: sayaogaNavy,
          secondary: sayaogaGold,
          surface: sayaogaWhite,
        ),
        scaffoldBackgroundColor: const Color(0xFFF2F3F7),
        appBarTheme: const AppBarTheme(
          backgroundColor: sayaogaNavy,
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
      ),
      home: const StudioHomePage(),
    );
  }
}

enum DesignShape { none, circle, rectangle }

class StudioHomePage extends StatefulWidget {
  const StudioHomePage({super.key});

  @override
  State<StudioHomePage> createState() => _StudioHomePageState();
}

class _StudioHomePageState extends State<StudioHomePage> {
  final GlobalKey _posterKey = GlobalKey();
  final ImagePicker _imagePicker = ImagePicker();

  String _title = 'VOTRE GRAND TITRE';
  String _subtitle = 'Ajoutez ici votre message';
  Color _backgroundColor = sayaogaNavy;
  Color _textColor = Colors.white;
  Color _shapeColor = sayaogaGold;
  DesignShape _shape = DesignShape.circle;
  File? _backgroundImage;
  bool _isExporting = false;

  static const List<Color> _palette = <Color>[
    Color(0xFF101B35),
    Color(0xFFD6B66D),
    Colors.white,
    Colors.black,
    Color(0xFFB3261E),
    Color(0xFF176B50),
    Color(0xFF2457A6),
    Color(0xFF6B3FA0),
    Color(0xFFE8A23A),
    Color(0xFF777777),
  ];

  Future<void> _editText({required bool editTitle}) async {
    final controller = TextEditingController(
      text: editTitle ? _title : _subtitle,
    );

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(editTitle ? 'Modifier le titre' : 'Modifier le message'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: editTitle ? 2 : 4,
          decoration: const InputDecoration(
            hintText: 'Saisissez votre texte',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('ANNULER'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('VALIDER'),
          ),
        ],
      ),
    );

    if (result != null && mounted) {
      setState(() {
        if (editTitle) {
          _title = result.isEmpty ? 'VOTRE GRAND TITRE' : result;
        } else {
          _subtitle = result.isEmpty ? 'Ajoutez ici votre message' : result;
        }
      });
    }
    controller.dispose();
  }

  Future<void> _pickBackgroundImage() async {
    try {
      final XFile? selected = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );
      if (selected != null && mounted) {
        setState(() => _backgroundImage = File(selected.path));
      }
    } catch (error) {
      _showMessage('Impossible d’ouvrir la galerie : $error');
    }
  }

  void _chooseColor({
    required String title,
    required Color current,
    required ValueChanged<Color> onSelected,
  }) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 18),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: _palette.map((color) {
                final selected = color.value == current.value;
                return InkWell(
                  onTap: () {
                    onSelected(color);
                    Navigator.pop(sheetContext);
                  },
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    width: 43,
                    height: 43,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? sayaogaGold : Colors.black26,
                        width: selected ? 4 : 1,
                      ),
                    ),
                    child: selected
                        ? Icon(
                            Icons.check,
                            color: color.computeLuminance() > 0.5
                                ? Colors.black
                                : Colors.white,
                          )
                        : null,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportAndShare() async {
    if (_isExporting) return;

    setState(() => _isExporting = true);
    try {
      await WidgetsBinding.instance.endOfFrame;
      final renderObject =
          _posterKey.currentContext?.findRenderObject();

      if (renderObject is! RenderRepaintBoundary) {
        throw Exception('La zone de création est introuvable.');
      }

      final ui.Image image = await renderObject.toImage(pixelRatio: 3);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      if (byteData == null) {
        throw Exception('La conversion PNG a échoué.');
      }

      final Uint8List pngBytes = byteData.buffer.asUint8List();
      final Directory directory = await getTemporaryDirectory();
      final String filePath =
          '${directory.path}/sayaoga_design_${DateTime.now().millisecondsSinceEpoch}.png';
      final File file = File(filePath);
      await file.writeAsBytes(pngBytes, flush: true);

      await SharePlus.instance.share(
        ShareParams(
          text: 'Création réalisée avec SAYAOGA DESIGN STUDIO.',
          files: <XFile>[XFile(file.path, mimeType: 'image/png')],
        ),
      );
    } catch (error) {
      _showMessage('Échec de l’exportation : $error');
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _toolButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: 92,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
          foregroundColor: sayaogaNavy,
          side: const BorderSide(color: Color(0xFFD8DCE5)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 21),
            const SizedBox(height: 5),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        title,
        style: const TextStyle(
          color: sayaogaNavy,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildPoster() {
    return RepaintBoundary(
      key: _posterKey,
      child: AspectRatio(
        aspectRatio: 4 / 5,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(color: _backgroundColor),
              if (_backgroundImage != null)
                Image.file(
                  _backgroundImage!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      ColoredBox(color: _backgroundColor),
                ),
              if (_backgroundImage != null)
                Container(color: Colors.black.withOpacity(0.34)),
              if (_shape == DesignShape.circle)
                Align(
                  alignment: const Alignment(0.82, -0.78),
                  child: Container(
                    width: 145,
                    height: 145,
                    decoration: BoxDecoration(
                      color: _shapeColor.withOpacity(0.22),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _shapeColor.withOpacity(0.85),
                        width: 3,
                      ),
                    ),
                  ),
                ),
              if (_shape == DesignShape.rectangle)
                Align(
                  alignment: const Alignment(0, -0.78),
                  child: Container(
                    width: 150,
                    height: 9,
                    decoration: BoxDecoration(
                      color: _shapeColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(),
                    Text(
                      _title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _textColor,
                        fontSize: 29,
                        height: 1.15,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.25),
                            blurRadius: 8,
                            offset: const Offset(1, 2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      width: 62,
                      height: 3,
                      color: _shapeColor,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      _subtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _textColor,
                        fontSize: 16,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'SAYAOGA DESIGN STUDIO',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _textColor.withOpacity(0.82),
                        fontSize: 10,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      width: 35,
                      height: 2,
                      color: _shapeColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SAYAOGA DESIGN STUDIO',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Text(
              'ÉDITEUR GRAPHIQUE • VERSION 1.0',
              style: TextStyle(fontSize: 9, letterSpacing: 1.1),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Réinitialiser le modèle',
            onPressed: () {
              setState(() {
                _title = 'VOTRE GRAND TITRE';
                _subtitle = 'Ajoutez ici votre message';
                _backgroundColor = sayaogaNavy;
                _textColor = Colors.white;
                _shapeColor = sayaogaGold;
                _shape = DesignShape.circle;
                _backgroundImage = null;
              });
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Votre création',
                            style: TextStyle(
                              color: sayaogaNavy,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          'Format portrait 4:5',
                          style: TextStyle(
                            color: Colors.blueGrey.shade600,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.16),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: _buildPoster(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _sectionTitle('ÉDITION DU TEXTE'),
                    Wrap(
                      spacing: 9,
                      runSpacing: 9,
                      children: [
                        _toolButton(
                          icon: Icons.title,
                          label: 'Titre',
                          onPressed: () => _editText(editTitle: true),
                        ),
                        _toolButton(
                          icon: Icons.text_fields,
                          label: 'Message',
                          onPressed: () => _editText(editTitle: false),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _sectionTitle('COULEURS'),
                    Wrap(
                      spacing: 9,
                      runSpacing: 9,
                      children: [
                        _toolButton(
                          icon: Icons.format_color_fill,
                          label: 'Fond',
                          onPressed: () => _chooseColor(
                            title: 'Couleur du fond',
                            current: _backgroundColor,
                            onSelected: (color) => setState(() {
                              _backgroundColor = color;
                              _backgroundImage = null;
                            }),
                          ),
                        ),
                        _toolButton(
                          icon: Icons.format_color_text,
                          label: 'Texte',
                          onPressed: () => _chooseColor(
                            title: 'Couleur du texte',
                            current: _textColor,
                            onSelected: (color) =>
                                setState(() => _textColor = color),
                          ),
                        ),
                        _toolButton(
                          icon: Icons.palette_outlined,
                          label: 'Forme',
                          onPressed: () => _chooseColor(
                            title: 'Couleur de la forme',
                            current: _shapeColor,
                            onSelected: (color) =>
                                setState(() => _shapeColor = color),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _sectionTitle('FORMES ET IMAGES'),
                    Wrap(
                      spacing: 9,
                      runSpacing: 9,
                      children: [
                        _toolButton(
                          icon: Icons.circle_outlined,
                          label: 'Cercle',
                          onPressed: () =>
                              setState(() => _shape = DesignShape.circle),
                        ),
                        _toolButton(
                          icon: Icons.rectangle_outlined,
                          label: 'Rectangle',
                          onPressed: () =>
                              setState(() => _shape = DesignShape.rectangle),
                        ),
                        _toolButton(
                          icon: Icons.block,
                          label: 'Sans forme',
                          onPressed: () =>
                              setState(() => _shape = DesignShape.none),
                        ),
                        _toolButton(
                          icon: Icons.add_photo_alternate_outlined,
                          label: 'Galerie',
                          onPressed: _pickBackgroundImage,
                        ),
                      ],
                    ),
                    
                          if (_backgroundImage != null) ...[
  const SizedBox(height: 8),
  Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      onPressed: () {
        setState(() {
          _backgroundImage = null;
        });
      },
      icon: const Icon(Icons.delete_outline),
      label: const Text('Retirer la photo'),
    ),
  ),
],import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

void main() {
  runApp(const SayaogaApp());
}

const Color sayaogaNavy = Color(0xFF101B35);
const Color sayaogaGold = Color(0xFFD6B66D);
const Color sayaogaWhite = Color(0xFFF8F7F2);

class SayaogaApp extends StatelessWidget {
  const SayaogaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SAYAOGA DESIGN STUDIO',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: sayaogaNavy,
          primary: sayaogaNavy,
          secondary: sayaogaGold,
          surface: sayaogaWhite,
        ),
        scaffoldBackgroundColor: const Color(0xFFF2F3F7),
        appBarTheme: const AppBarTheme(
          backgroundColor: sayaogaNavy,
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
      ),
      home: const StudioHomePage(),
    );
  }
}

enum DesignShape { none, circle, rectangle }

class StudioHomePage extends StatefulWidget {
  const StudioHomePage({super.key});

  @override
  State<StudioHomePage> createState() => _StudioHomePageState();
}

class _StudioHomePageState extends State<StudioHomePage> {
  final GlobalKey _posterKey = GlobalKey();
  final ImagePicker _imagePicker = ImagePicker();

  String _title = 'VOTRE GRAND TITRE';
  String _subtitle = 'Ajoutez ici votre message';
  Color _backgroundColor = sayaogaNavy;
  Color _textColor = Colors.white;
  Color _shapeColor = sayaogaGold;
  DesignShape _shape = DesignShape.circle;
  File? _backgroundImage;
  bool _isExporting = false;

  static const List<Color> _palette = <Color>[
    Color(0xFF101B35),
    Color(0xFFD6B66D),
    Colors.white,
    Colors.black,
    Color(0xFFB3261E),
    Color(0xFF176B50),
    Color(0xFF2457A6),
    Color(0xFF6B3FA0),
    Color(0xFFE8A23A),
    Color(0xFF777777),
  ];

  Future<void> _editText({required bool editTitle}) async {
    final controller = TextEditingController(
      text: editTitle ? _title : _subtitle,
    );

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(editTitle ? 'Modifier le titre' : 'Modifier le message'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: editTitle ? 2 : 4,
          decoration: const InputDecoration(
            hintText: 'Saisissez votre texte',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('ANNULER'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('VALIDER'),
          ),
        ],
      ),
    );

    if (result != null && mounted) {
      setState(() {
        if (editTitle) {
          _title = result.isEmpty ? 'VOTRE GRAND TITRE' : result;
        } else {
          _subtitle = result.isEmpty ? 'Ajoutez ici votre message' : result;
        }
      });
    }
    controller.dispose();
  }

  Future<void> _pickBackgroundImage() async {
    try {
      final XFile? selected = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );
      if (selected != null && mounted) {
        setState(() => _backgroundImage = File(selected.path));
      }
    } catch (error) {
      _showMessage('Impossible d’ouvrir la galerie : $error');
    }
  }

  void _chooseColor({
    required String title,
    required Color current,
    required ValueChanged<Color> onSelected,
  }) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 18),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: _palette.map((color) {
                final selected = color.value == current.value;
                return InkWell(
                  onTap: () {
                    onSelected(color);
                    Navigator.pop(sheetContext);
                  },
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    width: 43,
                    height: 43,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? sayaogaGold : Colors.black26,
                        width: selected ? 4 : 1,
                      ),
                    ),
                    child: selected
                        ? Icon(
                            Icons.check,
                            color: color.computeLuminance() > 0.5
                                ? Colors.black
                                : Colors.white,
                          )
                        : null,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportAndShare() async {
    if (_isExporting) return;

    setState(() => _isExporting = true);
    try {
      await WidgetsBinding.instance.endOfFrame;
      final renderObject =
          _posterKey.currentContext?.findRenderObject();

      if (renderObject is! RenderRepaintBoundary) {
        throw Exception('La zone de création est introuvable.');
      }

      final ui.Image image = await renderObject.toImage(pixelRatio: 3);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      if (byteData == null) {
        throw Exception('La conversion PNG a échoué.');
      }

      final Uint8List pngBytes = byteData.buffer.asUint8List();
      final Directory directory = await getTemporaryDirectory();
      final String filePath =
          '${directory.path}/sayaoga_design_${DateTime.now().millisecondsSinceEpoch}.png';
      final File file = File(filePath);
      await file.writeAsBytes(pngBytes, flush: true);

      await SharePlus.instance.share(
        ShareParams(
          text: 'Création réalisée avec SAYAOGA DESIGN STUDIO.',
          files: <XFile>[XFile(file.path, mimeType: 'image/png')],
        ),
      );
    } catch (error) {
      _showMessage('Échec de l’exportation : $error');
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _toolButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: 92,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
          foregroundColor: sayaogaNavy,
          side: const BorderSide(color: Color(0xFFD8DCE5)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 21),
            const SizedBox(height: 5),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        title,
        style: const TextStyle(
          color: sayaogaNavy,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildPoster() {
    return RepaintBoundary(
      key: _posterKey,
      child: AspectRatio(
        aspectRatio: 4 / 5,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(color: _backgroundColor),
              if (_backgroundImage != null)
                Image.file(
                  _backgroundImage!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      ColoredBox(color: _backgroundColor),
                ),
              if (_backgroundImage != null)
                Container(color: Colors.black.withOpacity(0.34)),
              if (_shape == DesignShape.circle)
                Align(
                  alignment: const Alignment(0.82, -0.78),
                  child: Container(
                    width: 145,
                    height: 145,
                    decoration: BoxDecoration(
                      color: _shapeColor.withOpacity(0.22),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _shapeColor.withOpacity(0.85),
                        width: 3,
                      ),
                    ),
                  ),
                ),
              if (_shape == DesignShape.rectangle)
                Align(
                  alignment: const Alignment(0, -0.78),
                  child: Container(
                    width: 150,
                    height: 9,
                    decoration: BoxDecoration(
                      color: _shapeColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(),
                    Text(
                      _title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _textColor,
                        fontSize: 29,
                        height: 1.15,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.25),
                            blurRadius: 8,
                            offset: const Offset(1, 2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      width: 62,
                      height: 3,
                      color: _shapeColor,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      _subtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _textColor,
                        fontSize: 16,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'SAYAOGA DESIGN STUDIO',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _textColor.withOpacity(0.82),
                        fontSize: 10,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      width: 35,
                      height: 2,
                      color: _shapeColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SAYAOGA DESIGN STUDIO',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Text(
              'ÉDITEUR GRAPHIQUE • VERSION 1.0',
              style: TextStyle(fontSize: 9, letterSpacing: 1.1),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Réinitialiser le modèle',
            onPressed: () {
              setState(() {
                _title = 'VOTRE GRAND TITRE';
                _subtitle = 'Ajoutez ici votre message';
                _backgroundColor = sayaogaNavy;
                _textColor = Colors.white;
                _shapeColor = sayaogaGold;
                _shape = DesignShape.circle;
                _backgroundImage = null;
              });
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Votre création',
                            style: TextStyle(
                              color: sayaogaNavy,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          'Format portrait 4:5',
                          style: TextStyle(
                            color: Colors.blueGrey.shade600,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.16),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: _buildPoster(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _sectionTitle('ÉDITION DU TEXTE'),
                    Wrap(
                      spacing: 9,
                      runSpacing: 9,
                      children: [
                        _toolButton(
                          icon: Icons.title,
                          label: 'Titre',
                          onPressed: () => _editText(editTitle: true),
                        ),
                        _toolButton(
                          icon: Icons.text_fields,
                          label: 'Message',
                          onPressed: () => _editText(editTitle: false),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _sectionTitle('COULEURS'),
                    Wrap(
                      spacing: 9,
                      runSpacing: 9,
                      children: [
                        _toolButton(
                          icon: Icons.format_color_fill,
                          label: 'Fond',
                          onPressed: () => _chooseColor(
                            title: 'Couleur du fond',
                            current: _backgroundColor,
                            onSelected: (color) => setState(() {
                              _backgroundColor = color;
                              _backgroundImage = null;
                            }),
                          ),
                        ),
                        _toolButton(
                          icon: Icons.format_color_text,
                          label: 'Texte',
                          onPressed: () => _chooseColor(
                            title: 'Couleur du texte',
                            current: _textColor,
                            onSelected: (color) =>
                                setState(() => _textColor = color),
                          ),
                        ),
                        _toolButton(
                          icon: Icons.palette_outlined,
                          label: 'Forme',
                          onPressed: () => _chooseColor(
                            title: 'Couleur de la forme',
                            current: _shapeColor,
                            onSelected: (color) =>
                                setState(() => _shapeColor = color),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _sectionTitle('FORMES ET IMAGES'),
                    Wrap(
                      spacing: 9,
                      runSpacing: 9,
                      children: [
                        _toolButton(
                          icon: Icons.circle_outlined,
                          label: 'Cercle',
                          onPressed: () =>
                              setState(() => _shape = DesignShape.circle),
                        ),
                        _toolButton(
                          icon: Icons.rectangle_outlined,
                          label: 'Rectangle',
                          onPressed: () =>
                              setState(() => _shape = DesignShape.rectangle),
                        ),
                        _toolButton(
                          icon: Icons.block,
                          label: 'Sans forme',
                          onPressed: () =>
                              setState(() => _shape = DesignShape.none),
                        ),
                        _toolButton(
                          icon: Icons.add_photo_alternate_outlined,
                          label: 'Galerie',
                          onPressed: _pickBackgroundImage,
                        ),
                      ],
                    ),
                    
                          if (_backgroundImage != null) ...[
  const SizedBox(height: 8),
  Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      onPressed: () {
        setState(() {
          _backgroundImage = null;
        });
      },
      icon: const Icon(Icons.delete_outline),
      label: const Text('Retirer la photo'),
    ),
  ),
],