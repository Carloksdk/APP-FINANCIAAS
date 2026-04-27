# GranaIA

Aplicativo Flutter para controle financeiro inteligente com previsao de saldo,
limite diario e alertas automaticos.

## Funcionalidades

- Autenticacao com email e senha via Firebase Auth.
- Onboarding com objetivo, renda mensal e dia de pagamento.
- Home com limite de gasto diario, data estimada em que o dinheiro acaba,
  saldo atual, gasto mensal e percentual do orçamento usado.
- CRUD de gastos em Firestore com categorias padrao.
- Previsao basica de saldo final do ciclo.
- Alertas por saldo negativo, excesso por categoria e gastos recorrentes.
- Metas de economia com calculo de valor diario.
- Assistente IA simples baseado em regras para responder "Posso gastar hoje?".

## Estrutura

```text
lib/
  models/      Modelos de usuario, transacoes, metas e projecao
  screens/     Telas de autenticacao, onboarding, home, gastos, previsao e metas
  services/    Firebase, Firestore, Auth e regras financeiras
  widgets/     Componentes reutilizaveis
```

## Configuracao Firebase

O app ja esta integrado com `firebase_core`, `firebase_auth` e
`cloud_firestore`. Antes de rodar em um projeto real, substitua os placeholders
em `lib/firebase_options.dart` executando:

```bash
flutterfire configure --project=<seu-projeto-firebase>
```

Depois habilite Email/Senha no Firebase Auth e crie as colecoes Firestore:

- `users`
- `transactions`

## Rodando

```bash
flutter pub get
flutter run
```

## Testes

```bash
flutter test
```