import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import '../providers/message_provider.dart';
import '../providers/share_provider.dart';
import '../services/whatsapp_service.dart';
import '../services/clipboard_service.dart';

class MessageScreen extends ConsumerStatefulWidget {
  const MessageScreen({super.key});

  @override
  ConsumerState<MessageScreen> createState() => _MessageScreenState();
}

class _MessageScreenState extends ConsumerState<MessageScreen> {
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  String _completePhoneNumber = '';

  @override
  void initState() {
    super.initState();
    
    // Check if there's shared text and pre-fill message
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sharedText = ref.read(shareProvider).sharedText;
      if (sharedText != null && sharedText.isNotEmpty) {
        _messageController.text = sharedText;
        ref.read(messageProvider.notifier).setMessage(sharedText);
        ref.read(shareProvider.notifier).markAsHandled();
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pasteFromClipboard() async {
    final text = await ClipboardService.getClipboardText();
    if (text != null && text.isNotEmpty) {
      _messageController.text = text;
      ref.read(messageProvider.notifier).setMessage(text);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pasted from clipboard')),
        );
      }
    }
  }

  Future<void> _openWhatsApp() async {
    final messageState = ref.read(messageProvider);
    
    if (_completePhoneNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a phone number')),
      );
      return;
    }

    ref.read(messageProvider.notifier).setLoading(true);

    // Check if WhatsApp is installed
    final isInstalled = await WhatsAppService.isWhatsAppInstalled();
    if (!isInstalled && mounted) {
      ref.read(messageProvider.notifier).setLoading(false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('WhatsApp is not installed on this device'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Launch WhatsApp
    final success = await WhatsAppService.sendMessage(
      phoneNumber: _completePhoneNumber,
      message: messageState.message,
    );

    if (mounted) {
      ref.read(messageProvider.notifier).setLoading(false);

      if (success) {
        // Save to recent contacts
        await ref.read(messageProvider.notifier).saveToRecents();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Opening WhatsApp...')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to open WhatsApp'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final messageState = ref.watch(messageProvider);
    final recentContactsAsync = ref.watch(recentContactsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('WhatsApp Quick Message'),
        elevation: 2,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Phone number input
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Phone Number',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    IntlPhoneField(
                      controller: _phoneController,
                      decoration: const InputDecoration(
                        labelText: 'Phone Number',
                        border: OutlineInputBorder(),
                        hintText: 'Enter phone number',
                      ),
                      initialCountryCode: 'US',
                      onChanged: (phone) {
                        _completePhoneNumber = phone.completeNumber;
                        ref.read(messageProvider.notifier).setPhoneNumber(phone.completeNumber);
                      },
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Message input
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Message (Optional)',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.paste),
                          onPressed: _pasteFromClipboard,
                          tooltip: 'Paste from clipboard',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _messageController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Enter your message here...',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        ref.read(messageProvider.notifier).setMessage(value);
                      },
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Open WhatsApp button
            ElevatedButton.icon(
              onPressed: messageState.isLoading ? null : _openWhatsApp,
              icon: messageState.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
              label: Text(
                messageState.isLoading ? 'Opening...' : 'Open WhatsApp',
                style: const TextStyle(fontSize: 16),
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: const Color(0xFF25D366), // WhatsApp green
                foregroundColor: Colors.white,
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Recent contacts
            recentContactsAsync.when(
              data: (contacts) {
                if (contacts.isEmpty) {
                  return const SizedBox.shrink();
                }
                
                return Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Recent Contacts',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 12),
                        ...contacts.take(5).map((contact) => ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.person),
                          ),
                          title: Text(contact.displayText),
                          subtitle: Text(
                            'Last used: ${_formatDate(contact.lastUsed)}',
                          ),
                          onTap: () {
                            _phoneController.text = contact.phoneNumber;
                            _completePhoneNumber = contact.phoneNumber;
                            ref.read(messageProvider.notifier).setPhoneNumber(contact.phoneNumber);
                          },
                        )),
                      ],
                    ),
                  ),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
  
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
