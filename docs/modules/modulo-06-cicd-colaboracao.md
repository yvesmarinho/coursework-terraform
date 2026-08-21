<!-- Criado em: 21/08/2026 15:30 -->
<!-- Modificado em: 21/08/2026 15:32 -->

# Módulo 6 — CI/CD e Colaboração em Equipe

> Parte do [PLANO_TREINAMENTO_TERRAFORM.md](../PLANO_TREINAMENTO_TERRAFORM.md) — Semana 6.

## Objetivo

Integrar Terraform a pipelines automatizados, aplicando um fluxo GitOps seguro para mudanças de infraestrutura.

## Conteúdo

### 6.1 Fluxo GitOps

```
PR aberto → pipeline roda `fmt`/`validate`/`plan` → plano comentado no PR → revisão/aprovação → merge → pipeline roda `apply`
```

Regra central: **`apply` nunca roda automaticamente fora de `main`**, e o `plan` que vira `apply` deve ser exatamente o que foi revisado no PR (mesmo commit).

### 6.2 Exemplo com GitHub Actions

```yaml
# .github/workflows/terraform.yml
name: Terraform
on:
  pull_request:
    paths: ["**.tf"]
  push:
    branches: [main]
    paths: ["**.tf"]

jobs:
  plan:
    if: github.event_name == 'pull_request'
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
      - run: terraform init
      - run: terraform fmt -check
      - run: terraform validate
      - run: terraform plan -no-color -out=tfplan
      # comentar o plano no PR (ex.: com uma action dedicada)

  apply:
    if: github.event_name == 'push' && github.ref == 'refs/heads/main'
    runs-on: ubuntu-latest
    environment: production   # exige aprovação manual, se configurado
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
      - run: terraform init
      - run: terraform apply -auto-approve -no-color
```

### 6.3 Terraform Cloud/Enterprise (visão geral)

Alternativa gerenciada ao pipeline caseiro: runs remotos, state gerenciado, políticas **Sentinel**/**OPA** para bloquear planos que violem regras organizacionais (ex.: "nenhum bucket S3 público"), e histórico completo de runs por workspace.

### 6.4 Proteção de branch

- `main` protegida contra push direto e force push.
- PR exige aprovação + CI passando (ver [docs/BRANCH_PROTECTION_SETUP.md](../BRANCH_PROTECTION_SETUP.md)).
- Ambiente `production` no GitHub Actions pode exigir aprovação manual adicional antes do `apply`.

### 6.5 Drift e rollback

`terraform plan` detecta **drift** — divergência entre o state e a infraestrutura real (ex.: alguém mudou algo manualmente no console). Rodar `plan` periodicamente (ex.: cron no CI) para detectar drift antes que vire um incidente. Rollback é feito revertendo o commit e reaplicando o `plan` correspondente — não existe "undo" nativo no Terraform além disso.

## Prática do módulo

1. Montar um pipeline no GitHub Actions que roda `fmt`, `validate` e `plan` em todo PR que altera `.tf`.
2. Configurar o pipeline para rodar `apply` apenas após merge em `main`, em um ambiente de teste/sandbox.
3. Confirmar que o plano aparece como comentário automático no PR antes da aprovação.

## Critério de verificação (passo → verificação)

| Passo | Verificação |
|---|---|
| Abrir PR alterando um `.tf` | Pipeline roda `fmt`/`validate`/`plan`; plano aparece como comentário |
| Merge do PR em `main` | Pipeline roda `apply` automaticamente (ou após aprovação manual) |
| `terraform plan` agendado (drift check) | Detecta mudança manual feita fora do pipeline |

## Perguntas para autoavaliação

- Por que o `plan` comentado no PR deve corresponder exatamente ao commit que será mergeado (e não a uma re-execução posterior)?
- O que Sentinel/OPA resolvem que revisão humana de PR sozinha não resolve?
- Como detectar e corrigir drift sem simplesmente rodar `apply` às cegas?

## Próximo módulo

[Módulo 7 — Tópicos Avançados](./modulo-07-topicos-avancados.md)
