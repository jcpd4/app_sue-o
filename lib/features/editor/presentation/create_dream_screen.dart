import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../ai_insight/presentation/insight_screen.dart';
import '../../journal/domain/dream_entry.dart';
import '../../auth/data/auth_repository.dart'; // import necesario

class CreateDreamScreen extends ConsumerStatefulWidget {
  final DateTime selectedDate;
  const CreateDreamScreen({super.key, required this.selectedDate});

  @override
  ConsumerState<CreateDreamScreen> createState() => _CreateDreamScreenState();
}

class _CreateDreamScreenState extends ConsumerState<CreateDreamScreen> {
  final TextEditingController _textController = TextEditingController();
  final SpeechToText _speechToText = SpeechToText();
  bool _speechEnabled = false;
  String _lastWords = '';

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  void _initSpeech() async {
    _speechEnabled = await _speechToText.initialize(
      onError: (val) => debugPrint('onSpeechError: $val'),
      onStatus: (val) {
        if (val == 'done' || val == 'notListening') {
          if (mounted) setState(() {});
        }
      },
    );
    if (mounted) setState(() {});
  }

  void _toggleListening() async {
    if (!_speechEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('El micrófono no está disponible o faltan permisos.')),
      );
      return;
    }

    if (_speechToText.isNotListening) {
      _lastWords = _textController.text;
      final separator = _lastWords.isNotEmpty && !_lastWords.endsWith(' ') ? ' ' : '';
      
      await _speechToText.listen(
        onResult: (result) {
          if (!mounted) return;
          setState(() {
            _textController.text = '$_lastWords$separator${result.recognizedWords}';
            _textController.selection = TextSelection.fromPosition(TextPosition(offset: _textController.text.length));
          });
        },
        localeId: 'es_ES',
      );
    } else {
      await _speechToText.stop();
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _speechToText.cancel();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isListening = _speechToText.isListening;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppTheme.surface : AppTheme.lightSurface;
    final textColor = isDark ? AppTheme.textPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.selectedDate.day}/${widget.selectedDate.month}/${widget.selectedDate.year}', style: TextStyle(color: textColor)),
        backgroundColor: isDark ? AppTheme.background : AppTheme.lightBackground,
        iconTheme: IconThemeData(color: textColor),
        actions: [
          TextButton(
            onPressed: _textController.text.isEmpty ? null : () {
              // Guardar SIN Analizar y vuelve directo al calendario
              ref.read(journalProvider.notifier).addDream(DreamEntry(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                date: widget.selectedDate,
                text: _textController.text,
              ));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Tu sueño ha quedado registrado intacto.'))
              );
              Navigator.pop(context);
            },
            child: Text('Guardar', style: TextStyle(color: _textController.text.isEmpty ? textMuted : AppTheme.accent, fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          TextButton(
            onPressed: _textController.text.isEmpty ? null : () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => InsightScreen(dreamText: _textController.text, date: widget.selectedDate),
                ),
              );
            },
            child: Row(
               children: [
                 Icon(Icons.auto_awesome, color: _textController.text.isEmpty ? textMuted : AppTheme.accent, size: 20),
                 const SizedBox(width: 4),
                 Text('Con IA', style: TextStyle(color: _textController.text.isEmpty ? textMuted : AppTheme.accent, fontWeight: FontWeight.bold, fontSize: 16)),
               ],
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '¿Qué has soñado?',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 28, color: textColor),
              ),
              const SizedBox(height: 8),
              Text(
                'Cuéntalo con el teclado o usa el micrófono para dictarlo libremente.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: textMuted),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: textMuted.withOpacity(0.1)),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: TextField(
                    controller: _textController,
                    maxLines: null,
                    expands: true,
                    onChanged: (val) => setState((){}),
                    style: TextStyle(color: textColor, fontSize: 18, height: 1.5),
                    decoration: InputDecoration(
                      hintText: 'Todo empezó cuando...',
                      hintStyle: TextStyle(color: textMuted.withOpacity(0.5)),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 48),
              Center(
                child: GestureDetector(
                  onTap: _toggleListening,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: isListening ? 100 : 80,
                    width: isListening ? 100 : 80,
                    decoration: BoxDecoration(
                      color: isListening ? Colors.redAccent : AppTheme.accent,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: isListening ? Colors.redAccent.withOpacity(0.6) : AppTheme.accent.withOpacity(0.4),
                          blurRadius: isListening ? 30 : 15,
                          spreadRadius: isListening ? 10 : 2,
                        ),
                      ],
                    ),
                    child: Icon(
                      isListening ? Icons.mic : Icons.mic_none,
                      color: Colors.white,
                      size: isListening ? 45 : 36,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Text(
                    isListening ? 'Escuchando... Toca para detener' : 'Toca para dictar',
                    key: ValueKey(isListening),
                    style: TextStyle(
                      color: isListening ? Colors.redAccent : textMuted,
                      fontWeight: isListening ? FontWeight.bold : FontWeight.normal,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
