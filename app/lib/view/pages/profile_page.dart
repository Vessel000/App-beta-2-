import 'package:flutter/material.dart';

import '../../controller/profile_controller.dart';
import '../theme/app_theme.dart';

/// Aba "Perfil": só um nome, sem login. "Sair" volta para a tela de nome.
class ProfilePage extends StatefulWidget {
  const ProfilePage({required this.profile, super.key});

  final ProfileController profile;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    widget.profile.signIn(_controller.text);
    _controller.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.profile,
      builder: (context, _) {
        final name = widget.profile.name;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            const Text(
              'Perfil',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 24),
            if (name == null) ..._signedOut() else ..._signedIn(name),
          ],
        );
      },
    );
  }

  List<Widget> _signedOut() => [
        const Text(
          'Como podemos te chamar?',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Sem login: o nome fica salvo só enquanto o app está aberto.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _controller,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.words,
          maxLength: 30,
          onSubmitted: (_) => _save(),
          decoration: const InputDecoration(
            hintText: 'Seu nome',
            counterText: '',
            prefixIcon:
                Icon(Icons.person_outline, color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: _save, child: const Text('Salvar e entrar')),
      ];

  List<Widget> _signedIn(String name) => [
        Center(
          child: CircleAvatar(
            radius: 42,
            backgroundColor: AppColors.surfaceAlt,
            child: Text(
              name.characters.first.toUpperCase(),
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 34,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 4),
        const Center(
          child: Text(
            'Você pode avaliar filmes, editar e remover suas avaliações.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ),
        const SizedBox(height: 28),
        OutlinedButton.icon(
          onPressed: widget.profile.signOut,
          icon: const Icon(Icons.logout),
          label: const Text('Sair'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.border),
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ];
}
