import 'package:app_pcp/features/auth/login_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:app_pcp/features/auth/module_selection.dart';

void main() => runApp(const SheftGridApp());

final _messengerKey = GlobalKey<ScaffoldMessengerState>();

class SheftGridApp extends StatelessWidget {
  const SheftGridApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SheftGrid',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messengerKey,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: SheftColors.primary,
        scaffoldBackgroundColor: SheftColors.background,
      ),
home: Builder(
        builder: (context) {
          return LoginScreen(
            onLogin: (email, password) async {
              // Troque este trecho pela autenticação real.
              await Future<void>.delayed(const Duration(seconds: 1));
              
              // Verificação de segurança padrão do Dart após chamadas assíncronas
              if (!context.mounted) return;

              // Navegação substituindo a tela de login na pilha
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => ModuleSelectionScreen(userName: 'Puxar do Banco', onModuleSelected: (SheftModule value) {  },), // Coloque sua tela aqui
                ),
              );
            },
            onForgotPassword: () {
              _messengerKey.currentState?.showSnackBar(
                const SnackBar(content: Text('Abrir tela de recuperação de senha')),
              );
            },
          );
        }
      ),
    );
  }
}