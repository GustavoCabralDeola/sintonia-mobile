# sintonia-mobile

App Flutter da atendente do SintonIA. Mostra a fila de protocolos que a IA transferiu para atendimento humano. Pelo app, a atendente assume o protocolo, responde ao cliente pelo mesmo WhatsApp e finaliza o atendimento. Ao finalizar, o cliente recebe a pesquisa NPS.

## Conta de acesso

Existe **uma única conta**, criada na administração do SintonIA:

1. Abra a administração (`http://127.0.0.1:4174`, por túnel quando o servidor é remoto).
2. Vá em **Configurações → Atendente do app**.
3. Informe o e-mail e uma senha de 12 a 256 caracteres (**Gerar** sugere uma) e clique em **Salvar atendente**.
4. Entre no app com esse e-mail e essa senha.

Salvar outra conta **substitui** a anterior e encerra a sessão aberta no app, que volta para a tela de login. Não existe cadastro pelo app.

## Servidor

O app usa a API em HTTP, na porta 8080 do servidor (serviço `edge` do Compose):

| Situação | URL |
| --- | --- |
| Padrão (servidor de demonstração na AWS) | `http://52.44.172.134:8080` |
| Outro servidor | `flutter run --dart-define=SINTONIA_API_URL=http://IP:8080` |
| API local no emulador Android | `flutter run --dart-define=SINTONIA_API_URL=http://10.0.2.2:8080` |

A URL fica em [`lib/core/api/api_client.dart`](lib/core/api/api_client.dart). Como a API não usa TLS, o app libera HTTP sem criptografia: `android:usesCleartextTraffic` no Android e `NSAllowsArbitraryLoads` no iOS. Para produção, publique a API com HTTPS e remova essas exceções.

## O que o app usa da API

| Tela | Chamada |
| --- | --- |
| Login | `POST /api/v1/auth/login`. Devolve o Bearer, que vale 8 horas e fica só em memória. |
| Tempo real | `POST /api/v1/auth/ws-ticket` + WebSocket `/ws/v1/events?ticket=…&after=<último id>` ([`realtime_client.dart`](lib/core/realtime/realtime_client.dart)). |
| Conversas e painel | `GET /api/v1/conversations?limit=200`, recarregada a cada evento do WebSocket. O nome vem dos contatos com o mesmo WhatsApp; sem contato, aparece o número. |
| Conversa | Abre pela API: `GET /api/v1/conversations/{id}` e `GET .../messages`. Mensagens novas chegam pelo WebSocket (`payload.message`). A primeira resposta a um protocolo da fila faz `POST .../claim`; responder é `POST .../messages`; **Finalizar** é `POST .../close`. |
| Feedback (NPS) | `GET /api/v1/nps`: notas dos últimos 30 dias, atualizadas com `survey.updated`. |
| Contatos | `GET`/`POST /api/v1/contacts` e `DELETE /api/v1/contacts/{id}` (toque longo no card). O WhatsApp, opcional, liga o nome aos protocolos. |
| Conta | Mostra o e-mail logado. **Sair da conta** descarta o token. |

### Tempo real e recarga

- **App aberto:** o WebSocket entrega os eventos (`conversation.queued`, `conversation.claimed`, `conversation.closed`, `message.*`, `survey.updated`). A lista recarrega pela API; a conversa aberta insere a mensagem do evento na hora.
- **App em segundo plano:** o socket é fechado.
- **App de volta ou socket reconectado:** as telas recarregam pela API (evento local `resync`), e o socket reconecta a partir do último evento recebido. A API reenvia o que foi perdido.
- **Sem WebSocket** (rede ruim): reconexão com espera crescente, de 1 a 30 s. Enquanto isso, a lista recarrega pela API a cada 30 s e a conversa a cada 15 s.

Qualquer `401` (sessão expirada, conta trocada ou removida no painel) leva de volta ao login. O contrato completo está em [backend/README.md](../backend/README.md#contrato-do-painel-flutter).

A lista de conversas prioriza as atualizadas mais recentemente. **Todas** omite conversas encerradas, que continuam disponíveis no filtro **Encerradas**. No detalhe, o app exibe `triage.summary`, `triage.sentiment` e `triage.urgency` quando esses campos vêm da API.

## Testes

```sh
flutter test                                  # unidade: mapeamento das respostas da API
bash backend/tests/e2e-mobile/run.sh          # integração (na raiz do projeto, só Docker)
```

O teste de integração ([`test/integration/api_flow_test.dart`](test/integration/api_flow_test.dart)) sobe a pilha real (API Java, agente Go e WhatsApp simulado) e roda os serviços do app contra ela, imprimindo um passo por linha:

```
✔ 1. Login com a conta criada no painel (atendente@demo.local)
✔ 2. WebSocket conectado em /ws/v1/events
✔ 3. Cliente pediu atendente → IA transferiu → evento conversation.queued recebido
✔ 4. Contato cadastrado → lista mostra "Cliente Teste" no lugar do número
✔ 5. Chat aberto pela API: 2 mensagens no histórico
✔ 6. Protocolo assumido e resposta enviada (confirmada pelo WebSocket)
✔ 7. Mensagem do cliente chegou em tempo real pelo WebSocket
✔ 8. App em segundo plano: socket fechado; cliente escreveu sem o app receber
✔ 9. App voltou: resync para recarregar pela API + mensagem perdida reenviada
✔ 10. Chat finalizado, cliente deu nota 10 → painel NPS: 1 resposta(s), NPS 100.0
✔ 11. Conta trocada no painel → sessão do app derrubada (401) e volta ao login
```

Ele testa a comunicação do app (serviços, WebSocket e sessão), não as telas. Para ver as telas, rode o app no emulador ou no celular.

## Executar

```sh
flutter pub get
flutter run                                   # servidor padrão
flutter build apk --release                   # APK para instalar no celular de demonstração
```

O projeto exige Flutter com Dart `^3.14.2`.

## Estrutura

| Pasta | Conteúdo |
| --- | --- |
| `lib/core/api` | URL da API, cliente HTTP (Dio) com Bearer e tratamento de `401`. |
| `lib/core/auth` | Sessão da atendente (token, e-mail e expiração). |
| `lib/features/login` | Tela, controller e serviço de login. |
| `lib/features/conversations` | Lista, detalhe, modelos (`fromApi`) e serviço com as rotas do painel. |
| `lib/core/realtime` | WebSocket de eventos, reconexão e recarga ao voltar ao app. |
| `lib/features/contacts` | Agenda (API), formulário com WhatsApp e exclusão. |
| `lib/features/dashboard` | Painel com contagens por status e NPS (API). |
| `lib/features/account` | Conta logada e saída. |
