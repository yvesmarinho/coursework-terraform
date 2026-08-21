<!-- Criado em: 21/08/2026 15:30 -->
<!-- Modificado em: 21/08/2026 15:31 -->

# Módulo 5 — Qualidade, Segurança e Boas Práticas

> Parte do [PLANO_TREINAMENTO_TERRAFORM.md](../PLANO_TREINAMENTO_TERRAFORM.md) — Semana 5.

## Objetivo

Aplicar disciplina de engenharia ao código Terraform: formatação, lint, análise de segurança estática e gestão de segredos.

## Conteúdo

### 5.1 Ferramentas nativas

```bash
terraform fmt -recursive     # formata todo o código
terraform validate           # valida sintaxe e referências
```

### 5.2 Lint com `tflint`

`tflint` detecta problemas que `terraform validate` não pega: nomes de tipos de instância inválidos, argumentos obsoletos, convenções de provider.

```bash
tflint --init      # instala plugins de provider (ex.: aws)
tflint
```

### 5.3 Análise de segurança estática

`tfsec` ou `checkov` escaneiam o código em busca de configurações inseguras (bucket público, criptografia ausente, security group aberto para `0.0.0.0/0`, etc.):

```bash
tfsec .
# ou
checkov -d .
```

### 5.4 Gestão de segredos

- **Nunca** hardcodar segredos em `.tf`/`.tfvars`.
- Usar um gerenciador dedicado: HashiCorp Vault, AWS Secrets Manager, SSM Parameter Store, ou variáveis de CI protegidas (secrets do GitHub Actions).
- Referenciar via `data` source, nunca copiar o valor para dentro do código:

```hcl
data "aws_secretsmanager_secret_version" "db" {
  secret_id = "prod/db/password"
}
```

### 5.5 `.gitignore` para Terraform

```gitignore
.terraform/
*.tfstate
*.tfstate.*
*.tfvars
crash.log
override.tf
override.tf.json
```

> Este repositório já aplica essas regras — ver [.gitignore](../../.gitignore).

### 5.6 Pre-commit hooks

`pre-commit-terraform` automatiza `fmt`, `validate`, `tflint` e `tfsec`/`checkov` antes de cada commit. Combinado com **GitGuardian** (`ggshield secret scan pre-commit`), bloqueia commits com segredos antes que cheguem ao histórico do Git.

```yaml
# .pre-commit-config.yaml (exemplo)
repos:
  - repo: https://github.com/antonbabenko/pre-commit-terraform
    rev: v1.96.1
    hooks:
      - id: terraform_fmt
      - id: terraform_validate
      - id: terraform_tflint
      - id: terraform_tfsec
```

### 5.7 Tagging de recursos

Convenção mínima de tags para custo, ambiente e responsável:

```hcl
tags = {
  Ambiente = var.environment
  Owner    = "time-plataforma"
  Projeto  = "coursework-terraform"
}
```

## Prática do módulo

1. Configurar `.pre-commit-config.yaml` com `fmt`, `validate`, `tflint`, `tfsec` e `ggshield`.
2. Rodar `pre-commit install` e tentar commitar um recurso sem tags obrigatórias — confirmar que o hook bloqueia.
3. Introduzir propositalmente um secret hardcoded em um `.tf` de teste e confirmar que `ggshield` bloqueia o commit.

## Critério de verificação (passo → verificação)

| Passo | Verificação |
|---|---|
| `pre-commit run --all-files` | `fmt`, `validate`, `tflint` passam sem erros |
| Commit com recurso sem tags obrigatórias | Hook bloqueia o commit |
| Commit com secret hardcoded | `ggshield` bloqueia o commit |
| `tfsec .` / `checkov -d .` | Sem findings críticos não justificados |

## Perguntas para autoavaliação

- Qual a diferença entre o que `terraform validate` verifica e o que `tflint`/`tfsec` verificam?
- Por que segredo em `.tfvars` versionado é um problema mesmo que o arquivo seja depois removido do repositório?
- Quando um finding do `tfsec`/`checkov` deve ser suprimido explicitamente em vez de corrigido?

## Próximo módulo

[Módulo 6 — CI/CD e Colaboração em Equipe](./modulo-06-cicd-colaboracao.md)
