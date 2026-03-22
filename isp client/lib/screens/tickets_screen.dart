import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/db_service.dart';
import '../services/auth_service.dart';
import '../services/admin_service.dart';
import '../models/ticket.dart';
import '../theme/app_theme.dart';

class TicketsScreen extends StatefulWidget {
  const TicketsScreen({super.key});

  @override
  State<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends State<TicketsScreen> {
  final _subject = TextEditingController();
  final _message = TextEditingController();

  int _lastViewedAt = 0;
  int _unreadReplies = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthService>();
      if (auth.user != null) {
        _loadLastViewedAt(auth.user!.uid);
      }
    });
  }

  Future<void> _loadLastViewedAt(String uid) async {
    final db = context.read<DbService>();
    final last = await db.getLastTicketViewAt(uid);
    if (!mounted) return;
    setState(() {
      _lastViewedAt = last;
    });
  }

  Future<void> _markRepliesRead(String uid) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await context.read<DbService>().setLastTicketViewAt(uid, now);
    if (!mounted) return;
    setState(() {
      _lastViewedAt = now;
      _unreadReplies = 0;
    });
  }

  @override
  void dispose() {
    _subject.dispose();
    _message.dispose();
    super.dispose();
  }

  int _computeUnreadReplies(List<Ticket> tickets) {
    var count = 0;
    for (final ticket in tickets) {
      for (final msg in ticket.messages) {
        if (msg is Map && msg['from'] == 'admin') {
          final ts = msg['createdAt'];
          if (ts is int && ts > _lastViewedAt) {
            count += 1;
          }
        }
      }
    }
    return count;
  }

  bool _ticketHasUnread(Ticket ticket) {
    for (final msg in ticket.messages) {
      if (msg is Map && msg['from'] == 'admin') {
        final ts = msg['createdAt'];
        if (ts is int && ts > _lastViewedAt) {
          return true;
        }
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    
    if (auth.user == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Support Tickets'),
          elevation: 0,
        ),
        body: const Center(
          child: Text('Please log in to submit tickets'),
        ),
      );
    }

    final uid = auth.user!.uid;
    final db = context.read<DbService>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Support Tickets'),
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Submit a Ticket',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppTheme.textDark : AppTheme.textLight,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _subject,
                  decoration: const InputDecoration(
                    labelText: 'Subject',
                    hintText: 'Describe your issue',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _message,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Message',
                    hintText: 'Provide details about your issue',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (_subject.text.isEmpty || _message.text.isEmpty) return;

                      try {
                        final auth = context.read<AuthService>();
                        if (auth.user == null) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('You must be logged in to submit a ticket'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                          return;
                        }

                        print('Submitting ticket for user: ${auth.user!.uid}');
                        await db.submitTicket(
                          auth.user!.uid,
                          _subject.text.trim(),
                          _message.text.trim(),
                        );

                        _subject.clear();
                        _message.clear();

                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Ticket raised successfully!'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      } catch (e) {
                        print('Ticket submission error: $e');
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Failed to submit ticket: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
                    child: const Text('Submit Ticket'),
                  ),
                ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 16),
            height: 1,
            color: isDark ? AppTheme.borderDark : const Color(0xFFE5E7EB),
          ),
          if (unreadReplies > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: isDark ? Colors.blueGrey.shade900 : Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? Colors.blueGrey.shade700 : Colors.blue.shade200,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'You have $unreadReplies new admin ${unreadReplies == 1 ? 'reply' : 'replies'}.',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.blue.shade900,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _markRepliesRead(uid),
                      child: Text(
                        'Mark read',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : AppTheme.primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Recent Tickets',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? AppTheme.textDark : AppTheme.textLight,
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Ticket>>(
              stream: db.ticketsStream(uid),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final tickets = snap.data ?? [];
                final unreadReplies = _computeUnreadReplies(tickets);

                if (tickets.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.support_agent_outlined,
                          size: 64,
                          color: isDark
                              ? AppTheme.textDarkSecondary
                              : AppTheme.textLightSecondary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No tickets yet',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? AppTheme.textDark
                                : AppTheme.textLight,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: tickets.length,
                  itemBuilder: (_, i) {
                    final t = tickets[i];
                    final statusColor = t.status == 'closed'
                        ? AppTheme.successColor
                        : t.status == 'in_progress'
                            ? AppTheme.primaryColor
                            : AppTheme.warningColor;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.cardDark : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? AppTheme.borderDark
                              : const Color(0xFFE5E7EB),
                        ),
                      ),
                      child: Theme(
                        data: Theme.of(context).copyWith(
                          dividerColor: Colors.transparent,
                        ),
                        child: ExpansionTile(
                          onExpansionChanged: (isExpanded) {
                            if (isExpanded && _ticketHasUnread(t)) {
                              _markRepliesRead(uid);
                            }
                          },
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  t.subject,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? AppTheme.textDark : AppTheme.textLight,
                                  ),
                                ),
                              ),
                              if (_ticketHasUnread(t))
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'New',
                                    style: GoogleFonts.inter(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          subtitle: Text(
                            '${t.createdAt.toLocal()}',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: isDark ? AppTheme.textDarkSecondary : AppTheme.textLightSecondary,
                            ),
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              t.status,
                              style: GoogleFonts.inter(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: statusColor,
                              ),
                            ),
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ...t.messages.map((msg) {
                                    final isUserMessage = msg['from'] == 'user';
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          isUserMessage
                                              ? 'Your Message'
                                              : 'Admin Reply',
                                          style: GoogleFonts.inter(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: isUserMessage
                                                ? (isDark
                                                    ? AppTheme
                                                        .textDarkSecondary
                                                    : AppTheme
                                                        .textLightSecondary)
                                                : AppTheme.primaryColor,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: isUserMessage
                                                ? Colors.transparent
                                                : (isDark
                                                    ? Colors.blue.withValues(alpha: 0.1)
                                                    : Colors.blue.withValues(alpha: 0.05)),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            border: Border.all(
                                              color: isUserMessage
                                                  ? Colors.transparent
                                                  : AppTheme.primaryColor.withValues(alpha: 0.2),
                                            ),
                                          ),
                                          child: Text(
                                            msg['text'] ?? '',
                                            style: GoogleFonts.inter(
                                              fontSize: 14,
                                              color: isDark
                                                  ? AppTheme.textDark
                                                  : AppTheme.textLight,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                      ],
                                    );
                                  }).toList(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
