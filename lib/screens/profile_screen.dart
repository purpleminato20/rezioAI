import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../providers/app_state.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  bool _isSigningIn = false;

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isSigningIn = true);
    try {
      final account = await _googleSignIn.signIn();
      if (account != null && mounted) {
        final appState = context.read<AppState>();
        await appState.setUser(account.id, account.email);
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hoşgeldiniz, ${account.displayName}!'),
            backgroundColor: const Color(0xFF0a7ea4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Giriş hatası: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSigningIn = false);
      }
    }
  }

  Future<void> _handleGoogleSignOut() async {
    try {
      await _googleSignIn.signOut();
      if (mounted) {
        final appState = context.read<AppState>();
        await appState.clearAllData();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Çıkış yapıldı'),
            backgroundColor: Color(0xFF0a7ea4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Çıkış hatası: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: const Color(0xFF0a7ea4),
      ),
      body: Consumer<AppState>(
        builder: (context, appState, _) {
          final isLoggedIn = appState.userId != null;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // User Info Card
                Card(
                  color: const Color(0xFF1e2022),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Hesap Bilgileri',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (isLoggedIn) ...[
                          ListTile(
                            leading: const Icon(Icons.email, color: Color(0xFF0a7ea4)),
                            title: const Text(
                              'E-posta',
                              style: TextStyle(color: Colors.grey),
                            ),
                            subtitle: Text(
                              appState.userEmail ?? 'Bilinmiyor',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _isSigningIn ? null : _handleGoogleSignOut,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              disabledBackgroundColor: Colors.grey,
                              minimumSize: const Size(double.infinity, 48),
                            ),
                            child: _isSigningIn
                                ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                                : const Text('Çıkış Yap'),
                          ),
                        ] else ...[
                          const Text(
                            'Hesabınıza giriş yaparak tüm özellikleri kullanın.',
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _isSigningIn ? null : _handleGoogleSignIn,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0a7ea4),
                              disabledBackgroundColor: Colors.grey,
                              minimumSize: const Size(double.infinity, 48),
                            ),
                            child: _isSigningIn
                                ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                                : const Text('Google ile Giriş Yap'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Settings Card
                Card(
                  color: const Color(0xFF1e2022),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Ayarlar',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ListTile(
                          leading: const Icon(Icons.notifications, color: Color(0xFF0a7ea4)),
                          title: const Text(
                            'Bildirimler',
                            style: TextStyle(color: Colors.white),
                          ),
                          trailing: Switch(
                            value: true,
                            onChanged: (value) {},
                            activeColor: const Color(0xFF0a7ea4),
                          ),
                        ),
                        ListTile(
                          leading: const Icon(Icons.dark_mode, color: Color(0xFF0a7ea4)),
                          title: const Text(
                            'Koyu Tema',
                            style: TextStyle(color: Colors.white),
                          ),
                          trailing: Switch(
                            value: true,
                            onChanged: (value) {},
                            activeColor: const Color(0xFF0a7ea4),
                          ),
                        ),
                        ListTile(
                          leading: const Icon(Icons.language, color: Color(0xFF0a7ea4)),
                          title: const Text(
                            'Dil',
                            style: TextStyle(color: Colors.white),
                          ),
                          subtitle: const Text(
                            'Türkçe',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
