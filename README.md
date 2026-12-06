# HTTP API Explorer — Requisições HTTP com Flutter

Aplicativo Flutter que consome duas APIs públicas reais, o **ViaCEP** e a **PokeAPI**, com foco em tratamento de erros de rede.

Projeto acadêmico: atividade da disciplina de **Desenvolvimento Mobile** do curso de Análise e Desenvolvimento de Sistemas.

## APIs utilizadas

| API | Endpoint | Uso no app |
| --- | --- | --- |
| [ViaCEP](https://viacep.com.br/) | `https://viacep.com.br/ws/<cep>/json/` | Busca o endereço a partir de um CEP |
| [PokeAPI](https://pokeapi.co/) | `https://pokeapi.co/api/v2/pokemon/<nome-ou-id>` | Consulta dados de um Pokémon por nome ou número |

## Telas e funcionalidades

O app tem uma tela principal com duas abas (`TabBar`).

### Aba 1 — Consulta de CEP (ViaCEP)

- Campo para o CEP, com validação de 8 dígitos numéricos.
- **Busca automática** assim que o oitavo dígito é digitado (sem repetir a busca do mesmo CEP), além do botão de busca manual.
- Preenche campos somente leitura com logradouro, bairro, cidade/UF e DDD.
- Confirma o preenchimento com uma `SnackBar`.
- Mensagem de erro quando o CEP é inválido ou não existe.

### Aba 2 — Pokédex Search (PokeAPI)

- Busca por nome ou número do Pokémon (ex.: `pikachu`, `25`).
- Mostra a arte oficial (ou o sprite padrão, se não houver), os tipos, a altura (m) e o peso (kg).
- Barras de progresso para os atributos base: HP, Ataque, Defesa, Ataque Especial, Defesa Especial e Velocidade.
- Gradiente de cores que muda conforme o tipo principal (grama, fogo, água, elétrico, psíquico e outros).
- Mensagem de erro quando o Pokémon não é encontrado.

## Erros tratados

Todo o tratamento fica em `lib/services/api_service.dart`, com uma hierarquia de exceções própria a partir de `NetworkException`.

| Exceção | Quando acontece |
| --- | --- |
| `NoInternetException` | `SocketException`: aparelho sem conexão |
| `RequestTimeoutException` | `TimeoutException`: resposta demorou mais de 10 segundos |
| `HttpException` (própria do app) | Status HTTP diferente de 200 (ex.: 500) |
| `AddressNotFoundException` | CEP com formato válido, mas o ViaCEP responde `{"erro": true}` |
| `PokemonNotFoundException` | PokeAPI responde 404 |
| `NetworkException` | CEP fora do formato, busca vazia ou erro inesperado |

Em todos os casos o carregamento é encerrado e a mensagem aparece num card de erro abaixo do campo de busca. O arquivo [relatorio_erros.md](./relatorio_erros.md) detalha cada erro: por que importa, o retorno visual, um cenário real e o que aconteceria sem o tratamento.

## Conceitos de Flutter praticados

- **Requisições HTTP** com o pacote `http` e `timeout` de 10 segundos.
- **Modelos com `fromJson`/`toJson`** (`AddressModel` e `PokemonModel`), incluindo leitura de JSON aninhado (sprites, tipos e atributos) e conversão de unidades.
- **Tratamento de exceções** com `try`/`on`/`catch` e exceções personalizadas.
- **Estado local** com `StatefulWidget` e `setState` (carregando, erro e resultado).
- **Formulários:** `Form`, `GlobalKey<FormState>`, validação e `TextEditingController` com listener para a busca automática.
- **Abas** com `TabController` e `SingleTickerProviderStateMixin`.
- **Tema escuro personalizado** centralizado em `lib/theme/theme.dart`.
- **Permissão de internet** declarada no `AndroidManifest.xml`.

## Estrutura do projeto

```
lib/
├── main.dart                    # Ponto de entrada do app
├── models/
│   ├── address_model.dart       # Modelo de endereço (ViaCEP)
│   └── pokemon_model.dart       # Modelo de Pokémon (PokeAPI)
├── services/
│   └── api_service.dart         # Requisições HTTP e exceções
├── screens/
│   ├── home_page.dart           # Tela principal com abas
│   ├── cep_tab.dart             # Aba de consulta de CEP
│   └── pokemon_tab.dart         # Aba de consulta de Pokémon
└── theme/
    └── theme.dart               # Tema escuro personalizado
```

## Como rodar

Pré-requisitos: [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado e um emulador ou aparelho conectado.

```bash
git clone https://github.com/JhonathannHenrique/RequisicoesHTTP.git
cd RequisicoesHTTP
flutter pub get
flutter run
```

## Dependências

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  http: ^1.6.0
```

---

**Autor:** Jhonathan Henrique · [jhonathanhenrique.com.br](https://jhonathanhenrique.com.br) · [LinkedIn](https://www.linkedin.com/in/jhonathannhenrique/)
