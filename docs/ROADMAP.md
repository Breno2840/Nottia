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

### Lixeira — requisito confirmado
- Excluir uma nota deve movê-la para a Lixeira, não apagá-la imediatamente.
- Notas na Lixeira permanecem recuperáveis por 30 dias a partir da exclusão.
- Ao restaurar, a nota volta à lista normal preservando seu conteúdo.
- O usuário poderá excluir definitivamente uma nota antes do prazo.
- Após 30 dias, a exclusão definitiva será automática.
- A lixeira terá ação para esvaziar tudo, com confirmação explícita.
- A exclusão definitiva deve remover também os dados associados à nota (por exemplo, desenhos e anexos) quando esses recursos existirem.

### Outros recursos
- Lembretes locais associados às notas.
- Tela Sobre com créditos de Breno2840, versão, informações de privacidade e licenças de terceiros.

## Etapas de implementação

1. Fundação: estrutura, navegação, temas e configurações.
2. Notas: criação, edição, exclusão lógica, pesquisa, fixação e lixeira de 30 dias.
3. Desenho: ferramentas, persistência vetorial, desfazer e refazer.
4. Lembretes: agendamento e notificações locais.
5. Segurança: criptografia, gerenciamento de chaves, senha e biometria.
6. Backup: exportação e restauração nos dois formatos.
7. Finalização: tela Sobre, acessibilidade, testes e revisão.

## Estado atual

### Implementado nesta branch
- Cinco paletas Material 3 e modos claro/escuro/sistema.
- Persistência local das preferências de aparência.
- Banco SQLite local com migrações versionadas.
- Criar, editar, mover para lixeira, restaurar, excluir definitivamente, fixar e pesquisar notas.
- Lixeira com retenção de 30 dias e limpeza de itens expirados ao abrir o banco/lixeira.
- Editor com texto e desenho vetorial editável, com caneta, borracha, marca-texto, cores, espessura, desfazer e refazer.
- Primeira versão de lembretes locais: agendamento por data/hora, vínculo opcional com nota, concluir e excluir.
- Tela de configurações e tela Sobre com créditos.

### Próximas etapas
- Melhorar organização das notas (arquivamento e categorias).
- Adicionar pré-visualização visual dos desenhos diretamente nos cartões das notas.
- Revisar e validar lembretes locais, permissões Android e comportamento após reinicialização.
- Implementar criptografia local, senha e biometria.
- Implementar exportação e restauração dos dois formatos.
- Executar análise estática e testes no CI.

**Nota de segurança:** nesta etapa o SQLite armazena as notas sem criptografia. Não inserir dados sensíveis reais até a camada de criptografia ser implementada e validada.
