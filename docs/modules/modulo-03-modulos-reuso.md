<!-- Criado em: 21/08/2026 15:30 -->
<!-- Modificado em: 21/08/2026 15:31 -->

# Módulo 3 — Módulos e Reuso

> Parte do [PLANO_TREINAMENTO_TERRAFORM.md](../PLANO_TREINAMENTO_TERRAFORM.md) — Semana 3.

## Objetivo

Estruturar código Terraform reutilizável e modular, aplicando o mesmo módulo a múltiplos ambientes sem duplicação.

## Conteúdo

### 3.1 Anatomia de um módulo

Um módulo é qualquer diretório com arquivos `.tf`. Por convenção:

```
modules/s3-bucket/
├── main.tf        # recursos
├── variables.tf    # entradas do módulo
├── outputs.tf       # saídas do módulo
└── versions.tf        # versões exigidas
```

O diretório raiz do projeto (onde você roda `terraform apply`) é o **módulo raiz**; qualquer diretório referenciado via `module` é um **módulo filho**.

### 3.2 Módulos locais vs Registry

```hcl
# Módulo local
module "bucket" {
  source = "../modules/s3-bucket"

  bucket_name = "meu-bucket-dev"
}

# Módulo do Terraform Registry
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.0"

  name = "minha-vpc"
  cidr = "10.0.0.0/16"
}
```

Módulos do Registry (`terraform-aws-modules/*`, etc.) são mantidos pela comunidade/parceiros e cobrem casos complexos (VPC, EKS, RDS) — preferíveis a reescrever do zero para padrões comuns.

### 3.3 Versionamento de módulos

- Módulos locais: sem `version` (sempre a versão no disco).
- Módulos do Registry: fixar `version` com constraint (`~> 5.0`) para evitar mudanças inesperadas.
- Módulos em Git: `source = "git::https://example.com/modules.git//s3-bucket?ref=v1.2.0"`.

### 3.4 Composição de módulos

Um módulo pode instanciar outros módulos internamente (module dentro de module), formando camadas de abstração — ex.: um módulo `webapp` que internamente usa `vpc`, `ecs-service` e `alb`.

### 3.5 Convenções de organização

```
projeto/
├── modules/
│   ├── s3-bucket/
│   └── webapp/
└── envs/
    ├── dev/
    │   └── main.tf     # instancia modules/webapp com vars de dev
    └── staging/
        └── main.tf     # instancia modules/webapp com vars de staging
```

## Prática do módulo

1. Extrair o recurso `aws_s3_bucket` do [Módulo 1](./modulo-01-fundamentos.md)/[Módulo 2](./modulo-02-variaveis-state.md) para `modules/s3-bucket/` (com `variables.tf` parametrizando `bucket_name`, `environment` e tags).
2. Criar `envs/dev/main.tf` e `envs/staging/main.tf`, cada um instanciando `modules/s3-bucket` com variáveis próprias.
3. Rodar `terraform plan` em cada ambiente e confirmar que o código do módulo não se repete.

## Critério de verificação (passo → verificação)

| Passo | Verificação |
|---|---|
| `terraform plan` em `envs/dev` | Gera plano coerente usando `modules/s3-bucket` |
| `terraform plan` em `envs/staging` | Mesmo módulo, valores diferentes (`bucket_name`, tags) |
| Alterar `modules/s3-bucket/main.tf` | Mudança se reflete em ambos os ambientes no próximo `plan` |
| `grep -r aws_s3_bucket envs/` | Recurso declarado uma única vez (em `modules/`), não duplicado por ambiente |

## Perguntas para autoavaliação

- Quando vale a pena extrair um recurso para um módulo, versus deixá-lo direto no módulo raiz?
- O que muda no state ao mover um recurso para dentro de um módulo (`terraform state mv`)?
- Por que fixar `version` em módulos do Registry, mas não em módulos locais?

## Próximo módulo

[Módulo 4 — Múltiplos Ambientes e Workspaces](./modulo-04-ambientes-workspaces.md)
