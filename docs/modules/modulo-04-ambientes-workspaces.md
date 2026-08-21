<!-- Criado em: 21/08/2026 15:30 -->
<!-- Modificado em: 21/08/2026 15:31 -->

# Módulo 4 — Múltiplos Ambientes e Workspaces

> Parte do [PLANO_TREINAMENTO_TERRAFORM.md](../PLANO_TREINAMENTO_TERRAFORM.md) — Semana 4.

## Objetivo

Gerenciar dev/staging/prod de forma segura, comparando as duas estratégias principais de isolamento entre ambientes.

## Conteúdo

### 4.1 Diretórios separados vs `terraform workspace`

**Diretórios separados** (`envs/dev`, `envs/staging`, `envs/prod`):

- Isolamento total: cada ambiente tem seu próprio state, backend e (potencialmente) versão do código.
- Mais explícito e seguro contra erro humano (difícil aplicar em prod por engano).
- Mais arquivos para manter em sincronia.

**Workspaces** (`terraform workspace new dev`):

- Mesmo código, state separado por workspace, mesmo backend.
- Menos duplicação de arquivos, mas mais fácil aplicar no workspace errado por engano (`terraform workspace show` antes de todo `apply`).
- Acessível via `terraform.workspace` dentro do código:

```hcl
resource "aws_s3_bucket" "exemplo" {
  bucket = "meu-bucket-${terraform.workspace}"
}
```

### 4.2 Prós e contras

| | Diretórios | Workspaces |
|---|---|---|
| Isolamento | Total (backend, código podem divergir) | Parcial (mesmo código, state separado) |
| Risco de erro humano | Menor | Maior (fácil esquecer o workspace ativo) |
| Duplicação | Maior (arquivos por ambiente) | Menor |
| Uso recomendado | Prod crítico, ambientes muito distintos | Ambientes efêmeros/similares (ex.: PR previews) |

### 4.3 Arquivos `.tfvars` por ambiente

```
envs/
├── dev.tfvars
├── staging.tfvars
└── prod.tfvars
```

```bash
terraform plan -var-file=envs/dev.tfvars
```

### 4.4 Terragrunt (menção)

`terragrunt` é uma camada opcional sobre o Terraform para reduzir duplicação entre ambientes (DRY em backends e variáveis). Não faz parte do escopo obrigatório deste treinamento — mencionado como alternativa avançada para quem já domina Terraform puro.

## Prática do módulo

1. Montar a estrutura `envs/dev`, `envs/staging`, `envs/prod`, cada uma consumindo o módulo criado no [Módulo 3](./modulo-03-modulos-reuso.md).
2. Criar `envs/dev.tfvars`, `envs/staging.tfvars`, `envs/prod.tfvars` com valores distintos (ex.: `bucket_name`, `environment`).
3. Rodar `terraform plan -var-file=envs/dev.tfvars` e confirmar que apenas o ambiente `dev` é afetado.

## Critério de verificação (passo → verificação)

| Passo | Verificação |
|---|---|
| `terraform plan -var-file=envs/dev.tfvars` | Plano coerente, sem referências a staging/prod |
| `terraform workspace show` (se usando workspaces) | Confirma o workspace ativo antes de qualquer `apply` |
| Aplicar em `dev` | Recursos de `staging`/`prod` permanecem inalterados |

## Perguntas para autoavaliação

- Em qual cenário workspaces são uma armadilha (ex.: prod com configuração muito distinta de dev)?
- Como evitar aplicar mudanças no ambiente errado por engano, na prática (revisão de PR, `-var-file` explícito, aliases de shell)?
- Terragrunt resolve duplicação de backend/variáveis — que problema ele **não** resolve?

## Próximo módulo

[Módulo 5 — Qualidade, Segurança e Boas Práticas](./modulo-05-qualidade-seguranca.md)
