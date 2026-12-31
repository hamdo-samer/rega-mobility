part of '../main.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingShell(message: 'Initializing admin console...');
        }
        final user = snapshot.data;
        if (user == null) {
          return const LoginPage();
        }
        return AdminGuard(uid: user.uid, email: user.email ?? '');
      },
    );
  }
}

class AdminGuard extends StatelessWidget {
  const AdminGuard({super.key, required this.uid, required this.email});

  final String uid;
  final String email;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AdminAccess>(
      future: const AdminAccessService().loadAccess(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingShell(message: 'Checking admin access...');
        }
        final access = snapshot.data ?? const AdminAccess.denied();
        if (!access.enabled) {
          return AccessDeniedPage(email: email, detail: access.error);
        }
        return AdminHome(adminEmail: email, accessWarning: access.error);
      },
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool loading = false;
  String? error;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> signIn() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
    } on FirebaseAuthException catch (e) {
      setState(() {
        error =
            e.message ??
            adminText(adminLocaleNotifier.value, 'Unable to sign in.');
      });
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localeCode = AdminLocaleScope.localeOf(context);
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.admin_panel_settings,
                    size: 54,
                    color: Color(0xFFC8A24A),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: localeCode,
                        dropdownColor: const Color(0xFF151515),
                        items: const [
                          DropdownMenuItem(value: 'en', child: Text('EN')),
                          DropdownMenuItem(value: 'ar', child: Text('AR')),
                          DropdownMenuItem(value: 'tr', child: Text('TR')),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            adminLocaleNotifier.value = value;
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    adminT(context, 'REGA Admin'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    adminT(
                      context,
                      'Sign in with an authorized admin account.',
                    ),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: adminT(context, 'Email'),
                      prefixIcon: const Icon(Icons.email_outlined),
                    ),
                    onSubmitted: (_) => signIn(),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: adminT(context, 'Password'),
                      prefixIcon: const Icon(Icons.lock_outline),
                    ),
                    onSubmitted: (_) => signIn(),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 12),
                    Text(error!, style: const TextStyle(color: Colors.red)),
                  ],
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: loading ? null : signIn,
                    icon: loading
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.login),
                    label: Text(adminT(context, 'Sign In')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AccessDeniedPage extends StatelessWidget {
  const AccessDeniedPage({super.key, required this.email, this.detail});

  final String email;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final detailText = detail == null || detail!.isEmpty ? '' : '\n\n$detail';
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_person, size: 54, color: Colors.orange),
                  const SizedBox(height: 16),
                  Text(
                    adminT(context, 'Access not enabled'),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 12),
                  SelectableText(
                    adminT(
                          context,
                          'accessDeniedMessage',
                          args: {'email': email},
                        ) +
                        detailText,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: () => FirebaseAuth.instance.signOut(),
                    icon: const Icon(Icons.logout),
                    label: Text(adminT(context, 'Sign Out')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
