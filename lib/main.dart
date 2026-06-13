import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:uuid/uuid.dart';
import 'package:provider/provider.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'providers/app_state.dart';
import 'services/connectivity_service.dart';
import 'services/firebase_service.dart';
import 'services/api_service.dart';
import 'services/message_queue_service.dart';
import 'widgets/error_dialog.dart';
import 'widgets/offline_indicator.dart';
import 'screens/profile_screen.dart';
import 'screens/service_detail_screen.dart';
import 'screens/reservation_detail_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseService().initialize();
  runApp(const RezioApp());
}

class RezioApp extends StatelessWidget {
  const RezioApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
      ],
      child: MaterialApp(
        title: 'REZIO',
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          primaryColor: const Color(0xFF0a7ea4),
          scaffoldBackgroundColor: const Color(0xFF151718),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF0a7ea4),
            elevation: 0,
          ),
        ),
        home: const MainTabs(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

// ==================================================
// MAIN TABS: Chat / Admin Panel
// ==================================================
class MainTabs extends StatefulWidget {
  const MainTabs({Key? key}) : super(key: key);

  @override
  State<MainTabs> createState() => _MainTabsState();
}

class _MainTabsState extends State<MainTabs> {
  int _currentIndex = 0;
  late StreamSubscription<bool> _connectivitySubscription;

  final List<Widget> _tabs = [
    const ChatPage(),
    const AdminPanel(),
  ];

  @override
  void initState() {
    super.initState();
    _setupConnectivityListener();
  }

  void _setupConnectivityListener() {
    final connectivityService = ConnectivityService();
    _connectivitySubscription = connectivityService.onConnectivityChanged.listen((isOnline) {
      if (mounted) {
        context.read<AppState>().setOnlineStatus(isOnline);
        if (isOnline) {
          _syncPendingMessages();
        }
      }
    });
  }

  Future<void> _syncPendingMessages() async {
    try {
      final pendingMessages = await MessageQueueService.getPendingMessages();
      final appState = context.read<AppState>();
      
      for (final message in pendingMessages) {
        try {
          await ApiService.post(
            '/rezio/webhook',
            body: {
              'message': message.text,
              'userId': appState.userId,
            },
          );
          await MessageQueueService.removeMessage(message.id);
        } catch (e) {
          print('Failed to sync message: $e');
        }
      }
    } catch (e) {
      print('Sync error: $e');
    }
  }

  @override
  void dispose() {
    _connectivitySubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const OfflineIndicator(),
          Expanded(
            child: _tabs[_currentIndex],
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.chat),
            label: 'Sohbet',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.admin_panel_settings),
            label: 'Admin',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

// ==================================================
// CHAT PAGE
// ==================================================
class ChatPage extends StatefulWidget {
  const ChatPage({Key? key}) : super(key: key);

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadInitialMessages();
  }

  Future<void> _loadInitialMessages() async {
    final appState = context.read<AppState>();
    if (appState.messages.isEmpty) {
      // Load sample messages
      final welcomeMessage = Message(
        id: const Uuid().v4(),
        role: 'assistant',
        text: 'Merhaba! REZIO Rezervasyon Asistanı\'na hoşgeldiniz. Size nasıl yardımcı olabilirim?',
        timestamp: DateTime.now(),
      );
      await appState.addMessage(welcomeMessage);
    }
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final appState = context.read<AppState>();
    final isOnline = appState.isOnline;

    // Add user message
    final userMessage = Message(
      id: const Uuid().v4(),
      role: 'user',
      text: text,
      timestamp: DateTime.now(),
    );
    await appState.addMessage(userMessage);
    _messageController.clear();
    _scrollToBottom();

    setState(() => _isLoading = true);

    try {
      if (!isOnline) {
        // Queue message for later
        await MessageQueueService.queueMessage(userMessage);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Mesaj çevrimdışı olarak kaydedildi. Bağlantı sağlandığında gönderilecektir.'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      // Send to backend
      final response = await ApiService.post(
        '/rezio/webhook',
        body: {
          'message': text,
          'userId': appState.userId ?? 'anonymous',
          'timestamp': DateTime.now().toIso8601String(),
        },
      );

      final assistantText = response['response'] ?? 'Yanıt alınamadı.';
      final assistantMessage = Message(
        id: const Uuid().v4(),
        role: 'assistant',
        text: assistantText,
        timestamp: DateTime.now(),
        action: response['action'] as Map<String, dynamic>?,
        data: response['data'] as Map<String, dynamic>?,
      );
      await appState.addMessage(assistantMessage);
      _scrollToBottom();
    } on ApiException catch (e) {
      if (mounted) {
        ErrorDialog.show(
          context,
          title: 'Hata',
          message: e.message,
          onRetry: () => _sendMessage(text),
        );
      }
    } catch (e) {
      if (mounted) {
        ErrorDialog.show(
          context,
          title: 'Beklenmeyen Hata',
          message: '$e',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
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
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, _) {
        return Column(
          children: [
            AppBar(
              title: const Text('REZIO Sohbet'),
              backgroundColor: const Color(0xFF0a7ea4),
              elevation: 0,
            ),
            Expanded(
              child: appState.messages.isEmpty
                  ? const Center(
                child: Text(
                  'Henüz mesaj yok',
                  style: TextStyle(color: Colors.grey),
                ),
              )
                  : ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: appState.messages.length,
                itemBuilder: (context, index) {
                  final message = appState.messages[index];
                  return _buildMessageBubble(message);
                },
              ),
            ),
            if (appState.errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                color: Colors.red[700],
                child: Row(
                  children: [
                    const Icon(Icons.error, color: Colors.white),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        appState.errorMessage!,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => appState.clearError(),
                    ),
                  ],
                ),
              ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1e2022),
                border: Border(
                  top: BorderSide(color: Colors.grey[800]!),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        hintText: 'Mesaj yazın...',
                        hintStyle: const TextStyle(color: Colors.grey),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: const Color(0xFF151718),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      style: const TextStyle(color: Colors.white),
                      enabled: !_isLoading,
                    ),
                  ),
                  const SizedBox(width: 12),
                  FloatingActionButton(
                    onPressed: _isLoading
                        ? null
                        : () => _sendMessage(_messageController.text),
                    backgroundColor: const Color(0xFF0a7ea4),
                    disabledElevation: 0,
                    child: _isLoading
                        ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    )
                        : const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMessageBubble(Message message) {
    final isUser = message.role == 'user';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFF0a7ea4) : const Color(0xFF1e2022),
          borderRadius: BorderRadius.circular(16),
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Column(
          crossAxisAlignment:
          isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: const TextStyle(color: Colors.white),
            ),
            if (message.action != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Action: ${message.action!['type']}'),
                        backgroundColor: const Color(0xFF0a7ea4),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.2),
                  ),
                  child: Text(message.action!['label'] ?? 'İşlem'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ==================================================
// ADMIN PANEL
// ==================================================
class AdminPanel extends StatefulWidget {
  const AdminPanel({Key? key}) : super(key: key);

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppBar(
          title: const Text('Admin Panel'),
          backgroundColor: const Color(0xFF0a7ea4),
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Hizmetler'),
              Tab(text: 'Rezervasyonlar'),
              Tab(text: 'Ayarlar'),
              Tab(text: 'Profil'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              const ServicesTab(),
              const ReservationsTab(),
              const SettingsTab(),
              const ProfileScreen(),
            ],
          ),
        ),
      ],
    );
  }
}

// ==================================================
// SERVICES TAB
// ==================================================
class ServicesTab extends StatelessWidget {
  const ServicesTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, _) {
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: appState.services.length,
          itemBuilder: (context, index) {
            final service = appState.services[index];
            return Card(
              color: const Color(0xFF1e2022),
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                title: Text(
                  service.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  '₺${service.price} • ${service.duration} dk',
                  style: const TextStyle(color: Colors.grey),
                ),
                trailing: const Icon(Icons.arrow_forward, color: Color(0xFF0a7ea4)),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ServiceDetailScreen(service: service),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

// ==================================================
// RESERVATIONS TAB
// ==================================================
class ReservationsTab extends StatelessWidget {
  const ReservationsTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, _) {
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: appState.reservations.length,
          itemBuilder: (context, index) {
            final reservation = appState.reservations[index];
            return Card(
              color: const Color(0xFF1e2022),
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                title: Text(
                  reservation.customer,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  '${reservation.service} • ${reservation.date}',
                  style: const TextStyle(color: Colors.grey),
                ),
                trailing: Chip(
                  label: Text(reservation.status),
                  backgroundColor: _getStatusColor(reservation.status),
                ),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          ReservationDetailScreen(reservation: reservation),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Confirmed':
        return Colors.green;
      case 'Pending':
        return Colors.orange;
      case 'Cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

// ==================================================
// SETTINGS TAB
// ==================================================
class SettingsTab extends StatelessWidget {
  const SettingsTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionTitle('Genel Ayarlar'),
        SettingsTile(
          title: 'Bildirimler',
          icon: Icons.notifications,
          onTap: () {},
        ),
        SettingsTile(
          title: 'Dil',
          icon: Icons.language,
          onTap: () {},
        ),
        SettingsTile(
          title: 'Tema',
          icon: Icons.palette,
          onTap: () {},
        ),
        const SizedBox(height: 24),
        const SectionTitle('Entegrasyonlar'),
        SettingsTile(
          title: 'WhatsApp',
          icon: Icons.chat,
          onTap: () {},
        ),
        SettingsTile(
          title: 'Google Takvim',
          icon: Icons.calendar_today,
          onTap: () {},
        ),
        SettingsTile(
          title: 'ChatGPT',
          icon: Icons.smart_toy,
          onTap: () {},
        ),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;

  const SectionTitle(this.title, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF0a7ea4),
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class SettingsTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const SettingsTile({
    Key? key,
    required this.title,
    required this.icon,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF1e2022),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF0a7ea4)),
        title: Text(
          title,
          style: const TextStyle(color: Colors.white),
        ),
        trailing: const Icon(Icons.arrow_forward, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}
