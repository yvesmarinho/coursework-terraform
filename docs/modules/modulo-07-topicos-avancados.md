<!-- Criado em: 21/08/2026 15:30 -->
<!-- Modificado em: 21/08/2026 15:32 -->

# Módulo 7 — Tópicos Avançados

> Parte do [PLANO_TREINAMENTO_TERRAFORM.md](../PLANO_TREINAMENTO_TERRAFORM.md) — Semana 7+.

## Objetivo

Aprofundar em cenários de produção real: iteração de recursos, dependências, provisioners, multi-região e testes de infraestrutura.

## Conteúdo

### 7.1 `for_each` vs `count`

`count` itera por índice numérico (`0`, `1`, `2`...) — reordenar a lista de entrada pode recriar recursos indevidamente. `for_each` itera por chave estável (map ou set de strings) — mudanças na lista afetam só o item alterado.

```hcl
# count — evitar para listas que podem reordenar
resource "aws_instance" "web" {
  count = length(var.subnet_ids)
  # ...
}

# for_each — preferível na maioria dos casos
resource "aws_instance" "web" {
  for_each = toset(var.subnet_ids)
  subnet_id = each.value
}
```

Regra prática: usar `for_each` sempre que os itens tiverem identidade própria (nome, id); `count` só para repetição pura sem necessidade de identidade estável.

### 7.2 `dynamic` blocks

Para blocos aninhados repetidos condicionalmente (ex.: múltiplas regras de ingress em um security group):

```hcl
dynamic "ingress" {
  for_each = var.ingress_rules
  content {
    from_port   = ingress.value.from_port
    to_port     = ingress.value.to_port
    protocol    = ingress.value.protocol
    cidr_blocks = ingress.value.cidr_blocks
  }
}
```

### 7.3 Funções built-in relevantes

| Função | Uso |
|---|---|
| `lookup(map, key, default)` | Busca em map com fallback seguro |
| `merge(map1, map2, ...)` | Combina maps (ex.: tags padrão + tags específicas) |
| `try(expr1, expr2, ...)` | Tenta expressões em ordem, retorna a primeira sem erro |
| `coalesce(val1, val2, ...)` | Retorna o primeiro valor não-nulo |
| `templatefile(path, vars)` | Renderiza um arquivo de template com variáveis |

### 7.4 Dependências

- **Implícitas**: Terraform infere a ordem automaticamente quando um recurso referencia atributo de outro (`aws_instance.web.subnet_id`).
- **Explícitas** (`depends_on`): usar apenas quando a dependência não é visível via referência de atributo (ex.: permissões IAM que precisam existir antes, mas não são referenciadas diretamente).

### 7.5 Provisioners — quando evitar

`local-exec`/`remote-exec` rodam scripts fora do ciclo declarativo do Terraform — fogem do modelo "estado desejado" e não são rastreados no `plan`. Preferir alternativas nativas da nuvem sempre que possível:

- `user_data` (AWS) / `custom_data` (Azure) para bootstrap de VM.
- `cloud-init` para configuração inicial de instância.
- Ferramentas de configuration management (Ansible) para o *dia 2*, fora do Terraform.

Usar provisioners apenas como último recurso, documentando o motivo.

### 7.6 Multi-provider / multi-região

```hcl
provider "aws" {
  alias  = "us_east"
  region = "us-east-1"
}

provider "aws" {
  alias  = "eu_west"
  region = "eu-west-1"
}

resource "aws_s3_bucket" "primary" {
  provider = aws.us_east
  bucket   = "meu-bucket-primary"
}

resource "aws_s3_bucket" "replica" {
  provider = aws.eu_west
  bucket   = "meu-bucket-replica"
}
```

### 7.7 Migração/refatoração de state em produção

`terraform state mv` (renomear/mover recursos sem recriar), blocos `moved` (declarativo, versionado no código, substitui `state mv` manual em versões recentes do Terraform), e `terraform plan` cuidadoso antes de qualquer refatoração — o objetivo é sempre **zero recriação** de recursos que já existem, apenas reorganização do state.

```hcl
moved {
  from = aws_s3_bucket.old_name
  to   = aws_s3_bucket.new_name
}
```

### 7.8 Testes de infraestrutura

- **`terraform test`** (nativo, HCL, desde Terraform 1.6+): testes declarativos em arquivos `.tftest.hcl`, rodam `plan`/`apply` contra mocks ou infraestrutura real.
- **Terratest** (Go): testes de integração mais flexíveis, provisiona infraestrutura real, valida com Go, e destrói ao final.

```hcl
# tests/main.tftest.hcl
run "valida_bucket_criado" {
  command = plan

  assert {
    condition     = aws_s3_bucket.exemplo.bucket == var.bucket_name
    error_message = "Nome do bucket não corresponde à variável de entrada"
  }
}
```

## Prática final (capstone)

Projetar e implementar a infraestrutura completa de um projeto real (ex.: VPC + rede + compute + banco de dados + observabilidade), usando:

- Módulos reutilizáveis (Módulo 3).
- Múltiplos ambientes (Módulo 4).
- Pipeline CI/CD completo do PR ao `apply` (Módulo 6).
- Testes automatizados (`terraform test` ou Terratest).
- Documentação da arquitetura em [docs/architecture/overview.md](../architecture/overview.md).

## Critério de verificação (passo → verificação)

| Passo | Verificação |
|---|---|
| `terraform test` (ou Terratest) | Passa sem falhas |
| Pipeline PR → merge → apply | Funciona fim a fim, sem intervenção manual fora das aprovações previstas |
| Documentação da arquitetura | `docs/architecture/overview.md` reflete o capstone implementado |
| Checklist de segurança do [Módulo 5](./modulo-05-qualidade-seguranca.md) | Sem secrets em texto puro; backend remoto com lock; scans (`tfsec`/`checkov`) passando |

## Perguntas para autoavaliação

- Por que `for_each` é geralmente preferível a `count` quando os itens têm identidade própria?
- Em que situação um `provisioner` ainda é justificável, apesar dos riscos?
- Qual a diferença prática entre `terraform state mv` e um bloco `moved` declarado no código?

## Critérios de conclusão do treinamento

Ver [Critérios de conclusão](../PLANO_TREINAMENTO_TERRAFORM.md#critérios-de-conclusão-do-treinamento) no plano geral.
