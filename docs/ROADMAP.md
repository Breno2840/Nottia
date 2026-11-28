# Nottia — planejamento do projeto

## Princípios

- Aplicativo Flutter com experiência Material 3 / Material You.
- Funcionamento offline e armazenamento local.
- Privacidade como princípio de arquitetura.
- Sem anúncios.
- Identidade do projeto: Breno2840.
- Package name Android: `com.breno2840.nottia`.

## Decisões confirmadas

### Aparência
- Cinco paletas globais: Lavanda, Sálvia, Areia, Oceano e Grafite.
- Cada paleta deve oferecer aparência clara e escura.
- O usuário poderá escolher entre modo do sistema, claro e escuro.
- A escolha de paleta deve afetar todo o aplicativo.

### Proteção
- Senha/PIN e biometria são opcionais.
- O usuário poderá habilitar apenas um método ou os dois.
- A criptografia dos dados locais deve ser tratada separadamente do bloqueio de entrada.
- A implementação deverá usar armazenamento seguro de chaves e criptografia autenticada.

### Backup
- Exportação em formato local criptografado.
- Exportação em formato local sem criptografia adicional.
- A interface deverá explicar o risco de dados em backups sem criptografia.
- Restauração deverá validar integridade e compatibilidade antes de substituir dados.

### Editor
- Notas com texto e desenho combinados.
- Notas compostas somente por desenho.
- Desenhos persistidos em formato editável (traços/vetores), não apenas como imagem achatada.

### Outros recursos
- Lembretes locais associados às notas.
- Tela Sobre com créditos de Breno2840, versão, informações de privacidade e licenças de terceiros.

## Etapas de implementação

1. Fundação: estrutura, navegação, temas e configurações.
2. Notas: criação, edição, exclusão, pesquisa e organização.
3. Desenho: ferramentas, persistência vetorial, desfazer e refazer.
4. Lembretes: agendamento, notificações e conclusão.
5. Segurança: criptografia, gerenciamento de chaves, senha e biometria.
6. Backup: exportação e restauração nos dois formatos.
7. Finalização: tela Sobre, acessibilidade, testes e revisão.

## Estado atual

### Implementado nesta branch
- Cinco paletas Material 3 e modos claro/escuro/sistema.
- Persistência local das preferências de aparência.
- Banco SQLite local com tabela de notas e ordenação por fixação e atualização.
- Criar, editar, excluir, fixar e pesquisar notas de texto.
- Tela de configurações e tela Sobre com créditos.

### Próximas etapas
- Testar a compilação e executar análise estática em ambiente Flutter.
- Melhorar organização das notas (arquivamento e categorias).
- Adicionar notas de desenho e editor misto.
- Implementar lembretes e notificações.
- Implementar criptografia local, senha e biometria.
- Implementar exportação e restauração dos dois formatos de backup.

**Nota de segurança:** nesta etapa o SQLite armazena as notas sem criptografia. Não inserir dados sensíveis reais até a camada de criptografia ser implementada e validada.

A fundação inicial inclui seleção de paleta e modo claro/escuro durante a sessão, tela de configurações e tela Sobre. Persistência das preferências, banco de dados, funcionalidades de notas, desenho, lembretes, autenticação e backup ainda serão implementados.
