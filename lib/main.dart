import 'dart:convert'; // Add this import
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:vosk_flutter_2/vosk_flutter_2.dart';

void main() {
  runApp(const MaterialApp(home: VoskOfflineDemo()));
}

class VoskOfflineDemo extends StatefulWidget {
  const VoskOfflineDemo({Key? key}) : super(key: key);
  @override
  State<VoskOfflineDemo> createState() => _VoskOfflineDemoState();
}

class _VoskOfflineDemoState extends State<VoskOfflineDemo> {
  final _vosk = VoskFlutterPlugin.instance();
  final _modelLoader = ModelLoader();

  Model? _model;
  Recognizer? _recognizer;
  SpeechService? _speechService;

  String _partial = '';
  String _transcription = '';
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _initModel();
  }

  Future<void> _initModel() async {
    final modelPath = await _modelLoader.loadFromAssets(
      'assets/models/vosk-model-small-en-us-0.15.zip',
    );
    final model = await _vosk.createModel(modelPath);
    final recognizer = await _vosk.createRecognizer(
      model: model,
      sampleRate: 16000,
    );
    setState(() {
      _model = model;
      _recognizer = recognizer;
    });
    if (_recognizer != null) {
      final speechService = await _vosk.initSpeechService(_recognizer!);
      speechService.onPartial().listen((partial) {
        final partialText = jsonDecode(partial)['partial'] ?? '';
        setState(() {
          _partial = partialText; // Only update preview
        });
      });
      speechService.onResult().listen((result) {
        final resultText = jsonDecode(result)['text'] ?? '';
        if (resultText.isNotEmpty) {
          setState(() {
            _transcription += resultText + ' ';
            _partial = ''; // Clear preview after final
          });
        }
      });
      setState(() => _speechService = speechService);
    }
  }

  Future<void> _toggleRecognition() async {
    if (_speechService == null) return;
    if (_started) {
      await _speechService!.stop();
    } else {
      final status = await Permission.microphone.request();
      if (status != PermissionStatus.granted) return;
      await _speechService!.start();
    }
    setState(() => _started = !_started);
  }

  @override
  void dispose() {
    _speechService?.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vosk Offline ASR')),
      body: Center(
        child:
            _model == null || _recognizer == null || _speechService == null
                ? const CircularProgressIndicator()
                : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: _toggleRecognition,
                      child: Text(
                        _started ? 'Stop Recognition' : 'Start Recognition',
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _transcription + _partial, // Show final + current partial
                      style: const TextStyle(fontSize: 18),
                    ),
                  ],
                ),
      ),
    );
  }
}
