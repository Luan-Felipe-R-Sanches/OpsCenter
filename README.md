# OpsCenter

Workspace local para documentar e praticar Linux Engineering, DevOps e SRE no laboratório pessoal.

| Caminho | Uso previsto |
| --- | --- |
| `ansible/inventories/lab/` | Inventário do laboratório |
| `ansible/playbooks/` | Playbooks do Ansible |
| `ansible/roles/` | Papéis reutilizáveis do Ansible |
| `proxmox/` | Materiais sobre a administração do Proxmox |
| `cloud-init/` | Configurações de inicialização de VMs |
| `scripts/` | Scripts de automação |
| `docs/` | Documentação, decisões e procedimentos |
| `reports/` | Relatórios de validação e diagnóstico |

Consulte [AGENTS.md](AGENTS.md) antes de propor alterações. Registre detalhes de arquitetura quando forem confirmados.

## Ansible no laboratório

Na raiz do workspace, crie o ambiente com um Python 3.13 compatível. Neste Mac foi usado o Python 3.13.5 já disponível. O arquivo `requirements.txt` fixa a versão do Ansible.

```sh
python3.13 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/ansible-inventory --graph
.venv/bin/ansible debian-limpo -m ansible.builtin.ping
```

Se o Python 3.13 estiver fora do `PATH`, use o caminho absoluto do interpretador no primeiro comando.

O inventário local associa o alias `debian-limpo` ao endereço de administração e ao usuário SSH do laboratório. A conexão usa a configuração, a identidade e o arquivo de chaves de host em `.ssh/` do workspace, com verificação estrita. O módulo `ansible.builtin.ping` verifica a autenticação SSH e a execução de Python no servidor. O resultado esperado é `pong`.

- [Instalação do Ansible](https://docs.ansible.com/projects/ansible/latest/installation_guide/intro_installation.html)
- [Matriz de compatibilidade do ansible-core](https://docs.ansible.com/projects/ansible/latest/reference_appendices/release_and_maintenance.html#ansible-core-support-matrix)

## Checkpoint do Curso Linux Eng

**Aula 02 — Terraform concluída pelo aluno.** O [checkpoint atual](CHECKPOINT.md) registra a avaliação, as evidências e o ponto de retomada.

**Base validada** — SSH dedicado com verificação estrita e Ansible operacional. O último teste em `debian-limpo` retornou `pong` e `changed: false`. O sistema informou hostname `debian`, Debian 13 e Python 3.13.5. Naquele diagnóstico, o QEMU Guest Agent estava instalado e inativo, e o cloud-init estava ausente.

**Checkpoint inicial** — identificar no Proxmox a VM candidata e registrar a versão do Proxmox VE, o nó, o VMID, o armazenamento, a bridge, a opção QEMU Guest Agent, a presença de unidade Cloud-Init e o ponto de recuperação disponível. A conversão em template ainda não foi iniciada neste checkpoint.

Referência para a revisão técnica: [Guia oficial do Proxmox VE, seção Cloud-Init](https://pve.proxmox.com/pve-docs/pve-admin-guide.pdf#page=236).

### VM 100 validada e procedimento do template

O diagnóstico por SSH confirmou `debian-limpo`, Debian 13, Python 3.13.5 e acesso como `usuario-lab`. O Cloud-init terminou sem erros e usou NoCloud em `/dev/sr0`. SSH e QEMU Guest Agent estão ativos, com o canal virtio presente. O IPv4 e a rota padrão vieram por DHCP, o DNS resolveu `deb.debian.org` e o locale do sistema é `pt_BR.UTF-8`. `sudo -n -l` confirmou a consulta da política de `usuario-lab` sem executar um comando privilegiado. A chave de host foi atualizada apenas no `.ssh/known_hosts` local após confronto com a impressão digital confirmada pelo console do Proxmox.

#### Passos no Proxmox após aprovação

1. No nó da VM 100, confira `pveversion`, `qm config 100`, `qm status 100` e `qm guest cmd 100 ping`. Verifique espaço no armazenamento e confirme um backup recuperável. Defina `BASE` e `TESTE` como VMIDs livres e distintos de 100. Preserve a bridge existente.
2. Crie um clone completo com `qm clone 100 "$BASE" --full 1 --name debian13-opscenter-base`. Se o Proxmox exigir desligamento da VM 100, pare e avalie restaurar um backup para outro VMID. No clone, confirme o disco de boot, a unidade Cloud-Init e uma MAC diferente da original. Configure somente o convidado com `qm set "$BASE" --onboot 0 --agent enabled=1 --ciuser usuario-lab --ipconfig0 ip=dhcp`. Confira se dados Cloud-init personalizados herdados substituem DHCP, hostname ou chaves antes de iniciar.
3. Inicie o clone de preparação com `qm start "$BASE"` e use seu console para revisar chaves autorizadas, credenciais e dados específicos da instância. Remova do clone apenas o que for confirmado como impróprio para a imagem. Confira se a geração de novas chaves de host pelo Cloud-init está habilitada. Ainda no console do clone, com autorização administrativa, faça `/var/lib/dbus/machine-id` apontar para `/etc/machine-id` e execute `cloud-init clean --logs --machine-id` e desligue-o com `systemctl poweroff`. No Proxmox, confirme `qm status "$BASE"` como parado e então execute `qm template "$BASE"`. O clone preparado não deve voltar a iniciar antes da conversão.
4. Crie o teste com `qm clone "$BASE" "$TESTE" --full 1 --name debian13-opscenter-teste`. Antes de ligar, use `qm set "$TESTE" --onboot 0 --ciuser usuario-lab --ipconfig0 ip=dhcp --sshkeys "$CHAVE_PUBLICA"`, com `CHAVE_PUBLICA` apontando para um arquivo `.pub` aprovado no nó. Revise com `qm config "$TESTE"` e inicie com `qm start "$TESTE"`. Confirme o agente com `qm guest cmd "$TESTE" ping`.
5. No console do teste, confirme `cloud-init status --wait --long` sem erros, hostname próprio, IP DHCP distinto do endereço da VM de origem, DNS funcional, `machine-id` diferente e uma chave SSH de host nova. Obtenha a chave pública de host pelo console, cadastre-a numa entrada exclusiva do teste e só então use SSH estrito e `ansible.builtin.ping` com um inventário temporário para esse clone. O teste deve retornar `pong`, com `changed: false`. Se falhar, mantenha os clones isolados e revise a causa. Desligamento, descarte ou nova tentativa ocorrem apenas nos VMIDs novos e com aprovação.

Naquele ponto, os comandos no Proxmox e o boot de teste ainda estavam pendentes. Nenhuma configuração da VM 100 ou da rede do Proxmox foi alterada nesta validação.

- [Referência oficial do comando qm](https://github.com/proxmox/pve-docs/blob/master/generated/qm.1-synopsis.adoc)
- [Cloud-init 25.1, opções de limpeza](https://docs.cloud-init.io/en/25.1/reference/cli.html#clean)

#### Checkpoint dos VMIDs 9000 e 9001

A identidade SSH do nó Proxmox foi validada. O nó recusou a chave dedicada para `root`; o acesso administrativo ainda depende de autorizar o arquivo público já presente no nó. A disponibilidade dos IDs 9000 e 9001, o espaço e o backup recuperável continuam pendentes de verificação. A VM 100 permanece preservada; nenhuma operação de clonagem foi executada.

Após liberar o acesso e confirmar os pré-requisitos, use 9000 como template e 9001 como clone de teste, apenas se os dois IDs estiverem livres. No console do clone 9000, o comando aprovado para a limpeza antes do desligamento definitivo é `cloud-init clean --logs --machine-id`. Mantenha as bridges existentes e a verificação estrita de SSH. Compare hostname, IP, MAC, machine-id e chave de host do 9001 com os da VM 100, além de verificar Cloud-init e `ansible.builtin.ping`.

**Diagnóstico do nó Proxmox** — o SSH aceita Ed25519 para `root`, mas a chave dedicada estava apenas no arquivo público de origem. As chaves autorizadas do diagnóstico não incluíam a chave do OpsCenter. O primeiro arquivo autorizado aponta para o armazenamento compartilhado do Proxmox. A correção proposta é usar o segundo arquivo já configurado no SSH, `/root/.ssh/authorized_keys2`, desde que seja local, com a opção `restrict` na chave. Isso preserva o arquivo compartilhado e a verificação estrita do host.

**Pré-requisitos da clonagem** — o diagnóstico mostrou a VM 100 em execução e cerca de 345 GiB livres no `local-lvm`, suficientes em capacidade nominal para dois discos de 32 GiB. Os IDs 9000 e 9001 não aparecem na listagem do nó, mas ainda precisam ser conferidos no cluster. O diagnóstico não comprovou um backup recuperável. Antes do primeiro boot do 9000, revise também o domínio de busca DNS herdado e confirme que pertence ao laboratório. Se for inadequado, corrija apenas o parâmetro Cloud-Init do 9000. A VM 100, a bridge e o arquivo compartilhado de autorização não devem ser alterados.

Nesse checkpoint intermediário, o template 9000 e o clone 9001 ainda não tinham sido criados. Terraform dependia da validação do clone.

#### Resultado final do template e do clone de teste

- **VM 100 `debian-limpo`** — permaneceu em execução, com a configuração preservada. Seu backup em modo snapshot foi registrado no storage de backup do laboratório. O arquivo foi validado com `zstd -t`, `vma verify` e leitura da configuração arquivada. Não houve teste de restauração.
- **Template 9000 `template-debian13`** — baseado em clone completo. O primeiro teste revelou reutilização do machine-id por um arquivo regular do D-Bus. A imagem foi corrigida para usar um link a `/etc/machine-id`, executar a limpeza do Cloud-init e regenerar as chaves SSH de host no primeiro boot. Os discos anteriores ficaram desanexados para reversão. A VM 100 e a bridge `vmbr0` foram preservadas.
- **Clone 9001** — `debian13-opscenter-teste`, IP por DHCP e MAC distintos dos da VM de origem. O boot a partir do disco-base corrigido produziu machine-id e chave Ed25519 diferentes dos da VM 100. DHCP, DNS, QEMU Guest Agent, SSH estrito e sudo (execução sem senha) foram validados. Cloud-init NoCloud concluiu com aviso de depreciação do campo `user`. O Ansible respondeu `pong` com `changed: false`.
- **Checkpoint da Aula 02** — use o template 9000 como origem para modelar um novo clone em Terraform. Revise o que o `terraform plan` pretende criar antes de aplicar. O clone 9001 fica no grupo `lab_test`. Se o DHCP mudar seu IP, atualize a entrada no inventário e a configuração SSH local, mantendo a validação da chave de host.

- [Debian 13, geração do machine-id](https://manpages.debian.org/trixie/systemd/machine-id.5.en.html)
- [Cloud-init 25.1, estados e avisos](https://docs.cloud-init.io/en/25.1/howto/status.html)

#### Autenticação Terraform no laboratório

A partir da raiz do OpsCenter, carregue o ambiente local da aula:

```sh
. ./scripts/terraform-env.sh
terraform version
```

O script coloca o Terraform local no `PATH` da sessão e carrega `PROXMOX_VE_ENDPOINT` e `PROXMOX_VE_API_TOKEN` de arquivos privados em `secrets/`. O carregador exige os dois arquivos legíveis, com valores preenchidos. O arquivo do token usa modo `0600`. Mantenha o binário, o cache, o segredo, o estado e os planos fora do Git. Para salvar um plano localmente, use a extensão `.tfplan`.

**TLS** — a CA pública foi obtida por SSH com a chave de host validada. O certificado do nó tem o IP usado pela API no SAN, e a cadeia e a validade foram verificadas. O binário macOS do provider `bpg/proxmox` 0.123.1 usa o verificador do sistema. A CA foi adicionada com aprovação apenas ao Keychain de login, com política SSL restrita ao IP da API. Para outros clientes, use a CA pública local se o cliente aceitar um arquivo de confiança próprio.

**Conta e token** — Use uma conta dedicada e um token com expiração e separação de privilégios. Nos exemplos, a conta é `terraform-lab@pve` e o identificador do token é `token-lab`. A tabela exemplifica a configuração validada, sem propagação. Adapte os VMIDs, o storage e a bridge ao seu laboratório. A API confirmou a interseção efetiva.

| Escopo | Privilégios efetivos | Finalidade |
| --- | --- | --- |
| `/vms/9000` | `VM.Audit`, `VM.Clone` | Ler e clonar o template |
| `/vms/9002` | `VM.Allocate`, `VM.Audit`, `VM.Config.Cloudinit`, `VM.Config.Options`, `VM.GuestAgent.Audit`, `VM.PowerMgmt` | Criar e gerenciar o clone da aula, com hardware e rede herdados |
| `/storage/local-lvm` | `Datastore.Audit`, `Datastore.AllocateSpace` | Ler o storage e alocar espaço |
| `/sdn/zones/localnetwork/vmbr0` | `SDN.Use` | Usar a bridge existente no clone |

**Validação** — o provider 0.123.1 leu o Proxmox 9.1.1 e o template `9000` em um plano isolado de leitura. A API respondeu com TLS validado para versão, configuração do template, storage e permissões. As leituras de configuração das VMs `100` e `9001` retornaram HTTP 403. O VMID `9002` estava livre. Esse teste preliminar verificou a leitura da API antes da prática do aluno.

**Revogação** — no console ou com uma conta administrativa independente, remova as ACLs dos quatro escopos para o token e execute `pveum user token remove terraform-lab@pve token-lab`. Na sessão local, execute `unset PROXMOX_VE_API_TOKEN PROXMOX_VE_ENDPOINT` e apague a cópia privada do token revogado. Após confirmar acesso administrativo pelo console, foi removida somente a entrada SSH temporária em `/root/.ssh/authorized_keys2`. O teste seguinte confirmou a recusa da chave para root e o acesso do Terraform pela API. O fluxo de clonagem do template usa a API e não depende do SSH root.

- [Provider bpg/proxmox 0.123.1](https://github.com/bpg/terraform-provider-proxmox/blob/v0.123.1/docs/index.md)
- [Permissões e tokens no Proxmox](https://github.com/proxmox/pve-docs/blob/master/pveum.adoc)
- [Certificados no Proxmox](https://github.com/proxmox/pve-docs/blob/master/certificate-management.adoc)

## Aula 02 — Terraform básico no Proxmox

O laboratório em [terraform/labs/02-basic](terraform/labs/02-basic) modela uma única VM Debian como clone completo de um template existente. O Terraform 1.17.3 usa o provider `bpg/proxmox` 0.123.1 pela API com TLS, sem SSH administrativo. O módulo declara CPU, memória e VMID por variáveis, mantém o storage e o template como referências do exercício e expõe nome, VMID e endereços IPv4 como outputs. O template 9000 e o destino 9002 são os IDs didáticos da prática. Confira nó, storage, VMID livre e escopo da ACL no seu laboratório antes de planejar.

```mermaid
flowchart LR
    TF["Terraform local"] -->|"API HTTPS + token"| PVE["Proxmox VE"]
    PVE -->|"clone completo"| VM["VM Debian da aula"]
    BASE["Template Debian 13"] --> VM
    VM -->|"nome, VMID e IPs"| OUT["Outputs e state local"]
```

### Reprodução supervisionada

1. Na raiz, carregue `. ./scripts/terraform-env.sh`. Em `terraform/labs/02-basic`, substitua `pve-exemplo` em `main.tf` pelo nome do seu nó. Copie `terraform.tfvars.example` para `terraform.tfvars` somente se ainda não houver um arquivo local. Ajuste os valores e use `terraform init -lockfile=readonly` se o provider ainda não estiver instalado.
2. Execute `terraform fmt -check` e `terraform validate`. Em seguida, rode `terraform plan -out=vm.tfplan` e confirme uma única criação, sem alterações ou destruições de VMs existentes.
3. Depois da aprovação do plano, o aluno pode usar `terraform apply vm.tfplan`. Um novo `terraform plan` com as mesmas entradas deve indicar ausência de mudanças. Após ajustar CPU e memória, gere outro plano, revise o alvo e confirme no Debian com `nproc` e `free -h`. Consulte os outputs com `terraform output -json`.
4. Para encerrar o exercício, revise `terraform plan -destroy -out=destroy.tfplan` e confirme que só a VM da aula será removida antes de aplicar esse plano. Confira `terraform state list` e gere um novo plano para confirmar que o módulo propõe novamente uma criação. Se um redimensionamento falhar, restaure os valores anteriores e revise um plano novo antes de aplicar a reversão.

### Evidências, troubleshooting e segurança

- **Confirmado pelo aluno:** criação da VM 9002 a partir do template 9000, idempotência, redimensionamento para 4 vCPUs e 2048 MiB, `nproc` com 4 e `free -h` com 1,9 GiB. Variáveis locais e outputs em JSON foram usados. O aluno destruiu a VM 9002 de forma controlada, confirmou o state vazio e obteve um plano novo com uma única criação.
- **Validado localmente no encerramento:** `terraform fmt -check` e `terraform validate -json` passaram com o provider já instalado. O lockfile permaneceu intacto. Nenhum plano, provisionamento ou acesso remoto foi executado nesta revisão.
- **`Saved plan is stale`:** o state mudou depois que o plano foi salvo. Gere e revise outro plano para a mesma operação antes de reaplicar. O state é o registro que associa a configuração ao recurso, e sua edição manual não resolve a divergência.
- **Permissões:** ao reproduzir ajustes de CPU e RAM, confirme `VM.Config.CPU` e `VM.Config.Memory` no VMID do exercício, além das permissões de clonagem e leitura. A revisão local não inspecionou as ACLs atuais.
- Mantenha o TLS ativo e use o token dedicado. Guarde `terraform.tfvars`, credenciais, state, backups e planos fora do Git. Use a extensão `.tfplan` nos planos salvos. A saída JSON pode conter dados do ambiente. Compartilhe exemplos sanitizados e versione `.terraform.lock.hcl`.

- [Validação do Terraform](https://developer.hashicorp.com/terraform/cli/commands/validate)
- [Planos do Terraform](https://developer.hashicorp.com/terraform/cli/commands/plan)
- [Dados sensíveis no Terraform](https://developer.hashicorp.com/terraform/language/manage-sensitive-data)
