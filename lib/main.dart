import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ironkey/app_theme.dart';
import 'package:ironkey/models/password_complexity.dart';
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

  bool isEditable =
      false; // Variável para controlar se a opção de "editar senha" está habilitada

  bool includeUpperCase = true;
  bool includeLowerCase = true;
  bool includeNumbers = false;
  bool includeSymbols = false;

  int passwordLenght = 12;

  PasswordComplexity selectedComplexity = PasswordComplexity.medium;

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
        generator = StandardPasswordGenerator(
          includeLowercase: isEditable ? includeLowerCase : true,
          includeUppercase: isEditable ? includeUpperCase : true,
          includeNumbers: isEditable ? includeNumbers : true,
          includeSymbols: isEditable ? includeSymbols : true,
        );
        break;
    }

    setState(() {
      _passwordController.text = generator.generate(passwordLenght);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme
        .colorScheme; // Essas duas linhas definem que o colorScheme será baseado no tema que está sendo utilizado pelo usuário

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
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

                      Divider(
                        color: colorScheme.outline,
                      ), // O Divider é um divisor - uma linha divisora

                      Row(
                        children: [
                          Icon(isEditable ? Icons.lock_open : Icons.lock),
                          SizedBox(width: 8),
                          Expanded(child: Text("Permitir editar a senha?")),
                          Switch(
                            value: isEditable,
                            onChanged: (value) {
                              setState(() {
                                isEditable = value;
                              });
                            },
                          ),
                        ],
                      ),

                      Divider(color: colorScheme.outline),
                      const SizedBox(height: 20),

                      const SizedBox(height: 20),

                      //Dropdown
                      DropdownButtonFormField<PasswordComplexity>(
                        value: selectedComplexity,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Complexidade da senha',
                          border: OutlineInputBorder(),
                        ),
                        items: PasswordComplexity.values.map((complexity) {
                          return DropdownMenuItem(
                            value: complexity,
                            child: Text(complexity.title),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedComplexity = value!;
                            passwordLenght = selectedComplexity.length;
                          });
                        },
                      ),

                      if (isEditable) ...[
                        // Para que o if consiga executar diversas condições
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text("Tamanho da senha $passwordLenght"),
                        ),

                        Slider(
                          value: passwordLenght.toDouble(),
                          min: 4,
                          max: 12,
                          onChanged: (value) {
                            setState(() {
                              passwordLenght = value.toInt();
                            });
                            generatePassword();
                          },
                        ), // O slider NÃO ACEITA DOUBLE

                        if (passwordSelectedType == PasswordType.standard) ...[
                          // Checkboxes
                          Row(
                            children: [
                              Expanded(
                                child: CheckboxListTile(
                                  value: includeUpperCase,
                                  onChanged: (value) {
                                    setState(() {
                                      //includeUpperCase = value!;
                                      includeUpperCase =
                                          value ??
                                          false; // "Pega o value, caso esteja null, declare como false"
                                    });
                                  },
                                  title: Text("Maiúsculas"),
                                  controlAffinity: ListTileControlAffinity
                                      .leading, // Para colocar o texto antes da checkbox
                                ),
                              ),
                              Expanded(
                                child: CheckboxListTile(
                                  value: includeLowerCase,
                                  onChanged: (value) {
                                    setState(() {
                                      //includeLowerCase = value!;
                                      includeLowerCase =
                                          value ??
                                          false; // "Pega o value, caso esteja null, declare como false"
                                    });
                                  },
                                  title: Text("Minúsculas"),
                                  controlAffinity: ListTileControlAffinity
                                      .leading, // Para colocar o texto antes da checkbox
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: CheckboxListTile(
                                  value: includeNumbers,
                                  onChanged: (value) {
                                    setState(() {
                                      //includeNumbers = value!;
                                      includeNumbers =
                                          value ??
                                          false; // "Pega o value, caso esteja null, declare como false"
                                    });
                                  },
                                  title: Text("Números"),
                                  controlAffinity: ListTileControlAffinity
                                      .leading, // Para colocar o texto antes da checkbox
                                ),
                              ),
                              Expanded(
                                child: CheckboxListTile(
                                  value: includeSymbols,
                                  onChanged: (value) {
                                    setState(() {
                                      //includeNumbers = value!;
                                      includeSymbols =
                                          value ??
                                          false; // "Pega o value, caso esteja null, declare como false"
                                    });
                                  },
                                  title: Text("Simbolos"),
                                  controlAffinity: ListTileControlAffinity
                                      .leading, // Para colocar o texto antes da checkbox
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ],
                  ),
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
