import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../data/gemini_service.dart';
import '../data/tts_service.dart';
import '../../journal/presentation/calendar_screen.dart';
import '../../journal/domain/dream_entry.dart';

class InsightScreen extends ConsumerStatefulWidget {
  final String dreamText;
  final DateTime date;
  
  const InsightScreen({super.key, required this.dreamText, required this.date});

  @override
  ConsumerState<InsightScreen> createState() => _InsightScreenState();
}

class _InsightScreenState extends ConsumerState<InsightScreen> {
  String? _insight;
  bool _isLoading = true;
  bool _isPlayingAudio = false;

  @override
  void initState() {
    super.initState();
    _analyzeDream();
  }

  @override
  void dispose() {
    ref.read(ttsServiceProvider).stop();
    super.dispose();
  }

  Future<void> _analyzeDream() async {
    final service = ref.read(geminiServiceProvider);
    final result = await service.analyzeDream(widget.dreamText);
    
    if (mounted) {
      setState(() {
        _insight = result;
        _isLoading = false;
      });
    }
  }

  void _toggleAudio() async {
    final tts = ref.read(ttsServiceProvider);
    if (_isPlayingAudio) {
      await tts.stop();
      if (mounted) {
        setState(() => _isPlayingAudio = false);
      }
    } else {
      if (_insight == null) return;
      if (mounted) {
        setState(() => _isPlayingAudio = true);
      }
      
      final textToRead = "Aquí tienes la interpretación de tu sueño... $_insight";
      await tts.speak(textToRead, onComplete: () {
        if (mounted) {
          setState(() => _isPlayingAudio = false);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Oráculo de Sueños'),
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Has soñado con:',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surface.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.textSecondary.withOpacity(0.1)),
                ),
                child: Text(
                  widget.dreamText.trim().isEmpty ? 'Un silencio pacífico.' : widget.dreamText,
                  style: const TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontStyle: FontStyle.italic),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    '✨ Mensaje de las Estrellas ✨',
                    style: TextStyle(color: AppTheme.accent, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  if (!_isLoading) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: _toggleAudio,
                      icon: Icon(_isPlayingAudio ? Icons.stop_circle_rounded : Icons.play_circle_fill_rounded),
                      iconSize: 36,
                      color: _isPlayingAudio ? Colors.redAccent : AppTheme.accent,
                    ),
                  ]
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(color: AppTheme.accent),
                            SizedBox(height: 24),
                            Text(
                              'Gemini está interpretando tu sueño...',
                              style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                            )
                          ],
                        ),
                      )
                    : TweenAnimationBuilder(
                        tween: Tween<double>(begin: 0, end: 1),
                        duration: const Duration(seconds: 1),
                        builder: (context, double value, child) {
                          return Opacity(
                            opacity: value,
                            child: Transform.translate(
                              offset: Offset(0, 20 * (1 - value)),
                              child: child,
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: AppTheme.accent.withOpacity(0.3), width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.accent.withOpacity(0.15),
                                blurRadius: 30,
                                spreadRadius: 5,
                              )
                            ],
                          ),
                          child: SingleChildScrollView(
                            child: Text(
                              _insight ?? '',
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 18,
                                height: 1.6,
                                letterSpacing: 0.3,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: _isLoading ? null : () {
                  // Guardar el sueño en la memoria local
                  ref.read(journalProvider.notifier).addDream(DreamEntry(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    date: widget.date,
                    text: widget.dreamText,
                    insight: _insight,
                  ));
                  // Volver al inicio limpiando el stack
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const CalendarScreen()),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  backgroundColor: AppTheme.accent,
                  foregroundColor: AppTheme.background,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 8,
                  shadowColor: AppTheme.accent.withOpacity(0.5),
                ),
                child: const Text('Guardar y volver', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
