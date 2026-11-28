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
- Planejamento do produto em `docs/ROADMAP.md`.

As escolhas de aparência ainda ficam em memória durante a sessão. Persistência local será adicionada em uma etapa posterior.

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

## Licença

Este projeto é proprietário. Consulte o arquivo [LICENSE](LICENSE) antes de utilizar qualquer parte do código. A publicação do repositório não concede permissão de cópia, modificação ou redistribuição.
