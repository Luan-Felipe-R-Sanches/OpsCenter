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

## Integração com o Curso Linux Eng

- Preserve o planejamento, a arquitetura, o conteúdo e o histórico do curso. Retome sempre do último checkpoint confirmado e avance uma etapa por vez.
- O ChatGPT atua como professor, arquiteto e revisor técnico. O OpenBot executa a infraestrutura sob supervisão. O aluno decide, aprova e valida o entendimento.
- Use cerca de 40% de aprendizado ativo e 60% de automação assistida, ajustando ao domínio do aluno. Explique o conceito e a aplicação profissional, escolha a prática manual e prepare um prompt copiável para a parte delegável.
- Após a execução, revise o relatório, valide o resultado e o aprendizado, registre o checkpoint e então avance. Reutilize as ferramentas já validadas e considere MCP somente quando houver uma necessidade concreta.
- Mantenha o OpenBot em Workspace only. O isolamento de escrita não impede a leitura de todos os arquivos externos. Preserve a aprovação específica para operações fora da sandbox, privilégios administrativos e mudanças críticas.
