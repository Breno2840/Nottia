# Nottia

Aplicativo de notas desenvolvido em Flutter, com foco em simplicidade, organização, personalização e funcionamento offline.

> **Status:** fundação inicial em desenvolvimento.

## Identidade do projeto

- **Nome:** Nottia
- **Package name Android:** `com.breno2840.nottia`
- **Organização:** `Breno2840`
- **Framework:** Flutter
- **Licença:** proprietária — todos os direitos reservados

## Fundação atual

- Material 3 com cinco paletas: Lavanda, Sálvia, Areia, Oceano e Grafite.
- Modos claro, escuro e automático pelo sistema.
- Tela inicial, configurações e tela Sobre com créditos.
- Notas locais: criar, editar, mover para a lixeira, fixar e pesquisar usando SQLite.
- Lixeira com restauração, exclusão definitiva e remoção automática após 30 dias.
- Editor de desenho vetorial integrado às notas, com caneta, borracha, marca-texto, cores, espessura, desfazer e refazer.
- Primeira tela de lembretes locais com data/hora, vínculo opcional a uma nota, edição, conclusão e exclusão.
- Preferências de paleta e modo de exibição salvas localmente.
- Teste inicial do modelo de nota e GitHub Actions para análise/testes Flutter.
- Planejamento do produto em `docs/ROADMAP.md`.

A camada de criptografia ainda não foi implementada; nesta fase, notas, desenhos e lembretes são armazenados sem criptografia no SQLite.

O agendamento usa notificações locais do Android. A configuração final das permissões e dos receptores de inicialização do Android será concluída junto com a geração dos arquivos nativos de plataforma.

## Decisões do produto

- Proteção por senha/PIN e biometria, ambas opcionais.
- Criptografia local dos dados, independente do bloqueio de entrada.
- Backup exportável criptografado ou sem criptografia adicional.
- Editor com notas de texto e desenho combinados ou desenhos independentes.
- Lembretes locais associados às notas.

Consulte [docs/ROADMAP.md](docs/ROADMAP.md) para o planejamento completo.

## Desenvolvimento

Com o Flutter instalado, gere os arquivos de plataforma e dependências:

```bash
flutter create --org com.breno2840 --project-name nottia .
flutter pub get
flutter analyze
flutter run
```

O identificador Android resultante será `com.breno2840.nottia`.


### Configuração Android dos lembretes

Depois de gerar a plataforma Android com `flutter create`, adicione ao `android/app/src/main/AndroidManifest.xml`, antes da tag `<application>`:

```xml
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
```

Dentro de `<application>`, registre os receptores de notificações agendadas:

```xml
<receiver
    android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
<receiver
    android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED" />
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED" />
        <action android:name="android.intent.action.QUICKBOOT_POWERON" />
        <action android:name="com.htc.intent.action.QUICKBOOT_POWERON" />
    </intent-filter>
</receiver>
```

O Android também solicita permissão de notificações em tempo de execução. O acesso a alarmes exatos pode depender da versão do Android e da autorização concedida pelo usuário.

## Licença

Este projeto é proprietário. Consulte o arquivo [LICENSE](LICENSE) antes de utilizar qualquer parte do código. A publicação do repositório não concede permissão de cópia, modificação ou redistribuição.
