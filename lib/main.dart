import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ironkey/app_theme.dart';
import 'package:ironkey/password_generator.dart';
import 'package:ironkey/pin_password_generator.dart';
import 'package:ironkey/standard_password_generator.dart';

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

  PasswordType passwordSelectedType =
      PasswordType.pin; // Variável que representa o tipo de senha escolhido

  bool isEditable = false; // Variável para controlar se a opção de "editar senha" está habilitada

  bool isTheme = false;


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
    late final PasswordGenerator
    generator; // O late define que eu posso iniciar a variável posteriormente

    switch (passwordSelectedType) {
      case PasswordType.pin:
        generator = PinPasswordGenerator();
        break;
      case PasswordType.standard:
        generator = StandardPasswordGenerator();
        break;
    }

    setState(() {
      _passwordController.text = generator.generate(12);
    });
  }

  @override
  Widget build(BuildContext context) {

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme; // Essas duas linhas definem que o colorScheme será baseado no tema que está sendo utilizado pelo usuário
    final customTheme;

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
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 24,
                      ),
                    ),
                    SizedBox(height: 16),
                    TextField(
                      enabled: isEditable,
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

                    Align(
                      // O Align é um Widget que utilizamos para alinhar somente o texto à esquerda (e o resto centralizado)
                      alignment: Alignment.centerLeft,
                      child: Text("Tipo de senha"),
                    ),

                    Row(
                      children: [
                        Expanded(
                          child: RadioListTile(
                            // É um botão que podemos selecionar, porém, ao invés de somente no ícone do botão, toda a área dele será clicável
                            value: PasswordType.pin,
                            groupValue:
                                passwordSelectedType, // É quem controla qual botão estará selecionado, toda vez que eu chamo o setState mais abaixo, irá definir qual botão está selecionado
                            title: Text("PIN"),
                            onChanged: (value) {
                              setState(() {
                                passwordSelectedType = value!;
                              });
                            },
                          ),
                        ),
                        Expanded(
                          child: RadioListTile(
                            value: PasswordType.standard,
                            groupValue: passwordSelectedType,
                            title: Text("SENHA PADRÃO"),
                            onChanged: (value) {
                              setState(() {
                                passwordSelectedType = value!;
                              });
                            },
                          ),
                        ),
                      ],
                    ),

                    Divider(color: colorScheme.outline), // O Divider é um divisor - uma linha divisora

                    Row(
                      children: [
                        Icon(isEditable ? Icons.lock_open : Icons.lock),
                        SizedBox(width: 8),
                        Expanded(child: Text("Permitir editar a senha?")),
                        Switch(value: isEditable, onChanged: (value) {
                          setState(() {
                            isEditable = value;
                          });
                        })
                      ],
                    ),

                    Divider(color: colorScheme.outline),
                    const SizedBox(height: 20),

                    if (isEditable) 
                      Text("Senha Customizada")

                  ],
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    generatePassword();
                  },
                  child: Text("Gerar senha"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Tipos de senha que iremos trabalhar
enum PasswordType { pin, standard }
