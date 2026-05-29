import 'package:crypto_tracker/core/theme.dart';
import 'package:crypto_tracker/features/ai_chat/bloc/ai_chat_bloc.dart';
import 'package:crypto_tracker/features/ai_chat/bloc/ai_chat_event.dart';
import 'package:crypto_tracker/features/ai_chat/bloc/ai_chat_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

class AiChatBottomSheet extends StatefulWidget {
  final String coinId;
  final String coinName;
  final String coinSymbol;
  final String? imageUrl;
  final String currentPrice;
  final String change24h;
  final int? rank;

  const AiChatBottomSheet({
    super.key,
    required this.coinId,
    required this.coinName,
    required this.coinSymbol,
    this.imageUrl,
    required this.currentPrice,
    required this.change24h,
    this.rank,
  });

  @override
  State<AiChatBottomSheet> createState() => _AiChatBottomSheetState();
}

class _AiChatBottomSheetState extends State<AiChatBottomSheet> {
  final _controller = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _send() {
    // 1. Extract and capture the string snapshot firmly
    final queryText = _controller.text.trim();
    if (queryText.isEmpty) return;

    // 2. Dispatch the event first using the immutable variable
    context.read<AiChatBloc>().add(
      SendMessage(queryText, {
        'name': widget.coinName,
        'symbol': widget.coinSymbol.toUpperCase(),
        'price': widget.currentPrice,
        'change24h': widget.change24h,
        'rank': '${widget.rank ?? '-'}',
        'query': queryText,
      }),
    );

    _controller.clear();

    // 4. Animate down gracefully
    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
  }

  void _scrollToBottom() {
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  AppColorExt get _c => Theme.of(context).appColors;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          _buildHandle(),
          _buildHeader(),
          Divider(color: _c.border, height: 1),
          Expanded(child: _buildMessages()),
          _buildInput(),
        ],
      ),
    );
  }

  Widget _buildHandle() {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: _c.textMuted.withOpacity(0.4),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _c.card,
              shape: BoxShape.circle,
              border: Border.all(color: _c.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: widget.imageUrl != null
                ? Image.network(
                    widget.imageUrl!,
                    errorBuilder: (_, __, ___) =>
                        Icon(Icons.auto_awesome, size: 16, color: _c.accent),
                  )
                : Icon(Icons.auto_awesome, size: 16, color: _c.accent),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Assistant',
                  style: GoogleFonts.nunitoSans(
                    color: _c.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  widget.coinName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.nunitoSans(
                    color: _c.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.auto_awesome, color: _c.accent, size: 18),
        ],
      ),
    );
  }

  Widget _buildMessages() {
    return BlocBuilder<AiChatBloc, AiChatState>(
      builder: (context, state) {
        if (state is AiChatInitial) return _buildWelcome();
        return ListView.builder(
          controller: _scrollCtrl,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          physics: const BouncingScrollPhysics(),
          itemCount:
              state.messages.length +
              (state is AiChatLoading || state is AiChatError ? 1 : 0),
          itemBuilder: (_, i) {
            if (i == state.messages.length) {
              if (state is AiChatLoading) return _buildTyping();
              if (state is AiChatError) return _buildErrorBanner(state.message);
              return const SizedBox.shrink();
            }
            return _buildMessage(state.messages[i]);
          },
        );
      },
    );
  }

  Widget _buildWelcome() {
    return ListView(
      controller: _scrollCtrl,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _c.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _c.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome, color: _c.accent, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'Ask me anything about ${widget.coinName}',
                    style: GoogleFonts.nunitoSans(
                      color: _c.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'What affects ${widget.coinSymbol.toUpperCase()}\'s price today?',
                style: GoogleFonts.nunitoSans(
                  color: _c.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'How does ${widget.coinSymbol.toUpperCase()} compare to Bitcoin?',
                style: GoogleFonts.nunitoSans(
                  color: _c.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'What is the long-term outlook for this project?',
                style: GoogleFonts.nunitoSans(
                  color: _c.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Explain the technology behind this coin',
                style: GoogleFonts.nunitoSans(
                  color: _c.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMessage(ChatMessage msg) {
    final isUser = msg.isUser;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: _c.accent.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.auto_awesome, size: 12, color: _c.accent),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.72,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isUser ? _c.accent : _c.card,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(14),
                  topRight: const Radius.circular(14),
                  bottomLeft: Radius.circular(isUser ? 14 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 14),
                ),
                border: !isUser ? Border.all(color: _c.border) : null,
              ),
              child: Text(
                msg.text,
                style: GoogleFonts.nunitoSans(
                  color: isUser ? Colors.white : _c.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
            ),
          ),
          if (isUser) const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildTyping() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: _c.accent.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.auto_awesome, size: 12, color: _c.accent),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: _c.card,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
                bottomRight: Radius.circular(14),
              ),
              border: Border.all(color: _c.border),
            ),
            child: _TypingDots(color: _c.accent),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _c.priceDown.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _c.priceDown.withOpacity(0.3)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline, color: _c.priceDown, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Failed to get response',
                    style: GoogleFonts.nunitoSans(
                      color: _c.priceDown,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message,
                    style: GoogleFonts.nunitoSans(
                      color: _c.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: _c.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              style: GoogleFonts.nunitoSans(
                color: _c.textPrimary,
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: 'Ask about ${widget.coinSymbol.toUpperCase()}...',
                hintStyle: GoogleFonts.nunitoSans(
                  color: _c.textMuted,
                  fontSize: 13,
                ),
                filled: true,
                fillColor: _c.card,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(color: _c.accent, shape: BoxShape.circle),
            child: IconButton(
              icon: const Icon(
                Icons.arrow_upward_rounded,
                color: Colors.white,
                size: 18,
              ),
              onPressed: _send,
              splashRadius: 20,
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingDots extends StatefulWidget {
  final Color color;
  const _TypingDots({required this.color});

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        final delay = i * 0.15;
        return AnimatedBuilder(
          animation: _ctrl,
          builder: (_, child) {
            final t = ((_ctrl.value - delay) % 1.0).clamp(0.0, 1.0);
            final opacity = (t < 0.5) ? 0.3 + t * 1.4 : 1.0 - (t - 0.5) * 1.4;
            return Opacity(opacity: opacity.clamp(0.3, 1.0), child: child);
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: widget.color,
              shape: BoxShape.circle,
            ),
          ),
        );
      }),
    );
  }
}
