import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core.dart';
import '../ui.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginState();
}

class _LoginState extends ConsumerState<LoginScreen> {
  final nom = TextEditingController(), email = TextEditingController(), pwd = TextEditingController();
  bool inscription = false, busy = false;
  String? erreur;

  Future<void> submit() async {
    final adresse = email.text.trim();
    if (inscription && nom.text.trim().isEmpty) {
      setState(() => erreur = 'Indiquez votre nom pour créer le compte.');
      return;
    }
    if (!adresse.contains('@') || !adresse.contains('.')) {
      setState(() => erreur = 'Saisissez une adresse email valide.');
      return;
    }
    if (pwd.text.length < 6) {
      setState(() => erreur = 'Le mot de passe doit contenir au moins 6 caractères.');
      return;
    }
    setState(() { busy = true; erreur = null; });
    try {
      final a = ref.read(authProvider.notifier);
      if (inscription) {
        await a.register(nom.text.trim(), adresse, pwd.text);
      } else {
        await a.login(adresse, pwd.text);
      }
    } catch (e) {
      if (mounted) setState(() => erreur = errMsg(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    nom.dispose();
    email.dispose();
    pwd.dispose();
    super.dispose();
  }

  Future<void> oublie() async {
    final r1 = await showForm(context, 'Mot de passe oublié', [F('email', 'Votre email', init: email.text)]);
    if (r1 == null || r1['email'] == null) return;
    final adresse = '${r1['email']}';
    try {
      await ref.read(authProvider.notifier).demanderCode(adresse);
    } catch (e) {
      if (mounted) setState(() => erreur = errMsg(e));
      return;
    }
    if (!mounted) return;
    final r2 = await showForm(context, 'Code reçu par email', [
      const F('code', 'Code à 6 chiffres'),
      const F('nouveau', 'Nouveau mot de passe (6 caractères minimum)', obscure: true),
    ]);
    if (r2 == null) return;
    try {
      await ref.read(authProvider.notifier).reinitialiser(adresse, '${r2['code']}', '${r2['nouveau']}');
      if (mounted) {
        setState(() {
          email.text = adresse;
          erreur = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mot de passe modifié : connectez-vous')));
      }
    } catch (e) {
      if (mounted) setState(() => erreur = errMsg(e));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        CircleAvatar(radius: 30, backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                          child: Icon(Icons.pets, size: 30, color: Theme.of(context).colorScheme.primary)),
                        const SizedBox(height: 12),
                        const Text('Ferme des Lapins', textAlign: TextAlign.center, style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text(inscription ? 'Créez votre espace d’élevage' : 'Connectez-vous à votre élevage', textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                        const SizedBox(height: 24),
                        AutofillGroup(child: Column(children: [
                          if (inscription) ...[
                            TextField(controller: nom, textCapitalization: TextCapitalization.words, textInputAction: TextInputAction.next, autofillHints: const [AutofillHints.name], decoration: const InputDecoration(labelText: 'Votre nom', prefixIcon: Icon(Icons.person_outline))),
                            const SizedBox(height: 12),
                          ],
                          TextField(controller: email, keyboardType: TextInputType.emailAddress, textInputAction: TextInputAction.next, autofillHints: const [AutofillHints.username, AutofillHints.email], decoration: const InputDecoration(labelText: 'Adresse email', prefixIcon: Icon(Icons.email_outlined))),
                          const SizedBox(height: 12),
                          TextField(controller: pwd, obscureText: true, textInputAction: TextInputAction.done, autofillHints: const [AutofillHints.password], onSubmitted: (_) { if (!busy) submit(); }, decoration: const InputDecoration(labelText: 'Mot de passe', helperText: '6 caractères minimum', prefixIcon: Icon(Icons.lock_outline))),
                        ])),
                        if (erreur != null) Padding(padding: const EdgeInsets.only(top: 14), child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Theme.of(context).colorScheme.errorContainer, borderRadius: BorderRadius.circular(12)), child: Text(erreur!, style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer)))),
                        const SizedBox(height: 20),
                        FilledButton(onPressed: busy ? null : submit, child: Padding(padding: const EdgeInsets.all(6), child: busy ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Text(inscription ? 'Créer mon compte' : 'Se connecter'))),
                        TextButton(onPressed: busy ? null : () => setState(() { inscription = !inscription; erreur = null; }), child: Text(inscription ? 'J’ai déjà un compte' : 'Créer un compte')),
                        TextButton(onPressed: busy ? null : oublie, child: const Text('Mot de passe oublié ?')),
                      ]),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
}
