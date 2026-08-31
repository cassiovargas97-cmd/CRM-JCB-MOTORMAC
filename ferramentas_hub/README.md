# Hub de Ferramentas

Aplicativo pessoal para iPhone (Flutter) reunindo ferramentas do dia a dia
em um só lugar. Esta é a primeira etapa do projeto, com o ambiente base do
app e quatro recursos iniciais:

- **Boas-vindas** — saudação personalizada (com base no horário do dia) e
  onboarding simples para definir o nome exibido.
- **Previsão do tempo** — clima atual e previsão para os próximos dias,
  usando a localização do aparelho e a API gratuita [Open-Meteo](https://open-meteo.com/)
  (sem necessidade de chave de API).
- **Calendário** — visualização mensal com marcação de dias com eventos e
  cadastro/edição/exclusão de compromissos.
- **Gestão de tarefas e demandas** — lista de tarefas com prioridade
  (baixa/média/alta), prazo opcional, marcação de concluída e exclusão por
  swipe.

Todos os dados (tarefas e eventos) são salvos localmente no aparelho via
SQLite (`sqflite`), então o app funciona offline.

## Tecnologias

- Flutter 3.x / Dart
- `provider` — gerenciamento de estado
- `sqflite` — banco de dados local
- `shared_preferences` — preferências simples (nome do usuário)
- `geolocator` + `permission_handler` — localização para o clima
- `table_calendar` — componente de calendário
- `http` — chamadas à API de clima (Open-Meteo)

## Estrutura do projeto

```
lib/
├── models/          # TaskItem, CalendarEvent, WeatherData
├── providers/        # Estado da aplicação (ChangeNotifier)
├── services/         # Banco de dados local e serviço de clima
├── screens/           # Telas: Início, Clima, Calendário, Tarefas
├── theme/             # Cores e tema do app
└── main.dart          # Ponto de entrada e navegação por abas
```

## Como rodar

Pré-requisitos: Flutter SDK instalado e, para rodar no iPhone, um Mac com
Xcode (a compilação para iOS exige macOS).

```bash
cd ferramentas_hub
flutter pub get
flutter run
```

### Rodar no iPhone (via Xcode)

1. Em um Mac, abra `ios/Runner.xcworkspace` no Xcode (depois de rodar
   `flutter pub get` e, se necessário, `pod install` dentro de `ios/`).
2. Selecione seu time de desenvolvedor (Signing & Capabilities) e o seu
   iPhone como dispositivo de destino.
3. Rode o app pelo Xcode ou via `flutter run -d <id-do-seu-iphone>`.

### Testes

```bash
flutter analyze
flutter test
```

## Próximos passos sugeridos

Este é o ambiente base do "hub de ferramentas". Novas ferramentas podem
ser adicionadas como novas abas/telas nas próximas etapas (ex: notas,
conversor de unidades, lembretes com notificação push, etc.).
