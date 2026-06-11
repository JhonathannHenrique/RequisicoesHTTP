# 📡 HTTP API Explorer — Requisições HTTP com Flutter

Aplicativo Flutter desenvolvido como atividade acadêmica da disciplina de **Desenvolvimento Mobile**, consumindo duas APIs públicas reais com tratamento robusto de erros de rede.

---

## 📋 Sobre o Projeto

Este aplicativo demonstra na prática os conceitos de:
- Requisições HTTP com o pacote `http`
- Serialização e deserialização de JSON (`fromJson`)
- Tratamento de erros de rede com `try-catch`
- Interface moderna com tema escuro e componentes reativos

---

## 🔗 APIs Utilizadas

| API | Funcionalidade |
|-----|---------------|
| [ViaCEP](https://viacep.com.br/) | Busca de endereço completo a partir de um CEP brasileiro |
| [PokeAPI](https://pokeapi.co/) | Consulta de dados de Pokémon por nome ou ID |

---

## ✅ Requisitos Técnicos Implementados

- [x] Pacote `http` para todas as requisições HTTP
- [x] Classe `AddressModel` com `fromJson` (ViaCEP)
- [x] Classe `PokemonModel` com `fromJson` (PokeAPI)
- [x] Timeout máximo de **10 segundos** por requisição
- [x] Tratamento de `TimeoutException` (tempo limite excedido)
- [x] Tratamento de `SocketException` (sem conexão com a internet)
- [x] Tratamento de status HTTP diferente de 200
- [x] Validação lógica do JSON do ViaCEP (`{"erro": true}`)
- [x] Validação do CEP (exatamente 8 dígitos numéricos)
- [x] `CircularProgressIndicator` durante todas as requisições
- [x] Permissão de internet no `AndroidManifest.xml`

---

## 🗂️ Estrutura do Projeto

```
lib/
├── main.dart                    # Ponto de entrada do app
├── models/
│   ├── address_model.dart       # Modelo de endereço (ViaCEP)
│   └── pokemon_model.dart       # Modelo de Pokémon (PokeAPI)
├── services/
│   └── api_service.dart         # Serviço HTTP com tratamento de erros
├── screens/
│   ├── home_page.dart           # Tela principal com abas
│   ├── cep_tab.dart             # Aba de consulta de CEP
│   └── pokemon_tab.dart         # Aba de consulta de Pokémon
└── theme/
    └── theme.dart               # Tema escuro personalizado
```

---

## 🚀 Como Rodar o Projeto

### Pré-requisitos
- [Flutter SDK](https://flutter.dev/docs/get-started/install) instalado
- Emulador Android/iOS configurado **ou** dispositivo físico conectado

### Passos

```bash
# 1. Clone o repositório
git clone https://github.com/jhonathannHenrique/RequisicoesHTTP.git
cd RequisicoesHTTP

# 2. Instale as dependências
flutter pub get

# 3. Execute o aplicativo
flutter run
```

---

## 📱 Funcionalidades

### Aba 1 — Consulta de CEP (ViaCEP)
- Campo de texto para digitar o CEP (8 dígitos)
- **Preenchimento automático** ao digitar os 8 dígitos completos
- Exibe: logradouro, bairro, cidade, estado e DDD
- Mensagem de erro quando o CEP é inválido ou não encontrado
- Botão de busca manual como alternativa

### Aba 2 — Pokédex Search (PokeAPI)
- Campo de pesquisa por nome ou ID do Pokémon (ex: `pikachu`, `25`)
- Exibe imagem oficial, tipos, altura e peso
- Barras de progresso para estatísticas base (HP, Ataque, Defesa, etc.)
- Gradiente de cores que muda dinamicamente conforme o tipo do Pokémon
- Mensagem de erro quando o Pokémon não é encontrado

---

## ⚠️ Erros Tratados

| Exceção | Descrição |
|---------|-----------|
| `SocketException` | Sem conexão com a internet |
| `TimeoutException` | Tempo de resposta superior a 10 segundos |
| `HttpException` | Status HTTP diferente de 200 (ex: 404, 500) |
| `AddressNotFoundException` | CEP válido mas inexistente na base dos Correios |
| `PokemonNotFoundException` | Pokémon não encontrado (404 da PokeAPI) |

> 📄 Consulte o [relatorio_erros.md](./relatorio_erros.md) para uma descrição detalhada de cada erro, cenários reais e o impacto de não tratar cada exceção.

---

## 🎨 Design

O aplicativo foi desenvolvido com um **tema escuro premium** (Dark Mode), utilizando a paleta de cores Slate-Indigo-Purple. As principais características visuais incluem:
- Gradientes dinâmicos por tipo de Pokémon (fogo 🔥, água 💧, grama 🌿, elétrico ⚡, etc.)
- Cards com bordas suaves e sombras
- Indicadores de carregamento em todas as operações assíncronas
- Mensagens de erro estilizadas com ícones visuais

---

## 📦 Dependências

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.6.0
```
