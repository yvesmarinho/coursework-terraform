<!-- Criado em: 21/08/2026 00:00 -->
<!-- Modificado em: 21/08/2026 15:33 -->

# Módulo 1 — Fundamentos do Terraform

> Parte do [PLANO_TREINAMENTO_TERRAFORM.md](../PLANO_TREINAMENTO_TERRAFORM.md) — Semana 1.

## Objetivo

Entender o que é Infrastructure as Code (IaC), o modelo declarativo do Terraform, e executar o primeiro ciclo completo `init → plan → apply → destroy`.

## Conteúdo

### 1.1 O que é Infrastructure as Code

- Definição: descrever infraestrutura (redes, servidores, bancos, permissões) em arquivos de texto versionáveis, em vez de criá-la manualmente em consoles.
- Benefícios: reprodutibilidade, revisão via Pull Request, histórico de mudanças (git), redução de erro humano, ambientes idênticos (dev/staging/prod).
- Modelo **declarativo** (Terraform) vs **imperativo** (scripts shell): você descreve o *estado desejado*, e a ferramenta calcula os passos para chegar lá.

### 1.2 Terraform vs outras ferramentas

| Ferramenta | Modelo | Foco principal |
|---|---|---|
| Terraform | Declarativo | Provisionamento de infraestrutura (multi-cloud) |
| Ansible | Imperativo/declarativo | Configuração de servidores (config management) |
| CloudFormation | Declarativo | Provisionamento, exclusivo AWS |
| Pulumi | Declarativo (via linguagem de programação) | Provisionamento multi-cloud com linguagens de propósito geral |

Terraform se destaca por ser multi-cloud (via *providers*) e ter um ecossistema maduro de módulos reutilizáveis (Terraform Registry).

### 1.3 Instalação e versionamento

Usar `tfenv` para gerenciar múltiplas versões do Terraform por projeto (evita divergência entre máquinas/CI):

```bash
tfenv install 1.9.0
tfenv use 1.9.0
terraform version
```

Fixar a versão no projeto criando `.terraform-version` na raiz:

```bash
echo "1.9.0" > .terraform-version
```

E declarar a versão mínima exigida no próprio código (ver `versions.tf` na seção 1.6).

### 1.4 Estrutura básica de um arquivo `.tf`

Os blocos fundamentais do HCL (HashiCorp Configuration Language):

- **`terraform`**: configura a própria ferramenta (versão exigida, backend de state, providers exigidos).
- **`provider`**: configura o plugin que fala com a API da nuvem (AWS, Azure, GCP, etc.).
- **`resource`**: declara um recurso a ser criado/gerenciado (ex.: uma VM, um bucket).
- **`data`**: consulta informação já existente na nuvem (não cria nada, apenas lê).
- **`variable`**: parâmetro de entrada configurável.
- **`output`**: valor exposto após o `apply` (ex.: IP público criado).

### 1.5 Fluxo de trabalho

```
terraform init      # baixa providers/módulos, configura backend
terraform plan       # calcula e exibe as mudanças (sem aplicar)
terraform apply       # aplica as mudanças (pede confirmação)
terraform destroy      # remove todos os recursos gerenciados
```

Regra de ouro: **nunca rodar `apply` sem antes revisar o `plan`**.

### 1.6 Exemplo prático — primeiro recurso

Estrutura de diretório sugerida para este exercício:

```
modulo-01-exemplo/
├── versions.tf
├── providers.tf
├── main.tf
├── variables.tf
└── outputs.tf
```

`versions.tf` — fixa versões do Terraform e do provider:

```hcl
terraform {
  required_version = ">= 1.9.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
```

`providers.tf` — configura o provider (exemplo com AWS; adaptar para Azure/GCP conforme a nuvem disponível):

```hcl
provider "aws" {
  region = var.aws_region
}
```

`variables.tf`:

```hcl
variable "aws_region" {
  description = "Região AWS onde os recursos serão criados"
  type        = string
  default     = "us-east-1"
}

variable "bucket_name" {
  description = "Nome único do bucket S3 de exemplo"
  type        = string
}
```

`main.tf` — recurso simples (bucket S3):

```hcl
resource "aws_s3_bucket" "exemplo" {
  bucket = var.bucket_name

  tags = {
    Ambiente = "treinamento"
    Modulo   = "01-fundamentos"
  }
}
```

`outputs.tf`:

```hcl
output "bucket_arn" {
  description = "ARN do bucket criado"
  value       = aws_s3_bucket.exemplo.arn
}
```

### 1.7 Executando o ciclo completo

```bash
cd <raiz-do-repositório>/modulo-01-exemplo

terraform init
terraform plan -var="bucket_name=meu-bucket-treinamento-unico"
terraform apply -var="bucket_name=meu-bucket-treinamento-unico"
```

Verificar no console da AWS (ou via CLI `aws s3 ls`) que o bucket foi criado.

Ao terminar o exercício, destruir para não gerar custo:

```bash
terraform destroy -var="bucket_name=meu-bucket-treinamento-unico"
```

## Prática do módulo

1. Instalar `tfenv` e fixar a versão do Terraform no projeto.
2. Criar a estrutura de arquivos da seção 1.6.
3. Executar `init`, `plan`, `apply` e confirmar a criação do recurso na nuvem.
4. Executar `destroy` e confirmar que o recurso foi removido sem resíduos.

## Critério de verificação (passo → verificação)

| Passo | Verificação |
|---|---|
| `terraform init` | Sem erros; diretório `.terraform/` criado |
| `terraform plan` | Exibe `1 to add, 0 to change, 0 to destroy` |
| `terraform apply` | Recurso visível no console/CLI da nuvem |
| `terraform destroy` | Recurso removido; `terraform plan` seguinte mostra `1 to add` novamente |

## Perguntas para autoavaliação

- Qual a diferença entre `resource` e `data` no Terraform?
- Por que fixar a versão do Terraform e do provider é importante em equipe?
- O que acontece se eu rodar `terraform apply` sem antes rodar `terraform plan`?

## Próximo módulo

[Módulo 2 — Variáveis, Outputs e State](./modulo-02-variaveis-state.md)
