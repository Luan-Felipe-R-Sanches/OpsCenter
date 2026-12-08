# Checkpoint — Curso Linux Eng

- **Metodologia:** Linux Engineer High-Yield V4.
- **Aula 02 — Terraform básico:** concluída e validada pelo aluno.
- **Avaliação informada:** Terraform **3/5** e revisão Linux **7/10**.

O aluno provisionou a VM de teste a partir do template Debian 13, comprovou idempotência, redimensionou CPU e RAM e validou o resultado no convidado. Praticou variáveis, outputs em JSON e destruição controlada. O exercício terminou com state vazio e um plano novo prevendo uma criação, segundo o aluno. A revisão local confirmou formatação e validade da configuração sem executar operações no Proxmox.

**Conhecimentos a fixar:** distinguir configuração, state e plano salvo. Explicar por que um plano se torna obsoleto após alterações no state e como revisar com segurança o alvo de um redimensionamento ou uma destruição.

**Próximo passo:** revisar o diff do encerramento da Aula 02 e aguardar a próxima atividade do curso. O procedimento e as evidências estão no [README](README.md#aula-02--terraform-básico-no-proxmox).
