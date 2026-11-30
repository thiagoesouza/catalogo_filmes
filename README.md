# Catálogo de Filmes

Aplicativo desenvolvido em Flutter para gerenciamento de um catálogo pessoal de filmes, estruturado na arquitetura MVVM com sincronização em nuvem, suporte offline e integração com API externa.

O projeto permite autenticar usuários, cadastrar filmes manualmente ou importá-los de uma busca online, anexar fotos pela câmera ou galeria, visualizar a coleção, consultar detalhes, editar dados e excluir itens do catálogo.

## Funcionalidades

- Autenticação de usuários (cadastro, login, logout e sessão persistente) com Firebase Auth.
- Persistência em nuvem por usuário no Cloud Firestore.
- Modo offline com cache local automático e indicador visual quando dados em cache estão sendo exibidos.
- Busca de filmes em serviço web externo (API) com importação direta para o catálogo.
- Tratamento explícito dos estados da interface (carregamento, sucesso, estado vazio e erro com opção de nova tentativa).
- Exibição do estado vazio quando não existem filmes cadastrados.
- Cadastro de novos filmes com validação dos campos do formulário.
- Uso de câmera e galeria para anexar foto da capa ou ingresso, com gerenciamento de permissões, alternativa em caso de negação e aviso de privacidade local.
- Listagem dos filmes cadastrados.
- Visualização dos detalhes de cada filme.
- Edição de filmes preservando sua identificação.
- Exclusão de filmes com confirmação.
- Indicação se o filme foi assistido ou não.
- Interface adaptável às orientações vertical e horizontal.
- Recursos de acessibilidade e semântica.

## Tecnologias utilizadas

- Flutter
- Dart
- Material Design 3
- Provider (gerenciamento de estado e MVVM)
- Firebase Core, Firebase Auth e Cloud Firestore
- HTTP (consumo de API REST)
- SharedPreferences (cache local)
- Image Picker e Permission Handler (câmera, galeria e permissões)
- Flutter Test e Integration Test (testes unitários, de widget e de integração)

## Estrutura do projeto

O código principal está organizado nas seguintes pastas:

- `models`: modelo de dados (`Filme`) e métodos de serialização.
- `services`: integração com Firebase Auth, Cloud Firestore, API externa, cache local e câmera/permissões.
- `repositories`: orquestração entre dados remotos, API e fallback de cache local.
- `viewmodels`: gerenciamento de estado e regras de apresentação (`AuthViewModel` e `FilmeViewModel`).
- `screens`: telas de login, catálogo, busca online, formulário e detalhes.
- `widgets`: componentes reutilizáveis da interface (`BannerOffline` e `EstadoVazio`).
- `theme`: configuração visual do aplicativo.
- `test`: testes unitários e testes de widget.
- `integration_test`: testes de integração ponta a ponta.

## Como executar

É necessário possuir o Flutter instalado, um dispositivo ou emulador Android disponível e o arquivo `android/app/google-services.json` vinculado a um projeto Firebase com Authentication (e-mail/senha) e Cloud Firestore ativados.

Clone o repositório e acesse a pasta do projeto.

Instale as dependências:

```bash
flutter pub get
```

Execute o aplicativo:

```bash
flutter run
```

## Testes automatizados

Para rodar os testes unitários e de widget:

```bash
flutter test
```

Para rodar os testes de integração (com um emulador ou dispositivo Android conectado):

```bash
flutter test integration_test/app_test.dart
```

## Build de release (Android)

Os arquivos sensíveis de assinatura (`android/key.properties` e `*.jks`) não são versionados no repositório. Com a keystore configurada localmente em `android/app/upload-keystore.jks`, gere os pacotes assinados com:

```bash
flutter build apk --release
flutter build appbundle --release
```

Os artefatos finais são gerados em:

- `build/app/outputs/flutter-apk/app-release.apk`
- `build/app/outputs/bundle/release/app-release.aab`