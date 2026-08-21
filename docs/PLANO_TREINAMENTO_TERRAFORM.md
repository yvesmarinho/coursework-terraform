<!-- Criado em: 19/08/2026 12:30 -->
<!-- Modificado em: 21/08/2026 15:33 -->

# Plano de Treinamento — Terraform

## Objetivo

Capacitar o profissional a projetar, escrever, revisar e operar infraestrutura como código (IaC) com Terraform, do nível básico até práticas avançadas de produção (módulos, state remoto, múltiplos ambientes, integração com CI/CD e providers de nuvem).

## Pré-requisitos

- Conhecimento básico de linha de comando Linux (bash).
- Noções de rede (VPC, subnets, DNS, firewall).
- Conta em ao menos um provedor de nuvem (AWS, Azure ou GCP) — pode usar tier gratuito.
- Git instalado e conta no GitHub.
- Editor de código (VS Code recomendado, com extensão HashiCorp Terraform).

## Ferramentas necessárias

- `terraform` (via `tfenv` ou instalação direta — fixar versão no projeto)
- `tflint` (lint)
- `terraform fmt` / `terraform validate` (nativos)
- `checkov` ou `tfsec` (análise de segurança estática)
- `pre-commit` com hooks de Terraform
- Provider de nuvem configurado (`aws configure`, `az login` ou `gcloud auth login`)

---

## Módulo 1 — Fundamentos (semana 1)

**Objetivo:** entender o que é IaC e o modelo declarativo do Terraform.

- O que é Infrastructure as Code; Terraform vs Ansible vs CloudFormation/Pulumi.
- Instalação e versionamento (`tfenv`).
- Estrutura básica: `provider`, `resource`, `data`, `variable`, `output`.
- Fluxo de trabalho: `init` → `plan` → `apply` → `destroy`.
- HCL (HashiCorp Configuration Language): sintaxe, tipos, expressões.

**Prática:** provisionar um recurso simples (ex.: bucket S3 ou VM básica) e destruí-lo.

**Verificação:** `terraform plan` sem erros; `terraform apply` cria o recurso; `terraform destroy` remove sem resíduos.

---

## Módulo 2 — Variáveis, Outputs e State (semana 2)

**Objetivo:** dominar parametrização e o arquivo de estado.

- Tipos de variáveis (`string`, `number`, `bool`, `list`, `map`, `object`), validação (`validation` block).
- `terraform.tfvars`, variáveis de ambiente (`TF_VAR_*`), precedência.
- Outputs e `sensitive = true`.
- O que é o `terraform.tfstate`; por que nunca commitar em texto puro com segredos.
- **State remoto**: backend S3 + DynamoDB (lock), Azure Storage, GCS ou Terraform Cloud.
- Comandos de state: `terraform state list`, `show`, `mv`, `rm`, `import`.

**Prática:** migrar state local para backend remoto com locking; importar um recurso já existente na nuvem.

**Verificação:** `terraform state list` reflete o backend remoto; dois `apply` simultâneos são bloqueados pelo lock.

---

## Módulo 3 — Módulos e Reuso (semana 3)

**Objetivo:** estruturar código reutilizável e modular.

- Anatomia de um módulo (`main.tf`, `variables.tf`, `outputs.tf`, `versions.tf`).
- Módulos locais vs Registry (`terraform-aws-modules/*` etc.).
- Versionamento de módulos (`source`, `version`).
- Composição de módulos (module dentro de module).
- Convenções de nomenclatura e organização de diretórios (`modules/`, `envs/`).

**Prática:** extrair a infraestrutura do Módulo 1/2 para um módulo reutilizável, parametrizado por ambiente.

**Verificação:** o mesmo módulo é instanciado para `dev` e `staging` com variáveis diferentes, sem duplicação de código.

---

## Módulo 4 — Múltiplos Ambientes e Workspaces (semana 4)

**Objetivo:** gerenciar dev/staging/prod de forma segura.

- Estratégias: diretórios separados por ambiente vs `terraform workspace`.
- Prós/contras de workspaces (compartilham código, state separado) vs diretórios (isolamento total).
- Arquivos `.tfvars` por ambiente.
- Uso de `terragrunt` (opcional, para reduzir duplicação — mencionar como alternativa avançada).

**Prática:** montar estrutura `envs/dev`, `envs/staging`, `envs/prod` consumindo os mesmos módulos.

**Verificação:** `terraform plan -var-file=envs/dev.tfvars` gera plano coerente sem afetar outros ambientes.

---

## Módulo 5 — Qualidade, Segurança e Boas Práticas (semana 5)

**Objetivo:** aplicar disciplina de engenharia ao código Terraform.

- `terraform fmt`, `terraform validate`.
- Lint com `tflint` (regras de provider).
- Análise de segurança estática: `tfsec` ou `checkov`.
- Gestão de segredos: nunca hardcode; usar Vault, AWS Secrets Manager, SSM Parameter Store ou variáveis de CI protegidas.
- `.gitignore` para `.terraform/`, `*.tfstate`, `*.tfvars` com dados sensíveis.
- Pre-commit hooks (`pre-commit-terraform`) incluindo GitGuardian/`ggshield` para secrets.
- Convenções de tagging de recursos (custo, ambiente, owner).

**Prática:** configurar `.pre-commit-config.yaml` com fmt, validate, tflint, tfsec e ggshield; rodar em um repositório de teste.

**Verificação:** commit com recurso sem tags obrigatórias ou com secret hardcoded é bloqueado pelo hook.

---

## Módulo 6 — CI/CD e Colaboração em Equipe (semana 6)

**Objetivo:** integrar Terraform a pipelines automatizados.

- Fluxo GitOps: PR → `plan` automatizado como comentário → aprovação → merge → `apply`.
- Exemplo com GitHub Actions (`hashicorp/setup-terraform`).
- Terraform Cloud/Enterprise: runs remotos, políticas Sentinel/OPA (visão geral).
- Estratégias de aprovação e proteção de branch para mudanças de infraestrutura.
- Rollback e correção de drift (`terraform plan` detectando divergência manual).

**Prática:** montar pipeline simples no GitHub Actions que roda `fmt`, `validate`, `plan` em PR e `apply` após merge em `main` (ambiente de teste/sandbox).

**Verificação:** PR exibe plano como comentário automático; `apply` só ocorre após merge revisado.

---

## Módulo 7 — Tópicos Avançados (semana 7+)

**Objetivo:** aprofundar em cenários de produção real.

- `for_each` vs `count` — quando usar cada um.
- `dynamic` blocks para blocos repetidos condicionalmente.
- Funções built-in relevantes (`lookup`, `merge`, `try`, `coalesce`, `templatefile`).
- Gerenciamento de dependências (`depends_on`, dependências implícitas).
- Provisioners (`local-exec`, `remote-exec`) — quando evitar, alternativas (cloud-init, user_data).
- Multi-provider / multi-região no mesmo state.
- Estratégias de migração/refatoração de state em produção sem downtime.
- Testes de infraestrutura: `terraform test` (nativo, HCL) ou Terratest (Go).

**Prática final (capstone):** projetar e implementar a infraestrutura completa de um projeto real (ex.: VPC + rede + compute + banco de dados + observabilidade) usando módulos, múltiplos ambientes, pipeline CI/CD e testes automatizados.

**Verificação:** `terraform test` (ou Terratest) passando; pipeline completo do PR ao apply funcionando fim a fim; documentação da arquitetura em `docs/architecture/overview.md`.

---

## Cronograma resumido

| Semana | Módulo | Entregável | Material |
|---|---|---|---|
| 1 | Fundamentos | Recurso simples provisionado/destruído | [modulo-01-fundamentos.md](modules/modulo-01-fundamentos.md) |
| 2 | Variáveis, Outputs, State | State remoto com lock configurado | [modulo-02-variaveis-state.md](modules/modulo-02-variaveis-state.md) |
| 3 | Módulos | Módulo reutilizável entre 2 ambientes | [modulo-03-modulos-reuso.md](modules/modulo-03-modulos-reuso.md) |
| 4 | Ambientes/Workspaces | Estrutura dev/staging/prod | [modulo-04-ambientes-workspaces.md](modules/modulo-04-ambientes-workspaces.md) |
| 5 | Qualidade e Segurança | Pre-commit com lint + security scan | [modulo-05-qualidade-seguranca.md](modules/modulo-05-qualidade-seguranca.md) |
| 6 | CI/CD | Pipeline GitHub Actions plan/apply | [modulo-06-cicd-colaboracao.md](modules/modulo-06-cicd-colaboracao.md) |
| 7+ | Avançado | Projeto capstone completo | [modulo-07-topicos-avancados.md](modules/modulo-07-topicos-avancados.md) |

## Recursos de referência

- Documentação oficial: developer.hashicorp.com/terraform
- Terraform Registry (providers e módulos): registry.terraform.io
- Terraform Best Practices (comunidade): www.terraform-best-practices.com
- Learn HashiCorp (tutoriais oficiais)

## Critérios de conclusão do treinamento

- Todos os módulos com prática e verificação concluídas.
- Capstone funcional, versionado em repositório Git com pipeline CI/CD ativo.
- Checklist de segurança (sem secrets em texto puro, backend remoto com lock, scans passando) validado.
