# Guia de Estrutura — Onion Architecture

Este documento define a **organização de pastas e responsabilidades de cada camada** do projeto, seguindo a **Onion Architecture** escolhida em [decisoes-arquiteturais.md](decisoes-arquiteturais.md).

> [!NOTE]
> Os nomes de arquivos na árvore abaixo (`Customer`, `WorkOrder`, etc.) são apenas **ilustrativos** para mostrar onde cada tipo de classe deve ficar. O primeiro CRUD real implementado na `main` servirá como referência viva de código.

## Convenções do projeto

- **Idioma no código:** 100% em **inglês** (pacotes, classes, métodos, endpoints e tabelas), alinhado ao pacote raiz `com.grupo54.autorepairshopsystem`.
- **Organização dos pacotes:** por **camada** na raiz (`domain/`, `application/`, `infrastructure/`, `web/`).
- **Stack:** Kotlin + Spring Boot 4.2 (WebMVC, Data JPA) + PostgreSQL + Liquibase + JUnit 5 / Testcontainers.

---

## Direção das dependências

Na Onion Architecture, **todas as dependências apontam para dentro** (em direção ao `domain`). O núcleo nunca conhece frameworks, banco de dados ou HTTP.

```mermaid
flowchart LR
    WEB["web<br/>(Controllers, HTTP DTOs, ExceptionHandler)"]
    INFRA["infrastructure<br/>(JPA Entities, JpaRepositories, Mappers, Config)"]
    APP["application<br/>(AppServices, Commands)"]
    DOM["domain<br/>(Entities, Aggregates, Value Objects,<br/>Domain Services, Repository Interfaces)"]

    WEB --> APP
    WEB --> DOM
    INFRA --> DOM
    APP --> DOM
```

| Camada | Pode depender de | Não pode depender de |
| --- | --- | --- |
| `domain` | Apenas Kotlin / JDK padrão | Spring, JPA, Jackson, `application`, `infrastructure`, `web` |
| `application` | `domain`, transações (`@Service`, `@Transactional`) | `web` (HTTP DTOs, Controllers), `infrastructure` (JPA Entities, `JpaRepository`) |
| `infrastructure` | `domain`, Spring Data JPA, bibliotecas de infra | `web` |
| `web` | `application`, `domain` (leitura de modelos/exceções), Spring Web | `infrastructure` (JPA Entities, implementações de repositório) |

---

## Estrutura de pastas

```text
src/
├── main/
│   ├── kotlin/com/grupo54/autorepairshopsystem/
│   │   ├── SistemaoficinaApplication.kt
│   │   │
│   │   ├── domain/                         # Núcleo puro (zero dependência de framework)
│   │   │   ├── model/                      # Entities, Aggregates e Value Objects
│   │   │   │   ├── Customer.kt             # Entidade / Agregado simples
│   │   │   │   └── workorder/              # Agregado composto (subpacote com root + filhos)
│   │   │   │       ├── WorkOrder.kt        # Aggregate Root
│   │   │   │       ├── WorkOrderServiceItem.kt
│   │   │   │       ├── WorkOrderPartItem.kt
│   │   │   │       └── WorkOrderStatus.kt
│   │   │   ├── repository/                 # Contratos (interfaces) — 1 por Aggregate Root
│   │   │   │   ├── CustomerRepository.kt
│   │   │   │   └── WorkOrderRepository.kt
│   │   │   ├── service/                    # Domain Services (regras entre múltiplos agregados)
│   │   │   └── exception/                  # Exceções de domínio / negócio (sem HTTP status)
│   │   │       ├── DomainException.kt
│   │   │       ├── ResourceNotFoundException.kt
│   │   │       ├── BusinessConflictException.kt
│   │   │       └── BusinessRuleException.kt
│   │   │
│   │   ├── application/                    # Orquestração de casos de uso e transações
│   │   │   ├── dto/                        # Commands / inputs da camada de aplicação
│   │   │   │   └── CustomerCommands.kt
│   │   │   └── service/                    # Application Services (*AppService)
│   │   │       └── CustomerAppService.kt
│   │   │
│   │   ├── infrastructure/                 # Detalhes técnicos (banco, segurança, integrações)
│   │   │   ├── persistence/
│   │   │   │   ├── entity/                 # Entidades JPA (@Entity, @Table)
│   │   │   │   │   └── CustomerJpaEntity.kt
│   │   │   │   ├── repository/             # Spring Data JPA + Adapter do domínio
│   │   │   │   │   ├── CustomerJpaRepository.kt
│   │   │   │   │   └── CustomerRepositoryImpl.kt
│   │   │   │   └── mapper/                 # Conversão Domain <-> JPA Entity
│   │   │   │       └── CustomerPersistenceMapper.kt
│   │   │   ├── exception/                  # Exceções técnicas / de integrações (quando necessário)
│   │   │   └── config/                     # Configurações Spring (OpenAPI, Security/JWT, etc.)
│   │   │
│   │   └── web/                            # Camada HTTP / REST
│   │       ├── controller/                 # Controllers REST (@RestController)
│   │       │   └── CustomerController.kt
│   │       ├── dto/                        # Request / Response DTOs da API
│   │       │   └── CustomerWebDtos.kt
│   │       └── exception/                  # Tradução centralizada de exceções para HTTP
│   │           └── GlobalExceptionHandler.kt
│   │
│   └── resources/
│       └── db/changelog/
│           ├── db.changelog-master.yaml
│           └── changes/
│               └── 001-create-customers-table.yaml
│
└── test/
    └── kotlin/com/grupo54/autorepairshopsystem/
        ├── domain/                         # Testes unitários puros (sem Spring, sem mocks)
        │   └── model/
        ├── application/                    # Testes unitários com fakes/mocks de repositório
        │   └── service/
        └── integration/                    # Testes com @IntegrationTest (Testcontainers + Postgres)
            ├── IntegrationTest.kt
            └── TestcontainersConfiguration.kt
```

---

## Regras importantes por conceito

### Aggregates (`domain/model/`)

- **Agregado simples** (uma única entidade): arquivo direto em `domain/model/` (ex.: `Customer.kt`).
- **Agregado composto** (root + entidades filhas/VOs): subpacote em `domain/model/` (ex.: `domain/model/workorder/`).
- **Repositório apenas para o Aggregate Root:** nunca criar repositório para entidades filhas; o agregado é sempre carregado e persistido inteiro pelo root.
- **Invariantes no root:** alterações nos itens filhos passam por métodos do Aggregate Root.
- **Referência entre agregados:** referenciar outros agregados apenas pelo **ID** (ex.: `customerId: UUID`), evitando acoplamento entre agregados.

### Domain Services (`domain/service/`)

- Para CRUDs simples **não** é necessário criar um Domain Service.
- Use `domain/service/` apenas quando uma regra de negócio pura envolver **mais de um agregado/entidade** e não couber em nenhum deles isoladamente (ex.: cálculo de orçamento combinando serviços, peças e estoque).

### Persistência (`infrastructure/persistence/`)

- As anotações `@Entity` e `@Table` ficam exclusivamente em `*JpaEntity` dentro de `infrastructure/persistence/entity/`.
- O plugin `kotlin("plugin.jpa")` já está configurado no `build.gradle.kts` para gerar o construtor sem argumentos exigido pelo Hibernate.
- `*RepositoryImpl` implementa a interface de `domain/repository/` delegando ao `*JpaRepository` e convertendo com o mapper (`toDomain()` / `toJpaEntity()`).

### Exceptions e `GlobalExceptionHandler`

- **HTTP é detalhe da camada `web`:** exceções em `domain/exception/` expressam apenas o significado de negócio, nunca carregam `HttpStatus` ou `@ResponseStatus`.
- **Exceções base no domínio:** centralizar em classes base (`ResourceNotFoundException`, `BusinessConflictException`, `BusinessRuleException`) para que novas entidades apenas herdem delas sem exigir novos handlers a cada CRUD.
- **Tradução única em `web/exception/GlobalExceptionHandler` (`@RestControllerAdvice`):** mapeia todas as exceções para respostas HTTP padronizadas (`ProblemDetail`):

| Tipo de erro | Origem | Status HTTP |
| --- | --- | --- |
| Recurso não encontrado | `ResourceNotFoundException` (`domain/exception/`) | `404 Not Found` |
| Conflito / duplicidade | `BusinessConflictException` (`domain/exception/`) | `409 Conflict` |
| Violação de regra de negócio | `BusinessRuleException` (`domain/exception/`) | `422 Unprocessable Entity` |
| Entrada inválida / Bean Validation | `IllegalArgumentException`, `MethodArgumentNotValidException` | `400 Bad Request` |
| Autenticação / Autorização (JWT) | Spring Security (`infrastructure/config/`) | `401` / `403` |
| Erro técnico inesperado | Fallback (`Exception`) | `500 Internal Server Error` |

---

## Estratégia de testes por camada

O projeto separa testes unitários (`make test`) e de integração (`make test-integration`) via `@IntegrationTest`:

| Camada testada | Tipo de teste | Como rodar | O que validar |
| --- | --- | --- | --- |
| `domain/` | Unitário puro (sem Spring) | `make test` | Invariantes das entidades, Aggregates, Value Objects e Domain Services |
| `application/` | Unitário com fake/mock da interface de repositório | `make test` | Orquestração e fluxos de erro (duplicidade, não encontrado, etc.) |
| `web/` + `infrastructure/` | Integração com `@IntegrationTest` (Postgres via Testcontainers + Liquibase) | `make test-integration` | Fluxo ponta a ponta HTTP → AppService → JPA → Postgres |

---

## Checklist para criar um novo CRUD

Ao implementar um novo recurso (ex.: `Customer`, `Vehicle`, `ServiceItem`, `Part`), siga esta ordem de dentro para fora:

1. **Domínio (`domain/`)**: criar entidade/agregado em `model/`, interface em `repository/` e exceções específicas (herdando das bases) em `exception/`.
2. **Migration (`db/changelog/`)**: criar o changeset da tabela em `changes/` e registrar no `db.changelog-master.yaml`.
3. **Infraestrutura (`infrastructure/persistence/`)**: criar `JpaEntity`, `JpaRepository`, mapper (`toDomain`/`toJpaEntity`) e `RepositoryImpl`.
4. **Aplicação (`application/`)**: criar commands em `dto/` e o `*AppService` em `service/`.
5. **Web (`web/`)**: criar request/response DTOs em `dto/`, o `*Controller` em `controller/` e garantir o mapeamento no `GlobalExceptionHandler`.
6. **Testes**: cobrir regras de domínio e `AppService` com testes unitários (`make test`) e o fluxo completo com `@IntegrationTest` (`make test-integration`).
