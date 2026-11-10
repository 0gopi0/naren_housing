import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/common.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _message = TextEditingController();
  String _interest = 'Buying a property';

  static const _interests = [
    'Buying a property',
    'Selling a property',
    'Renting a property',
    'Construction',
  ];

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _message.dispose();
    super.dispose();
  }

  void _send() {
    final name = _name.text.trim();
    final phone = _phone.text.trim();
    if (name.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add your name and phone number.')),
      );
      return;
    }
    final text = 'Hello Naren Housing,\n\n'
        'Name: $name\n'
        'Phone: $phone\n'
        'Interest: $_interest\n'
        '${_message.text.trim().isEmpty ? '' : 'Message: ${_message.text.trim()}\n'}';
    openWhatsApp(message: text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contact us')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.navy, AppColors.navyDeep]),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Talk to our team',
                  style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 8),
                SizedBox(width: 44, child: GoldRule()),
                SizedBox(height: 10),
                Text(
                  'Site visits, pricing, paperwork — ask us anything about a property in Trichy.',
                  style: TextStyle(color: Color(0xFFC3CDD6), fontSize: 12.5, height: 1.55),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              children: [
                _tile(Icons.call_rounded, 'Call', Contact.phone, openCall),
                _tile(Icons.chat_rounded, 'WhatsApp', Contact.phone, () => openWhatsApp(
                      message: 'Hello Naren Housing, I have a property enquiry.',
                    )),
                _tile(Icons.mail_outline_rounded, 'Email', Contact.email, openEmail),
                _tile(Icons.place_outlined, 'Office', Contact.address, openMap),
                _tile(Icons.schedule_rounded, 'Working hours', Contact.hours, null),
              ],
            ),
          ),
          const SectionTitle(
            title: 'Send an enquiry',
            subtitle: 'Fill this in and your message opens in WhatsApp, ready to send.',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                TextField(
                  controller: _name,
                  textInputAction: TextInputAction.next,
                  decoration: _dec('Your name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: _dec('Phone number'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: _interest,
                  decoration: _dec('I am interested in'),
                  items: [
                    for (final i in _interests)
                      DropdownMenuItem(value: i, child: Text(i, style: const TextStyle(fontSize: 13.5))),
                  ],
                  onChanged: (v) => setState(() => _interest = v ?? _interest),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _message,
                  minLines: 3,
                  maxLines: 5,
                  decoration: _dec('Message (optional)'),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _send,
                    icon: const Icon(Icons.send_rounded, size: 18),
                    label: const Text('Send enquiry'),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'By contacting us you agree that our team may call or message you about your enquiry.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: AppColors.muted, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _dec(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13.5, color: AppColors.muted),
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.navy, width: 1.4),
        ),
      );

  Widget _tile(IconData icon, String label, String value, VoidCallback? onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.gold.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: const Color(0xFF8A6A0B)),
        ),
        title: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        subtitle: Text(
          value,
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.ink),
        ),
        trailing: onTap == null ? null : const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
      ),
    );
  }
}
