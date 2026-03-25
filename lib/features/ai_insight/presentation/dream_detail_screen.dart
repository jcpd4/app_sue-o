import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../../core/theme/app_theme.dart';
import '../../journal/domain/dream_entry.dart';
import '../data/gemini_service.dart';

class DreamDetailScreen extends ConsumerStatefulWidget {
  final DreamEntry dream;

  const DreamDetailScreen({super.key, required this.dream});

  @override
  ConsumerState<DreamDetailScreen> createState() => _DreamDetailScreenState();
}

class ChatMessage {
  final String text;
  final bool isUser;
  ChatMessage(this.text, this.isUser);
}

class _DreamDetailScreenState extends ConsumerState<DreamDetailScreen> {
  final TextEditingController _chatController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;
  ChatSession? _chatSession;

  @override
  void initState() {
    super.initState();
    // Cargar historial si existe
    if (widget.dream.chatHistory != null && widget.dream.chatHistory!.isNotEmpty) {
      for (var msg in widget.dream.chatHistory!) {
        _messages.add(ChatMessage(msg['text']!, msg['role'] == 'user'));
      }
    } else {
      // Flujo de primera vez (Añadimos el sueño de base a la interfaz de lectura)
      _messages.add(ChatMessage(widget.dream.text, true));
      if (widget.dream.insight != null && widget.dream.insight!.isNotEmpty) {
        _messages.add(ChatMessage(widget.dream.insight!, false));
        _messages.add(ChatMessage('¿Hay algún detalle de este sueño del que quieras explorar más a fondo?', false));
      } else {
        _messages.add(ChatMessage('¡Hola! Soy el Oráculo. Tu sueño está guardado intacto. ¿Qué emoción predominante sentiste durante el mismo?', false));
      }
      _syncHistory(); // Guardar el inicio automático
    }
    _initChat();
  }

  void _syncHistory() {
    final history = _messages.map((m) => {'role': m.isUser ? 'user' : 'ai', 'text': m.text}).toList();
    ref.read(journalProvider.notifier).updateDreamChat(widget.dream.id, history);
  }

  void _initChat() {
    final service = ref.read(geminiServiceProvider);
    _chatSession = service.startDreamChat();
    if (_chatSession != null) {
      _chatSession!.sendMessage(Content.text("Contexto invisible para inicializar: El usuario ha tenido el siguiente sueño: ${widget.dream.text}"));
    }
  }

  Future<void> _sendMessage() async {
    final text = _chatController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(text, true));
      _chatController.clear();
      _isTyping = true;
    });
    _scrollToBottom();
    _syncHistory();

    // Lógica Demo si no hay API conectada
    if (_chatSession == null) {
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        setState(() {
          _messages.add(ChatMessage("Ese es un detalle muy profundo... ¿Crees que ese sentimiento se relaciona con algo que estés experimentando actualmente en tu vida diurna?", false));
          _isTyping = false;
        });
        _scrollToBottom();
        _syncHistory();
      }
    } else {
      // Chat Real Gemini
      try {
        final response = await _chatSession!.sendMessage(Content.text(text));
        if (mounted) {
          setState(() {
            _messages.add(ChatMessage(response.text ?? 'Hmmm... cuéntame un poco más.', false));
            _isTyping = false;
          });
          _scrollToBottom();
          _syncHistory();
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _messages.add(ChatMessage('Vaya, parece que hemos perdido la conexión con las estrellas.', false));
            _isTyping = false;
          });
          _scrollToBottom();
        }
      }
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppTheme.surface : AppTheme.lightSurface;
    final textColor = isDark ? AppTheme.textPrimary : AppTheme.lightTextPrimary;
    final textMuted = isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.dream.date.day}/${widget.dream.date.month}/${widget.dream.date.year}', style: TextStyle(color: textColor)),
        backgroundColor: isDark ? AppTheme.background : AppTheme.lightBackground,
        iconTheme: IconThemeData(color: textColor),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return _buildChatBubble(msg, isDark, surfaceColor, textColor);
              },
            ),
          ),
          if (_isTyping)
            Padding(
              padding: const EdgeInsets.only(bottom: 12.0, left: 24),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('El oráculo está escribiendo...', style: TextStyle(color: textMuted, fontStyle: FontStyle.italic, fontSize: 13)),
              ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: surfaceColor,
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -2))
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _chatController,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        hintText: 'Habla con el oráculo...',
                        hintStyle: TextStyle(color: textMuted.withOpacity(0.6)),
                        border: InputBorder.none,
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  IconButton(
                    onPressed: _sendMessage,
                    icon: const Icon(Icons.send_rounded, color: AppTheme.accent),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildChatBubble(ChatMessage message, bool isDark, Color surface, Color textP) {
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: message.isUser ? AppTheme.accent.withOpacity(0.9) : surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(message.isUser ? 20 : 0),
            bottomRight: Radius.circular(message.isUser ? 0 : 20),
          ),
          border: message.isUser ? null : Border.all(color: AppTheme.accent.withOpacity(0.2)),
        ),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
        child: Text(
          message.text,
          style: TextStyle(
            color: message.isUser ? Colors.white : textP,
            fontSize: 16,
            height: 1.5,
          ),
        ),
      ),
    );
  }
}
