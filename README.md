# Catálogo de Filmes

Aplicativo desenvolvido em Flutter para gerenciamento de um catálogo pessoal de filmes.

O projeto permite cadastrar filmes, visualizar a coleção, consultar os detalhes de um filme, editar seus dados e excluir itens do catálogo.

## Funcionalidades

- Exibição do estado vazio quando não existem filmes cadastrados.
- Cadastro de novos filmes.
- Validação dos campos do formulário.
- Listagem dos filmes cadastrados.
- Visualização dos detalhes de cada filme.
- Edição de filmes preservando sua identificação.
- Exclusão de filmes com confirmação.
- Indicação se o filme foi assistido ou não.
- Interface adaptável às orientações vertical e horizontal.
- Recursos básicos de acessibilidade e semântica.

## Tecnologias utilizadas

- Flutter
- Dart
- Material Design 3

## Estrutura do projeto

O código principal está organizado nas seguintes pastas:

- `models`: modelo de dados utilizado pelo aplicativo.
- `screens`: telas do catálogo, formulário e detalhes.
- `widgets`: componentes reutilizáveis da interface.
- `theme`: configuração visual do aplicativo.
- `test`: testes automatizados do projeto.

## Como executar

É necessário possuir o Flutter instalado e um dispositivo ou emulador disponível.

Clone o repositório e acesse a pasta do projeto.

Instale as dependências:

```bash
flutter pub get