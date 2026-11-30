import 'package:flutter/material.dart';

import '../../controller/profile_controller.dart';
import '../theme/app_theme.dart';

// Aba "Perfil". Tem 3 situações:
//   1) ninguém entrou: formulário de nome (usuário comum);
//   2) ninguém entrou + "Entrar como moderador": formulário de login e senha;
//   3) alguém entrou: mostra o perfil e o botão Sair.
class ProfilePage extends StatefulWidget {
  const ProfilePage({required this.profile, super.key});

  final ProfileController profile;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _nameController = TextEditingController();
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _moderatorMode = false; // true = mostrando o formulário de moderador
  String? _error; // mensagem de erro (null = sem erro)

  // Libera os controllers quando a tela é destruída.
  @override
  void dispose() {
    _nameController.dispose();
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Botão "Salvar e entrar" (usuário comum).
  Future<void> _enterAsUser() async {
    final error = await widget.profile.signIn(_nameController.text);

    // Depois de um await a tela pode ter sido fechada: "mounted" confere.
    if (!mounted) return;

    // unfocus() fecha o teclado.
    FocusScope.of(context).unfocus();
    setState(() {
      _error = error;
      if (error == null) _nameController.clear();
    });
  }

  // Botão "Entrar como moderador" do formulário de moderador.
  Future<void> _enterAsModerator() async {
    final error = await widget.profile.signInAsModerator(
      _loginController.text,
      _passwordController.text,
    );
    if (!mounted) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _error = error;
      if (error == null) {
        _loginController.clear();
        _passwordController.clear();
        _moderatorMode = false;
      }
    });
  }

  // Botão "Sair": volta para o formulário de nome.
  void _signOut() {
    widget.profile.signOut();
    setState(() {
      _error = null;
      _moderatorMode = false;
    });
  }

  // Alterna entre o formulário de nome e o de moderador.
  void _showModeratorForm(bool show) {
    setState(() {
      _moderatorMode = show;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (widget.profile.isSignedIn) {
      body = _buildSignedIn();
    } else if (_moderatorMode) {
      body = _buildModeratorForm();
    } else {
      body = _buildUserForm();
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        const Text('Perfil', style: AppText.pageTitle),
        const SizedBox(height: 24),
        body,
      ],
    );
  }

  // Situação 1: formulário de nome.
  Widget _buildUserForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
          style: AppText.muted13,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _nameController,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.words, // maiúscula em cada palavra
          maxLength: 30,
          onSubmitted: (text) => _enterAsUser(), // tecla Enter também salva
          decoration: const InputDecoration(
            hintText: 'Seu nome',
            counterText: '', // esconde o contador "0/30"
            prefixIcon: Icon(Icons.person_outline, color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _enterAsUser,
          child: const Text('Salvar e entrar'),
        ),
        _buildError(),
        const SizedBox(height: 8),
        Center(
          child: TextButton(
            onPressed: () => _showModeratorForm(true),
            child: const Text('Entrar como moderador'),
          ),
        ),
      ],
    );
  }

  // Situação 2: login e senha do moderador.
  Widget _buildModeratorForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Acesso de moderador',
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Use o login e a senha de moderador cadastrados no app.',
          style: AppText.muted13,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _loginController,
          textInputAction: TextInputAction.next, // Enter vai para o próximo campo
          decoration: const InputDecoration(
            hintText: 'Login',
            prefixIcon: Icon(Icons.badge_outlined, color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _passwordController,
          obscureText: true, // esconde a senha com bolinhas
          textInputAction: TextInputAction.done,
          onSubmitted: (text) => _enterAsModerator(),
          decoration: const InputDecoration(
            hintText: 'Senha',
            prefixIcon: Icon(Icons.lock_outline, color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _enterAsModerator,
          child: const Text('Entrar como moderador'),
        ),
        _buildError(),
        const SizedBox(height: 8),
        Center(
          child: TextButton(
            onPressed: () => _showModeratorForm(false),
            child: const Text('Voltar'),
          ),
        ),
      ],
    );
  }

  // Situação 3: perfil de quem entrou.
  Widget _buildSignedIn() {
    final name = widget.profile.name ?? '';
    final isModerator = widget.profile.isModerator;

    // Inicial do nome dentro do círculo (name[0] pega a primeira letra).
    final initial = name.isEmpty ? '?' : name[0].toUpperCase();

    final children = <Widget>[
      Center(
        child: CircleAvatar(
          radius: 42,
          backgroundColor: AppColors.surfaceAlt,
          child: Text(
            initial,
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
    ];

    // Moderador ganha uma etiqueta e uma explicação diferente.
    if (isModerator) {
      children.add(const SizedBox(height: 4));
      children.add(Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.amberBg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.amberBorder),
          ),
          child: const Text(
            'MODERADOR',
            style: TextStyle(
              color: AppColors.amber,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
        ),
      ));
      children.add(const SizedBox(height: 8));
    }

    children.add(Center(
      child: Text(
        isModerator
            ? 'Você pode remover qualquer avaliação, mas só editar as suas.'
            : 'Você pode avaliar filmes, editar e remover suas avaliações.',
        textAlign: TextAlign.center,
        style: AppText.muted13,
      ),
    ));
    children.add(const SizedBox(height: 28));
    children.add(OutlinedButton.icon(
      onPressed: _signOut,
      icon: const Icon(Icons.logout),
      label: const Text('Sair'),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.border),
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ));

    return Column(children: children);
  }

  // Mensagem de erro em vermelho (não aparece se não houver erro).
  Widget _buildError() {
    final message = _error;
    if (message == null) return const SizedBox.shrink(); // widget "vazio"

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        message,
        style: const TextStyle(color: AppColors.red, fontSize: 13),
      ),
    );
  }
}
