# SintonIA Mobile

Aplicativo Flutter desenvolvido para os atendentes do SintonIA. Permite acompanhar a fila de protocolos que foram transferidos pela inteligência artificial para atendimento humano. Pelo aplicativo, a atendente pode assumir um protocolo, responder ao cliente pelo mesmo canal de atendimento (WhatsApp) e finalizar a conversa. Ao finalizar, o cliente recebe uma pesquisa de satisfação (NPS).

## Conta de acesso

O aplicativo utiliza uma conta de atendente previamente configurada na administração do SintonIA.

1. Acesse o painel administrativo em ambiente local ou de demonstração.
2. Vá em **Configurações → Atendente do app**.
3. Informe um e-mail e uma senha de 12 a 256 caracteres. A opção **Gerar** pode sugerir uma senha.
4. Clique em **Salvar atendente**.
5. Utilize as credenciais configuradas para entrar no aplicativo.

Salvar outra conta substitui a anterior e encerra a sessão aberta no aplicativo, que retorna à tela de login. Não existe cadastro diretamente pelo app.

## Servidor

O aplicativo utiliza uma API HTTP para comunicação com o backend, disponibilizada pelo serviço `edge` da infraestrutura do projeto.

| Situação | Configuração |
|---|---|
| Servidor de demonstração | URL configurada no ambiente de execução |
| Outro servidor | `flutter run --dart-define=SINTONIA_API_URL=http://IP:8080` |
| API local no emulador Android | `flutter run --dart-define=SINTONIA_API_URL=http://10.0.2.2:8080` |

A URL da API é configurada em [`lib/core/api/api_client.dart`](lib/core/api/api_client.dart).

Durante o desenvolvimento, o aplicativo permite comunicação HTTP sem criptografia por meio das configurações `android:usesCleartextTraffic` no Android e `NSAllowsArbitraryLoads` no iOS.

**Observação:** para ambientes de produção, recomenda-se utilizar HTTPS e remover as exceções de tráfego HTTP sem criptografia.

## O que o app utiliza da API

| Tela | Chamada |
|---|---|
| Login | `POST /api/v1/auth/login`. Retorna um token Bearer com validade de 8 horas, armazenado apenas em memória. |
| Tempo real | `POST /api/v1/auth/ws-ticket` + WebSocket `/ws/v1/events?ticket=…&after=<último id>` ([`realtime_client.dart`](lib/core/realtime/realtime_client.dart)). |
| Conversas e painel | `GET /api/v1/conversations?limit=200`, recarregada a cada evento do WebSocket. O nome é associado aos contatos com o mesmo WhatsApp; caso não exista contato, é exibido o número. |
| Conversa | Consulta por `GET /api/v1/conversations/{id}` e `GET .../messages`. Mensagens novas chegam pelo WebSocket (`payload.message`). A primeira resposta a um protocolo da fila executa `POST .../claim`; o envio de mensagens utiliza `POST .../messages`; a finalização utiliza `POST .../close`. |
| Feedback (NPS) | `GET /api/v1/nps`: consulta as notas dos últimos 30 dias, atualizadas pelo evento `survey.updated`. |
| Contatos | `GET` / `POST /api/v1/contacts` e `DELETE /api/v1/contacts/{id}` (toque longo no card). O WhatsApp, quando informado, associa o nome aos protocolos. |
| Conta | Exibe o e-mail da atendente autenticada. A opção **Sair da conta** descarta o token. |

### Tempo real e recarga

- **App aberto:** o WebSocket recebe eventos como `conversation.queued`, `conversation.claimed`, `conversation.closed`, `message.*` e `survey.updated`. A lista é atualizada pela API e a conversa aberta recebe as novas mensagens em tempo real.
- **App em segundo plano:** a conexão WebSocket é encerrada.
- **App retomado ou socket reconectado:** as telas são atualizadas pela API por meio do evento local `resync`. O WebSocket reconecta a partir do último evento recebido, permitindo recuperar atualizações perdidas.
- **Sem WebSocket (instabilidade de rede):** o aplicativo tenta reconectar com intervalos crescentes, de 1 a 30 segundos. Enquanto isso, a lista é atualizada pela API a cada 30 segundos e a conversa a cada 15 segundos.

Qualquer resposta HTTP `401` (sessão expirada, conta substituída ou removida no painel) redireciona a atendente para a tela de login.

O contrato completo da integração está documentado em [`backend/README.md`](../backend/README.md#contrato-do-painel-flutter).

A lista de conversas prioriza as atualizadas mais recentemente. O filtro **Todas** omite conversas encerradas, que continuam disponíveis no filtro **Encerradas**.

No detalhe da conversa, o aplicativo também exibe informações de triagem fornecidas pela API, como:

- `triage.summary`: resumo da conversa.
- `triage.sentiment`: sentimento identificado.
- `triage.urgency`: nível de urgência.

## Testes

Para executar os testes unitários:

```sh
flutter test
```

Para executar os testes de integração (requer Docker):

```sh
bash backend/tests/e2e-mobile/run.sh
```

O teste de integração ([`test/integration/api_flow_test.dart`](test/integration/api_flow_test.dart)) sobe a infraestrutura de testes, composta pela API Java, agente Go e um serviço de WhatsApp simulado, executando os serviços do aplicativo contra esse ambiente.

Os cenários validados incluem:

1. Autenticação da atendente.
2. Conexão WebSocket.
3. Transferência de atendimento pela IA.
4. Cadastro e identificação de contatos.
5. Consulta ao histórico de mensagens.
6. Assumir protocolos e enviar respostas.
7. Recebimento de mensagens em tempo real.
8. Gerenciamento da conexão em segundo plano.
9. Reconexão e sincronização de mensagens.
10. Finalização do atendimento e atualização do NPS.
11. Encerramento da sessão após alteração da conta.

O teste valida a comunicação do aplicativo (serviços, WebSocket e sessão), não a interface gráfica. Para visualizar as telas, execute o aplicativo em um emulador ou dispositivo físico.

## Executar

Instale as dependências:

```sh
flutter pub get
```

Execute o aplicativo:

```sh
flutter run
```

Para gerar o APK de demonstração:

```sh
flutter build apk --release
```

Para utilizar outro servidor:

```sh
flutter run --dart-define=SINTONIA_API_URL=http://IP:8080
```

O projeto exige Flutter com Dart `^3.14.2`.

## Estrutura do projeto

| Pasta | Conteúdo |
|---|---|
| `lib/core/api` | Configuração da URL da API, cliente HTTP (Dio), autenticação Bearer e tratamento de respostas `401`. |
| `lib/core/auth` | Gerenciamento da sessão da atendente, token, e-mail e expiração. |
| `lib/features/login` | Tela, controller e serviço de autenticação. |
| `lib/features/conversations` | Lista de conversas, detalhes, modelos de dados e integração com as rotas da API. |
| `lib/core/realtime` | WebSocket, gerenciamento de eventos, reconexão e sincronização. |
| `lib/features/contacts` | Agenda de contatos, integração com API e gerenciamento de registros. |
| `lib/features/dashboard` | Painel com indicadores de atendimento e NPS. |
| `lib/features/account` | Informações da conta autenticada e encerramento de sessão. |

## Tecnologias

- Flutter
- Dart
- Dio para comunicação HTTP.
- WebSocket para comunicação em tempo real.
- Provider e ChangeNotifier para gerenciamento de estado.
- Integração com API REST.
- Arquitetura Feature First.

