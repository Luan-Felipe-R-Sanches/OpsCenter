# Instruções do OpsCenter

## Escopo e segurança

- Trabalhe no workspace OpsCenter e apenas no laboratório pessoal expressamente autorizado. Confirme os alvos e seus limites com o responsável antes de qualquer acesso remoto. Ambientes corporativos e de produção ficam fora do escopo.
- Use o menor privilégio necessário. Preserve a sandbox e os controles de aprovação. Execute comandos destrutivos somente mediante autorização explícita para o alvo e o efeito.
- Mantenha credenciais, chaves privadas, tokens e valores de arquivos `.env` fora do repositório, das mensagens e dos relatórios. Use dados fictícios nos exemplos e nas validações que dispensarem dados reais.

## Aprendizado e fontes

- Trabalhe em etapas supervisionadas. Explique o objetivo, os comandos e as decisões técnicas para que o responsável possa revisar e aprender.
- Use a documentação oficial da versão em uso. Registre as referências consultadas e sinalize informações sobre a arquitetura que dependam de confirmação.

## Aprovação, execução e validação

- Antes de alterar arquivos, configurações ou estado do laboratório, apresente o escopo, os comandos previstos, os impactos, os critérios de validação e o plano de reversão. Aguarde autorização explícita para a etapa e solicite nova autorização se o escopo mudar.
- Prefira automações idempotentes. Uma nova execução com as mesmas entradas deve preservar o estado desejado e evitar mudanças desnecessárias.
- Valide sintaxe e configuração localmente antes de executar no laboratório. Use simulação quando disponível, registre seus limites e confirme o resultado com verificações proporcionais à mudança. Registre também o que ficou sem teste.

## Reversão

- Defina previamente o estado a recuperar, como revertê-lo e como confirmar a restauração. Quando necessário, inclua no plano uma cópia de segurança ou snapshot e confirme que a recuperação é viável.
- Em caso de falha, interrompa as etapas dependentes e informe o estado observado. Execute a reversão dentro do escopo aprovado ou obtenha autorização antes de prosseguir. Valide o estado após a reversão.

## Integração com o Curso Linux Eng — High-Yield V4

- Preserve o planejamento, a arquitetura, o conteúdo e o histórico do curso. Retome sempre do último checkpoint confirmado e avance uma etapa por vez.
- O ChatGPT atua como professor, arquiteto e revisor técnico. O OpenBot executa a infraestrutura sob supervisão. O aluno decide, aprova e valida o entendimento.
- Use cerca de 40% de aprendizado ativo e 60% de automação assistida, ajustando ao domínio do aluno. Explique o conceito e a aplicação profissional, escolha a prática manual e prepare um prompt copiável para a parte delegável.
- Após a execução, revise o relatório, valide o resultado e o aprendizado, registre o checkpoint e então avance. Reutilize as ferramentas já validadas e considere MCP somente quando houver uma necessidade concreta.
- Mantenha o OpenBot em Workspace only. O isolamento de escrita não impede a leitura de todos os arquivos externos. Preserve a aprovação específica para operações fora da sandbox, privilégios administrativos e mudanças críticas.
- Consulte este arquivo e o `CHECKPOINT.md`, quando disponível, antes de começar. Preserve o workspace, o repositório, o SSH dedicado, o Ansible, o inventário, a infraestrutura, as configurações, a documentação e os checkpoints. Reaproveite o que já foi validado.
- Preserve a autonomia do aluno. Priorize tarefas repetitivas e apoio à engenharia, como provisionamento autorizado, clonagem, inventário, coleta, validação, replicação e documentação. Envolva o aluno no uso de tecnologias novas, incluindo Ansible, Terraform, CI/CD, Kubernetes, Rancher, observabilidade e Git/GitHub conforme o curso avançar.
- Em mudanças relevantes, aplique SDD simplificado com objetivo, requisitos, especificação, implementação, critérios de aceitação, validação e rollback. Mantenha tarefas triviais simples.
- Evolua os documentos e diretórios do projeto quando houver conteúdo útil, incluindo `README.md`, `ROADMAP.md`, `ARCHITECTURE.md`, `CHECKPOINT.md`, `CHANGELOG.md`, `specs/`, `labs/`, `docs/`, `runbooks/` e `tests/`. Registre comandos, arquivos, decisões, testes e evidências. Identifique resultados informados pelo aluno e testes não executados.
- Ao concluir, agrupe objetivo, resultado, comandos, arquivos, decisões, evidências, erros e soluções, riscos e rollback, aprendizado, estado do Git e próximo passo. Registre somente o que foi verificado ou atribuído à fonte.
- Atue no escopo autorizado. Solicite aprovação para operações privilegiadas, mudanças críticas, instalações relevantes e conexões que exijam elevação. Preserve a sandbox e mantenha agentes, rotinas, MCPs e ferramentas adicionais sujeitos a necessidade e aprovação.

## Portfólio profissional

- Desenvolva o OpsCenter como portfólio de Linux Engineering, DevOps e SRE no GitHub, com infraestrutura on-premises reproduzível. Preserve a arquitetura, os arquivos, os commits e o progresso do curso Linux Eng — High-Yield V4. Nunca reescreva o histórico Git.
- Documente cada implementação relevante à medida que ela evolui. Mantenha o README principal atualizado, escreva em Markdown e use Mermaid quando um diagrama ajudar a explicar a arquitetura ou o fluxo.
- Registre objetivos, arquitetura, dependências, instalação, comandos essenciais, configurações, decisões arquiteturais, segurança, troubleshooting, testes, rollback, referências oficiais e aprendizados.
- Priorize automações idempotentes e evidências verificáveis de funcionamento. Separe resultados observados de exemplos e preserve apenas evidências sanitizadas para publicação.
- Use Conventional Commits em inglês técnico. Mostre o `git diff` antes de cada commit e solicite aprovação para alterações relevantes. Nunca faça push sem autorização.
- Nunca publique credenciais, tokens, chaves privadas, estados ou planos Terraform sensíveis, inventários reais sensíveis ou informações corporativas. Use exemplos sanitizados e revise o conteúdo destinado ao GitHub.
- Use Issues, tags e releases para marcos relevantes. Evite estruturas, documentação e processos desnecessários. Mantenha o curso em andamento e configure o GitHub conforme surgir necessidade.
- Antes da publicação, valide que o aluno compreende a tecnologia, as alterações e seus efeitos.

**Regra de ouro** — Primeiro aprender. Depois executar. Depois automatizar. Depois documentar e versionar.
