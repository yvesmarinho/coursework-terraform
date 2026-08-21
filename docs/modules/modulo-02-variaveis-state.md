<!-- Criado em: 21/08/2026 15:30 -->
<!-- Modificado em: 21/08/2026 15:30 -->

# Módulo 2 — Variáveis, Outputs e State

> Parte do [PLANO_TREINAMENTO_TERRAFORM.md](../PLANO_TREINAMENTO_TERRAFORM.md) — Semana 2.

## Objetivo

Dominar parametrização (variáveis e outputs) e entender profundamente o arquivo de estado (`terraform.tfstate`), incluindo migração para backend remoto com locking.

## Conteúdo

### 2.1 Tipos de variáveis e validação

Terraform suporta tipos primitivos (`string`, `number`, `bool`) e compostos (`list`, `map`, `object`, `set`, `tuple`). Blocos `validation` permitem restringir valores aceitos em tempo de `plan`:

```hcl
variable "environment" {
  description = "Ambiente de deploy"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment deve ser um de: dev, staging, prod."
  }
}
```

### 2.2 Fontes de valores e precedência

Do menor para o maior precedência:

1. Valor `default` na declaração da variável.
2. Arquivo `terraform.tfvars` / `*.auto.tfvars` (carregados automaticamente).
3. Arquivo `-var-file=<arquivo>.tfvars` passado explicitamente.
4. Variáveis de ambiente `TF_VAR_<nome>`.
5. Flag `-var="nome=valor"` na linha de comando (maior precedência).

### 2.3 Outputs e dados sensíveis

```hcl
output "db_password" {
  description = "Senha gerada do banco"
  value       = random_password.db.result
  sensitive   = true
}
```

Outputs marcados `sensitive = true` não aparecem no console durante `apply`/`plan`, mas **continuam em texto puro no state** — não é controle de segurança suficiente sozinho.

### 2.4 O arquivo de state

`terraform.tfstate` é o mapa entre a configuração declarada e os recursos reais na nuvem (IDs, atributos computados, metadados). Pode conter segredos em texto puro (ex.: senhas geradas) — **nunca commitar em texto puro** nem versionar em repositório público.

### 2.5 State remoto

Backends remotos centralizam o state para colaboração em equipe e adicionam locking (evita dois `apply` simultâneos corromperem o state):

- **AWS**: bucket S3 (armazenamento) + tabela DynamoDB (lock) — ou, em versões recentes do provider AWS, lock nativo via S3.
- **Azure**: Storage Account + Blob Container.
- **GCP**: bucket GCS (lock nativo).
- **Terraform Cloud/Enterprise**: backend gerenciado com lock, histórico e políticas.

Exemplo de backend S3:

```hcl
terraform {
  backend "s3" {
    bucket         = "minha-empresa-tfstate"
    key            = "treinamento/modulo-02/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}
```

### 2.6 Comandos de state

| Comando | Uso |
|---|---|
| `terraform state list` | Lista recursos rastreados no state |
| `terraform state show <addr>` | Mostra atributos de um recurso no state |
| `terraform state mv <origem> <destino>` | Renomeia/move um recurso no state (sem recriar) |
| `terraform state rm <addr>` | Remove um recurso do state (sem destruir na nuvem) |
| `terraform import <addr> <id>` | Importa um recurso já existente na nuvem para o state |

## Prática do módulo

1. Adicionar variáveis tipadas (`list`, `map`, `object`) e um bloco `validation` ao módulo do exercício do [Módulo 1](./modulo-01-fundamentos.md).
2. Migrar o state local para um backend remoto (S3+DynamoDB, Azure Storage ou GCS, conforme o provedor disponível) com `terraform init -migrate-state`.
3. Importar um recurso já existente na nuvem com `terraform import`.

## Critério de verificação (passo → verificação)

| Passo | Verificação |
|---|---|
| `terraform init -migrate-state` | State migrado; `terraform state list` reflete o backend remoto |
| Dois `terraform apply` simultâneos | O segundo é bloqueado pelo lock até o primeiro terminar |
| `terraform import` | `terraform state show <addr>` exibe os atributos do recurso importado |
| Variável com `validation` inválida | `terraform plan` falha com a `error_message` customizada |

## Perguntas para autoavaliação

- Por que `sensitive = true` não é suficiente para proteger um segredo no state?
- O que acontece se o lock do backend remoto travar (ex.: processo morto sem liberar o lock)? Como recuperar (`terraform force-unlock`)?
- Qual a diferença entre `terraform state rm` e `terraform destroy` para um recurso?

## Próximo módulo

[Módulo 3 — Módulos e Reuso](./modulo-03-modulos-reuso.md)
