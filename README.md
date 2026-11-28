# Nottia

Aplicativo de notas desenvolvido em Flutter, com foco em simplicidade, organização e funcionamento offline.

> **Status:** estrutura inicial em desenvolvimento.

## Identidade do projeto

- **Nome:** Nottia
- **Package name Android:** `com.breno2840.nottia`
- **Organização:** `Breno2840`
- **Framework:** Flutter
- **Licença:** proprietária — todos os direitos reservados

## Estrutura

```text
lib/
├── app/
│   └── nottia_app.dart
├── core/
│   └── theme/
│       └── app_theme.dart
├── features/
│   └── notes/
│       ├── domain/
│       │   └── models/
│       │       └── note.dart
│       └── presentation/
│           └── pages/
│               └── notes_page.dart
└── main.dart

analysis_options.yaml
pubspec.yaml
LICENSE
```

## Desenvolvimento

Com o Flutter instalado, gere os arquivos de plataforma e dependências:

```bash
flutter create --org com.breno2840 --project-name nottia .
flutter pub get
flutter analyze
flutter run
```

O identificador Android resultante será `com.breno2840.nottia`.

## Licença

Este projeto é proprietário. Consulte o arquivo [LICENSE](LICENSE) antes de utilizar qualquer parte do código. A publicação do repositório não concede permissão de cópia, modificação ou redistribuição.
