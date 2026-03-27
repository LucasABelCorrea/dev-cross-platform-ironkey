import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ironkey/app_theme.dart';

void main() {
  runApp(IronKeyApp());
}

class IronKeyApp extends StatelessWidget {
  const IronKeyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "IronKey",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme, // Tema default: Light
      darkTheme: AppTheme
          .darkTheme, // Tema dark vai ser o que definimos na classe AppTheme
      themeMode: ThemeMode.system, // Começa com o tema estabelecido no sistema
      home: IronKeyScreen(),
    );
  }
}

class IronKeyScreen extends StatefulWidget {
  const IronKeyScreen({super.key});

  @override
  State<IronKeyScreen> createState() => _IronKeyScreenState();
}

class _IronKeyScreenState extends State<IronKeyScreen> {
  final TextEditingController _passwordController =
      TextEditingController(); // Cada TextField precisa de um Controller para armazenar os valores inseridos

  @override
  void initState() {
    // É a inicialização dos estados, será o primeiro método a ser executado (o estado inicial)
    super.initState();
    _passwordController.addListener(() {
      // A cada mudança que tiver no Controller de senha, irá executar um setState, ou seja, será constantemente atualizado
      setState(() {});
    });
  }

  @override
  void dispose() {
    // Depois dos estados fazerem tudo que precisam fazer, o dispose libera cada função, encerrando um processo. -> IMPORTANTE FAZER
    super.dispose();
    _passwordController
        .dispose(); // Quando, por exemplo, mudarmos de tela, o dispose irá encerrar essa caixa de texto
  }

  void copyPassword(String password) {
    Clipboard.setData(
      ClipboardData(text: password),
    ); // Serve para jogar na área de transferência do dispositivo do usário - "copiar a senha"
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Senha copiada!')),
    ); // Mensagem que aparece no canto inferior da tela
  }

  void generatePassword() {
    const upper = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
    const lower = "abcdefghijklmnopqrstuvwxyz";
    const numbers = "0123456789";
    const symbols = "!@#\$%&*";
    final chars = upper + lower + numbers + symbols;
    final random = Random();
    setState(() {
      _passwordController.text = List.generate( // Estou pedindo para gerar uma lista de 
        12, // 12 caracteres
        (_) => chars[random.nextInt(chars.length)], // A cada posição que o List.generate passa, ele gera um índice, se eu não for usar esse índice para nada, posso utilizar o _
        // Para cada índice da minha lista de 12 caracteres, é atribuído um caractere aleatório contido no chars
      ).join();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Column(
                  children: [
                    ClipOval(
                      // Para deixar a imagem arredondada
                      child: SizedBox(
                        width: 150,
                        height: 150,
                        child: Image.asset(
                          "assets/images/iron_logo.jpg",
                          fit: BoxFit.cover,
                        ),
                      ), // Para preencher todo o circulo do ClipOval
                    ),
                    SizedBox(height: 16),
                    Text(
                      "Sua senha segura",
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow
                          .ellipsis, // Caso dê algum overflow, ele será tratado com reticências
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 24),
                    ),
                    SizedBox(height: 16),
                    TextField(
                      controller: _passwordController,
                      maxLength: 12,
                      decoration: InputDecoration(
                        labelText: "Password",
                        border: OutlineInputBorder(),
                        prefix: Icon(Icons.lock),
                        suffix: _passwordController.text.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  copyPassword(_passwordController.text);
                                },
                                icon: Icon(Icons.copy),
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(onPressed: () {
                  generatePassword();
                }, child: Text("Gerar senha")),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
