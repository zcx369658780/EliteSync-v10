import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_chat_core/flutter_chat_core.dart' as flyer;
import 'package:flutter_chat_ui/flutter_chat_ui.dart' as flyer_ui;

class LiveChatTimeline extends StatefulWidget {
  const LiveChatTimeline({
    super.key,
    required this.accountId,
    required this.messages,
    required this.messageBuilder,
    this.historyControl,
  });

  final int? accountId;
  final List<Map<String, dynamic>> messages;
  final Widget Function(BuildContext, Map<String, dynamic>) messageBuilder;
  final Widget? historyControl;

  @override
  State<LiveChatTimeline> createState() => _LiveChatTimelineState();
}

class _LiveChatTimelineState extends State<LiveChatTimeline> {
  late final flyer.InMemoryChatController _controller;
  late Map<String, Map<String, dynamic>> _rows;

  @override
  void initState() {
    super.initState();
    _controller = flyer.InMemoryChatController(messages: _project());
  }

  @override
  void didUpdateWidget(covariant LiveChatTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.messages, widget.messages)) return;
    final next = _project();
    if (!listEquals(next, _controller.messages)) {
      unawaited(_controller.setMessages(next, animated: false));
    }
  }

  List<flyer.Message> _project() {
    // The library receives ordering identities only. EliteSync owns message
    // content, private bytes, authorization and delivery status.
    _rows = {for (final item in widget.messages) item['id'].toString(): item};
    return [
      for (final row in _rows.entries)
        flyer.Message.custom(
          id: row.key,
          authorId: row.value['sender_id']?.toString() ?? '',
        ),
    ];
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return flyer_ui.Chat(
      currentUserId: widget.accountId?.toString() ?? '',
      resolveUser: (id) async => flyer.User(id: id),
      chatController: _controller,
      backgroundColor: Colors.transparent,
      builders: flyer.Builders(
        composerBuilder: (_) => const SizedBox.shrink(),
        customMessageBuilder: (_, _, _, {required isSentByMe, groupStatus}) =>
            const SizedBox.shrink(),
        chatMessageBuilder:
            (
              context,
              message,
              _,
              _,
              _, {
              isRemoved,
              required isSentByMe,
              groupStatus,
            }) {
              final row = _rows[message.id];
              return row == null || isRemoved == true
                  ? const SizedBox.shrink()
                  : widget.messageBuilder(context, row);
            },
        emptyChatListBuilder: (_) => const SizedBox.shrink(),
        chatAnimatedListBuilder: (_, itemBuilder) => flyer_ui.ChatAnimatedList(
          key: PageStorageKey(widget.key),
          itemBuilder: itemBuilder,
          reversed: true,
          topPadding: 8,
          bottomPadding: 8,
          handleSafeArea: false,
          insertAnimationDuration: Duration.zero,
          removeAnimationDuration: Duration.zero,
          topSliver: widget.historyControl == null
              ? null
              : SliverToBoxAdapter(child: Center(child: widget.historyControl)),
        ),
      ),
    );
  }
}
