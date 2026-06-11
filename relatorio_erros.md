# Relatório de Tratamento de Erros de Rede e Comunicação HTTP

Este documento descreve as decisões de projeto e implementação adotadas no aplicativo Flutter para garantir a resiliência e o tratamento adequado de falhas de comunicação com serviços web externos. O aplicativo consome os endpoints das APIs públicas do **ViaCEP** (busca de endereços por CEP) e da **PokeAPI** (consulta a dados de Pokémon).

---

## Introdução
Em aplicações móveis reais, a comunicação com APIs externas está sujeita a instabilidades e falhas decorrentes do ambiente móvel (transições de rede, oscilação de sinal, ausência de internet ou sobrecarga de servidores). O tratamento de erros é um requisito essencial para garantir a confiabilidade da aplicação, evitar travamentos indesejados (crases/congelamentos) e fornecer um fluxo de uso claro e amigável ao usuário.

---

## Erros Tratados no Aplicativo

### 1. Ausência de Conexão com a Internet (`SocketException`)

- **Importância em uma aplicação real:**
  Dispositivos móveis frequentemente perdem conectividade. Se o usuário estiver em um túnel, com o modo avião ativo ou em locais sem cobertura, a tentativa de fazer requisições HTTP resultará em uma falha de socket. Capturar e tratar esse erro é crucial para que o aplicativo não tente carregar infinitamente ou trave, comunicando claramente a necessidade de reestabelecer a conexão.

- **Feedback e Comportamento Visual:**
  - O aplicativo interrompe o estado de carregamento (`_isLoading = false`).
  - Um card explicativo de erro é renderizado logo abaixo da barra de pesquisa com a mensagem: *"Sem conexão com a internet. Verifique seu Wi-Fi ou dados móveis e tente novamente."* acompanhado de um ícone de alerta visual (`Icons.error_outline`).
  - No caso da busca de CEP, a ação falha de forma segura sem limpar os dados preenchidos anteriormente, mantendo o formulário legível.

- **Cenário de ocorrência real:**
  O usuário abre o aplicativo dentro de um elevador ou subsolo de garagem onde o sinal de operadora móvel é nulo e tenta digitar um CEP ou pesquisar por um Pokémon.

- **Comportamento do App sem o tratamento:**
  A requisição falharia silenciosamente no background ou lançaria uma exceção não capturada no console. O indicador de carregamento (`CircularProgressIndicator`) continuaria rodando indefinidamente na tela (congelamento de interface), induzindo o usuário a pensar que a busca está funcionando, quando na verdade o app está travado.

---

### 2. Estouro de Tempo Limite da Requisição (`TimeoutException`)

- **Importância em uma aplicação real:**
  A infraestrutura das operadoras de telefonia pode ficar congestionada ou os servidores de terceiros podem sofrer sobrecargas temporárias, fazendo com que a requisição demore muito para retornar. Para evitar que o usuário espere por tempo indeterminado, definimos um tempo limite de **10 segundos** (`.timeout(Duration(seconds: 10))`).

- **Feedback e Comportamento Visual:**
  - O carregamento é desativado.
  - A tela exibe um banner/card com o erro: *"O tempo de resposta do servidor expirou (Timeout). Tente novamente mais tarde."*.
  - O usuário ganha a oportunidade de tentar submeter a busca novamente assim que o sinal estabilizar.

- **Cenário de ocorrência real:**
  O usuário está em um evento público lotado, onde a rede celular local está congestionada (muitos aparelhos conectados simultaneamente na mesma antena), fazendo com que pacotes de rede se percam e a resposta da PokeAPI demore mais de 15 segundos para chegar.

- **Comportamento do App sem o tratamento:**
  Sem o `.timeout()` configurado, a requisição poderia ficar aguardando uma resposta por minutos. O usuário ficaria preso na tela com o indicador de progresso girando, consumindo bateria do aparelho desnecessariamente e gerando uma experiência de uso extremamente frustrante.

---

### 3. Resposta de Erro do Servidor (Códigos HTTP Diferentes de 200)

- **Importância em uma aplicação real:**
  Nem toda requisição bem-sucedida a nível de rede retorna dados válidos. O servidor pode estar fora do ar (erros 500/503), ter rotas alteradas ou o recurso solicitado pode não existir (erro 404). É obrigatório verificar o `statusCode` do HTTP para assegurar que apenas respostas com código `200 OK` sejam deserializadas.

- **Feedback e Comportamento Visual:**
  - **PokeAPI (404 - Not Found):** Quando o usuário pesquisa por um Pokémon com nome inválido ou ID inexistente, a API retorna status 404. O app captura esse código específico e exibe: *"Pokémon não encontrado. Verifique a ortografia do nome ou o ID."*.
  - **ViaCEP (Status != 200):** Se a API ViaCEP estiver indisponível ou retornar algum erro de infraestrutura, o app exibe: *"Erro no servidor: Código HTTP [Código]."* para informar a falha técnica.

- **Cenário de ocorrência real:**
  - O usuário digita erroneamente `"pikachuu"` (com dois 'u') na aba de busca de Pokémon. A PokeAPI retorna 404.
  - O servidor do ViaCEP entra em manutenção programada e passa a responder com status 503 (Serviço Indisponível) a todas as requisições enviadas.

- **Comportamento do App sem o tratamento:**
  Sem a checagem do código HTTP, o aplicativo assumiria que a resposta é um JSON contendo os dados esperados do modelo. Ao tentar executar `jsonDecode(response.body)` e repassar para `fromJson()`, o Dart lançaria uma exceção de formato/deserialização (`FormatException` ou `TypeError`), resultando em um *crash* na aplicação ou tela cinza de erro de sistema para o usuário final.

---

### 4. Recurso Não Encontrado com Retorno OK (ViaCEP - CEP Inexistente)

- **Importância em uma aplicação real:**
  Um caso peculiar ocorre na API do ViaCEP: quando enviamos um CEP estruturalmente válido (ex: `99999-999`) mas que não está cadastrado na base dos Correios, a API responde com código HTTP `200 OK`, porém o corpo do JSON retornado é apenas `{"erro": true}`. É necessário fazer uma dupla validação (status HTTP + validação lógica do JSON).

- **Feedback e Comportamento Visual:**
  - O app captura essa chave no JSON (`data['erro'] == true`) e lança a exceção personalizada `AddressNotFoundException`.
  - A interface exibe: *"O CEP informado não existe em nossa base de dados."*.
  - Os campos de endereço são limpos e o carregador é ocultado.

- **Cenário de ocorrência real:**
  O usuário digita um CEP aleatório de 8 números que inventou na hora ou um CEP antigo de rua que foi descontinuado pelos Correios.

- **Comportamento do App sem o tratamento:**
  O app processaria a resposta 200 de sucesso. Ao tentar mapear os campos nulos de `logradouro`, `bairro`, etc. para as caixas de texto do formulário, as caixas ficariam em branco sem dar nenhum aviso ou retorno lógico para o usuário, deixando-o confuso se a busca deu erro ou se a rua realmente não possui nome.

---

## Conclusão e Melhores Práticas Adotadas

A arquitetura implementada no projeto separa a lógica de consumo de API (`ApiService`) da interface gráfica (Widgets). O `ApiService` é responsável por interceptar as exceções nativas do Dart (`SocketException`, `TimeoutException`, etc.) e envelopá-las em exceções tipadas de negócio (`NoInternetException`, `RequestTimeoutException`, etc.). 

Essas exceções são propagadas até as telas (`CepTab` e `PokemonTab`), que capturam os erros em blocos `try-catch` locais e atualizam o estado da UI para exibir mensagens localizadas em português e visualmente integradas ao design do aplicativo. Isso garante um aplicativo polido, estável e pronto para as condições de rede do mundo real.
