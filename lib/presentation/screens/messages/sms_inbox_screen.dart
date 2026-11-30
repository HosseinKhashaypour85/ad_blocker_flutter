import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/services/sms_notification_access.dart';

class SmsInboxScreen extends StatefulWidget {
  const SmsInboxScreen({super.key});

  @override
  State<SmsInboxScreen> createState() => _SmsInboxScreenState();
}

class _SmsInboxScreenState extends State<SmsInboxScreen> {
  List<Map<String, dynamic>> _messages = const [];
  final List<Map<String, dynamic>> _pendingSentMessages = [];
  bool _loading = true;
  String? _error;
  String? _activeAddress;
  String _search = '';
  final TextEditingController _composerController = TextEditingController();
  final ScrollController _threadScrollController = ScrollController();
  int _chatTheme = 0;
  bool _showLatestButton = false;
  static const _chatColors = <Color>[
    Color(0xFFF4F7FA), Color(0xFFE8F5E9), Color(0xFFFFF3E0), Color(0xFFEDE7F6),
  ];

  @override
  void dispose() {
    _composerController.dispose();
    _threadScrollController.removeListener(_updateLatestButton);
    _threadScrollController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _threadScrollController.addListener(_updateLatestButton);
    _loadMessages();
    _loadChatTheme();
  }

  Future<void> _loadChatTheme() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() => _chatTheme = prefs.getInt('sms_chat_theme') ?? 0);
  }

  Future<void> _setChatTheme(int value) async {
    setState(() => _chatTheme = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('sms_chat_theme', value);
  }

  void _updateLatestButton() {
    if (!_threadScrollController.hasClients) return;
    final show = _threadScrollController.position.maxScrollExtent - _threadScrollController.offset > 220;
    if (show != _showLatestButton && mounted) setState(() => _showLatestButton = show);
  }

  void _scrollToLatest({bool animated = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_threadScrollController.hasClients) return;
      final end = _threadScrollController.position.maxScrollExtent;
      if (animated) {
        _threadScrollController.animateTo(end, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      } else {
        _threadScrollController.jumpTo(end);
      }
    });
  }

  Future<void> _loadMessages() async {
    setState(() { _loading = true; _error = null; });
    try {
      await Permission.contacts.request();
      final messages = await SmsNotificationAccess.readSmsInbox();
      if (!mounted) return;
      final unmatchedPending = <Map<String, dynamic>>[];
      for (final pending in _pendingSentMessages) {
        final found = messages.any((saved) =>
            saved['type'] == 2 &&
            _normalize(saved['address']?.toString() ?? '') == _normalize(pending['address']?.toString() ?? '') &&
            saved['body'] == pending['body'] &&
            ((saved['date'] as num?)?.toInt() ?? 0) >= ((pending['date'] as num).toInt() - 120000));
        if (!found) unmatchedPending.add(pending);
      }
      _pendingSentMessages
        ..clear()
        ..addAll(unmatchedPending);
      setState(() { _messages = [...messages, ...unmatchedPending]; _loading = false; });
      if (_activeAddress != null) _scrollToLatest(animated: false);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'خواندن پیامک‌ها ناموفق بود. برنامه باید دسترسی SMS داشته باشد.';
      });
    }
  }

  Map<String, List<Map<String, dynamic>>> get _conversations {
    final grouped = <String, List<Map<String, dynamic>>>{};
    for (final message in _messages) {
      final address = message['address']?.toString().trim() ?? '';
      if (address.isEmpty) continue;
      grouped.putIfAbsent(_normalize(address), () => []).add(message);
    }
    return grouped;
  }

  String _normalize(String value) =>
      value.replaceAll(RegExp(r'[^0-9+]'), '').replaceFirst(RegExp(r'^\+98'), '0');

  Future<void> _openConversation(String key) async {
    setState(() => _activeAddress = key);
    final thread = _conversations[key] ?? const <Map<String, dynamic>>[];
    final threadId = thread.isEmpty ? null : thread.first['threadId'];
    if (threadId is num) {
      try {
        await SmsNotificationAccess.markConversationRead(threadId: threadId.toInt());
        if (!mounted) return;
        setState(() {
          _messages = _messages.map((message) =>
              message['threadId'] == threadId ? {...message, 'read': true} : message).toList();
        });
      } catch (_) {
        // The conversation is still readable if the SMS provider rejects the update.
      }
    }
  }

  String _displayName(Map<String, dynamic> message) {
    final name = message['contactName']?.toString().trim() ?? '';
    return name.isNotEmpty ? name : (message['address']?.toString() ?? 'شماره ناشناس');
  }

  Future<void> _startConversation() async {
    final controller = TextEditingController();
    final address = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('پیام جدید'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'شمارهٔ تلفن', border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('انصراف')),
          FilledButton(
            onPressed: () {
              final value = controller.text.trim();
              if (value.isNotEmpty) Navigator.pop(dialogContext, value);
            },
            child: const Text('ادامه'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (address == null || !mounted) return;
    final key = _normalize(address);
    if (!_conversations.containsKey(key)) {
      setState(() {
        _messages = [..._messages, {
          'address': address, 'body': '', 'date': DateTime.now().millisecondsSinceEpoch,
          'type': 2, 'contactName': address, 'photo': null,
        }];
      });
    }
    setState(() => _activeAddress = key);
  }

  @override
  Widget build(BuildContext context) {
    if (_activeAddress != null) return _buildThread(_activeAddress!);
    if (_loading && _messages.isEmpty) return const Center(child: CircularProgressIndicator());
    if (_error != null && _messages.isEmpty) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(_error!, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        FilledButton(onPressed: _loadMessages, child: const Text('تلاش دوباره')),
      ]));
    }

    final conversations = _conversations.entries.where((entry) {
      if (_search.trim().isEmpty) return true;
      final latest = entry.value.first;
      final query = _search.trim().toLowerCase();
      return _displayName(latest).toLowerCase().contains(query) ||
          (latest['address']?.toString().toLowerCase().contains(query) ?? false) ||
          entry.value.any((m) => m['body']?.toString().toLowerCase().contains(query) ?? false);
    }).toList()
      ..sort((a, b) => _dateOf(b.value.first).compareTo(_dateOf(a.value.first)));

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _startConversation, tooltip: 'پیام جدید', child: const Icon(Icons.edit_outlined),
      ),
      body: RefreshIndicator(
        onRefresh: _loadMessages,
        child: CustomScrollView(physics: const AlwaysScrollableScrollPhysics(), slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            sliver: SliverToBoxAdapter(child: TextField(
              onChanged: (value) => setState(() => _search = value),
              decoration: InputDecoration(
                hintText: 'جستجو در گفتگوها و پیام‌ها', prefixIcon: const Icon(Icons.search),
                filled: true, border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28), borderSide: BorderSide.none,
                ),
              ),
            )),
          ),
          if (conversations.isEmpty)
            const SliverFillRemaining(hasScrollBody: false, child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [Icon(Icons.forum_outlined, size: 56), SizedBox(height: 12), Text('گفتگویی پیدا نشد.')],
            ))
          else
            SliverList.builder(
              itemCount: conversations.length,
              itemBuilder: (context, index) {
                final entry = conversations[index];
                final latest = entry.value.first;
                final unread = entry.value.where((m) => m['type'] != 2 && m['read'] != true).length;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                  leading: _ContactAvatar(name: _displayName(latest), photo: latest['photo']?.toString()),
                  title: Row(children: [
                    Expanded(child: Text(_displayName(latest), maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontWeight: unread > 0 ? FontWeight.bold : FontWeight.w600))),
                    Text(_formatDate(_dateOf(latest), short: true), style: Theme.of(context).textTheme.labelSmall),
                  ]),
                  subtitle: Row(children: [
                    if (latest['type'] == 2) const Padding(
                      padding: EdgeInsetsDirectional.only(end: 4), child: Icon(Icons.done, size: 16),
                    ),
                    Expanded(child: Text(
                      latest['body']?.toString().isNotEmpty == true ? latest['body'].toString() : 'شروع گفتگو',
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                    )),
                    if (unread > 0) Container(
                      margin: const EdgeInsetsDirectional.only(start: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, borderRadius: BorderRadius.circular(20)),
                      child: Text('$unread', style: TextStyle(color: Theme.of(context).colorScheme.onPrimary, fontSize: 11)),
                    ),
                  ]),
                  onTap: () => _openConversation(entry.key),
                );
              },
            ),
        ]),
      ),
    );
  }

  Widget _buildThread(String key) {
    final messages = (_conversations[key] ?? [])
        .where((message) => message['body']?.toString().isNotEmpty == true).toList()
      ..sort((a, b) => _dateOf(a).compareTo(_dateOf(b)));
    final thread = _conversations[key] ?? const <Map<String, dynamic>>[];
    final header = thread.isNotEmpty
        ? thread.first
        : <String, dynamic>{'address': key, 'contactName': key};
    final controller = _composerController;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => setState(() => _activeAddress = null)),
        titleSpacing: 0,
        title: Row(children: [
          _ContactAvatar(name: _displayName(header), photo: header['photo']?.toString(), radius: 18),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_displayName(header), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(header['address']?.toString() ?? '', style: Theme.of(context).textTheme.labelSmall),
          ])),
        ]),
        actions: [
          PopupMenuButton<int>(
            tooltip: 'تم گفتگو',
            icon: const Icon(Icons.palette_outlined),
            onSelected: _setChatTheme,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 0, child: Text('روشن')),
              PopupMenuItem(value: 1, child: Text('سبز')),
              PopupMenuItem(value: 2, child: Text('کهربایی')),
              PopupMenuItem(value: 3, child: Text('یاسی')),
            ],
          ),
          IconButton(
          tooltip: 'اطلاعات مخاطب',
          onPressed: () => showModalBottomSheet<void>(context: context, builder: (context) => SafeArea(
            child: ListTile(
              leading: _ContactAvatar(name: _displayName(header), photo: header['photo']?.toString()),
              title: Text(_displayName(header)), subtitle: Text(header['address']?.toString() ?? ''),
            ),
          )),
          icon: const Icon(Icons.info_outline),
        )],
      ),
      body: Container(color: _chatColors[_chatTheme], child: Column(children: [
        Expanded(child: messages.isEmpty
            ? const Center(child: Text('هنوز پیامی در این گفتگو نیست.'))
            : ListView.builder(
                controller: _threadScrollController,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final message = messages[index];
                  final sent = message['type'] == 2;
                  return Align(
                    alignment: sent ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                    child: Container(
                      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .78),
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.fromLTRB(13, 9, 13, 6),
                      decoration: BoxDecoration(
                        color: sent ? Theme.of(context).colorScheme.primaryContainer : Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(18), topRight: const Radius.circular(18),
                          bottomLeft: Radius.circular(sent ? 18 : 4), bottomRight: Radius.circular(sent ? 4 : 18),
                        ),
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Align(alignment: AlignmentDirectional.centerStart, child: SelectableText(message['body']?.toString() ?? '')),
                        const SizedBox(height: 3),
                        Text(_formatDate(_dateOf(message)), style: Theme.of(context).textTheme.labelSmall),
                      ]),
                    ),
                  );
                },
              )),
        if (_showLatestButton)
          IconButton.filledTonal(
            tooltip: 'رفتن به آخرین پیام',
            onPressed: () => _scrollToLatest(),
            icon: const Icon(Icons.arrow_downward),
          ),
        SafeArea(top: false, child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            IconButton(
              tooltip: 'پیوست MMS',
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('ارسال عکس و فایل MMS هنوز در این نسخه فعال نیست.')),
              ),
              icon: const Icon(Icons.attach_file),
            ),
            Expanded(child: TextField(
              controller: controller, minLines: 1, maxLines: 5, textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                hintText: 'پیامک', filled: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              ),
            )),
            const SizedBox(width: 6),
            IconButton.filled(
              tooltip: 'ارسال پیامک',
              onPressed: () async {
                final text = controller.text.trim();
                final address = header['address']?.toString() ?? '';
                if (text.isEmpty || address.isEmpty) return;
                try {
                  await SmsNotificationAccess.sendSms(address: address, body: text);
                  controller.clear();
                  final optimisticMessage = <String, dynamic>{
                    'address': address,
                    'body': text,
                    'date': DateTime.now().millisecondsSinceEpoch,
                    'type': 2,
                    'read': true,
                    'contactName': header['contactName'] ?? address,
                    'photo': header['photo'],
                    'threadId': header['threadId'],
                  };
                  _pendingSentMessages.add(optimisticMessage);
                  setState(() => _messages = [..._messages, optimisticMessage]);
                  _scrollToLatest();
                  await _loadMessages();
                } catch (error) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ارسال پیامک ناموفق بود: $error')));
                }
              },
              icon: const Icon(Icons.send),
            ),
          ]),
        )),
      ])),
    );
  }

  DateTime _dateOf(Map<String, dynamic> message) {
    final value = message['date'];
    return DateTime.fromMillisecondsSinceEpoch(value is num ? value.toInt() : 0);
  }

  String _formatDate(DateTime date, {bool short = false}) {
    final now = DateTime.now();
    if (date.year == now.year && date.month == now.month && date.day == now.day) {
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    }
    if (short) return '${date.month}/${date.day}';
    return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')} '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

class _ContactAvatar extends StatelessWidget {
  final String name;
  final String? photo;
  final double radius;

  const _ContactAvatar({required this.name, required this.photo, this.radius = 25});

  @override
  Widget build(BuildContext context) {
    ImageProvider<Object>? image;
    if (photo != null && photo!.isNotEmpty) {
      try { image = MemoryImage(base64Decode(photo!)); } catch (_) { image = null; }
    }
    final initial = name.trim().isEmpty ? '?' : String.fromCharCode(name.runes.first);
    return CircleAvatar(radius: radius, backgroundImage: image, child: image == null ? Text(initial) : null);
  }
}
