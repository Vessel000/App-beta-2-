import '../model/repositories/moderator_repository.dart';
import '../model/review.dart';

// Guarda quem está usando o app agora e o que essa pessoa pode fazer.
// Não existe login de verdade: o usuário comum só escolhe um nome, e o
// moderador entra com o login/senha do arquivo moderators.json.
class ProfileController {
  final ModeratorRepository _moderators = ModeratorRepository();

  String? name; // null = ninguém entrou ainda
  bool isModerator = false;

  bool get isSignedIn => name != null;

  // Entra como usuário comum.
  // Devolve a mensagem de erro, ou null se deu certo.
  Future<String?> signIn(String typedName) async {
    final cleanName = typedName.trim(); // trim() tira espaços das pontas
    if (cleanName.isEmpty) return 'Digite um nome para entrar.';

    if (await _moderators.isReservedName(cleanName)) {
      return 'Esse nome é reservado. Escolha outro.';
    }

    name = cleanName;
    isModerator = false;
    return null;
  }

  // Entra como moderador. Devolve a mensagem de erro, ou null se deu certo.
  Future<String?> signInAsModerator(String login, String password) async {
    final cleanLogin = login.trim();

    final ok = await _moderators.checkLogin(cleanLogin, password);
    if (!ok) return 'Login ou senha incorretos.';

    name = cleanLogin; // o moderador aparece com o próprio login como nome
    isModerator = true;
    return null;
  }

  // Sai do perfil atual (o app volta para a tela de escolher o nome).
  void signOut() {
    name = null;
    isModerator = false;
  }

  // Só o autor pode EDITAR uma avaliação (nem o moderador edita as dos outros).
  bool canEdit(Review review) {
    return isSignedIn && review.author == name;
  }

  // O autor pode REMOVER a própria avaliação e o moderador pode remover qualquer uma.
  bool canDelete(Review review) {
    return canEdit(review) || isModerator;
  }
}
