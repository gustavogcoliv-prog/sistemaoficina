# sistemaoficina

Sistema de gestão de oficina mecânica — Pós-FIAP (Grupo 54).

## Stack

- **Kotlin** 2.4 / **Java** 25
- **Spring Boot** 4.2 (WebMVC, Data JPA)
- **PostgreSQL** 16
- **Liquibase** (versionamento de schema em `src/main/resources/db/changelog/`)
- **Springdoc OpenAPI** (Swagger UI)
- **Docker** & **Docker Compose**

## Pré-requisitos

- **Docker** e **Docker Compose** (suficiente para rodar toda a stack)
- **Java 25** (apenas para rodar/compilar localmente fora do Docker — se usar [SDKMAN!](https://sdkman.io/), rode `sdk env` para carregar a versão do `.sdkmanrc`)
- **Make** (opcional, para usar os atalhos do `Makefile`)

## Variáveis de ambiente

Por padrão, o `compose.yaml` e o `application.properties` usam credenciais locais de desenvolvimento (`db` / `admin` / `admin` na porta `5432`), então **não é obrigatório** criar um `.env` para rodar localmente.

Caso queira personalizar as credenciais, copie o arquivo de exemplo:

```bash
cp .env.example .env
```

> O arquivo `.env` está listado no `.gitignore` e no `.dockerignore` para evitar vazamento de credenciais.

## Como rodar

### Opção 1: Tudo via Docker Compose (recomendado)

```bash
make up
# ou: docker compose up --build
```

Para subir em segundo plano e acompanhar logs:

```bash
make up-d
make logs
```

Para parar os containers (ou parar resetando o banco):

```bash
make down    # mantém os dados do Postgres
make down-v  # apaga o volume do Postgres
```

### Opção 2: Banco no Docker + API local (desenvolvimento)

Sobe o PostgreSQL em segundo plano e inicia a API localmente com o perfil `local` (logs de SQL habilitados):

```bash
make dev
```

Ou passo a passo:

```bash
make db-up
make run
# equivalente sem make:
# docker compose up -d database
# ./gradlew bootRun --args='--spring.profiles.active=local'
```

## Acessos locais

Com a aplicação rodando:

- **API:** http://localhost:8080
- **Swagger UI:** http://localhost:8080/swagger-ui.html
- **PostgreSQL:** `localhost:5432` (db: `db`, user: `admin`, password: `admin`)

## Testes e build

Os testes são separados em duas suítes via tag `@Tag("integration")` do JUnit 5:

- **Unitários (`make test`)**: não sobem contexto Spring nem banco de dados (rápidos, sem Docker).
- **Integração (`make test-integration`)**: classes anotadas com `@IntegrationTest` sobem automaticamente um container `postgres:16` via **Testcontainers** (não precisa rodar `make db-up` antes) e validam Liquibase + JPA contra o Postgres real.

```bash
make test              # ./gradlew test (somente unitários)
make test-integration  # ./gradlew integrationTest (integração com Testcontainers)
make test-all          # ./gradlew test integrationTest (ambos)
make build             # ./gradlew build (compila + testes unitários)
make jar               # ./gradlew bootJar (gera apenas o JAR executável)
```

## Comandos disponíveis no Makefile

Execute `make help` (ou apenas `make`) para listar todos os atalhos:

| Comando | Descrição |
| --- | --- |
| `make up` | Sobe banco de dados e API via Docker Compose (com build) |
| `make up-d` | Sobe banco de dados e API em segundo plano |
| `make down` | Para e remove os containers |
| `make down-v` | Para os containers e apaga os volumes do banco |
| `make logs` | Acompanha os logs dos containers |
| `make db-up` | Sobe apenas o PostgreSQL em segundo plano |
| `make db-down` | Para o container do PostgreSQL |
| `make dev` | Sobe o PostgreSQL e executa a API localmente (`local`) |
| `make run` | Executa a API localmente com o perfil `local` |
| `make build` | Compila o projeto e executa os testes unitários |
| `make jar` | Gera apenas o JAR executável (sem rodar testes) |
| `make test` | Executa apenas os testes unitários (sem banco/Docker) |
| `make test-integration` | Executa os testes de integração (Postgres 16 via Testcontainers) |
| `make test-all` | Executa testes unitários e de integração |
| `make clean` | Limpa os artefatos de build |

## Documentação da API (Swagger)

Com a aplicação rodando (`docker compose up --build` ou `./gradlew bootRun`):

- Swagger UI: http://localhost:8080/swagger-ui.html
- OpenAPI (JSON): http://localhost:8080/v3/api-docs

## Fluxo de especificação (OpenSpec)

O projeto usa [OpenSpec](https://github.com/Fission-AI/OpenSpec) para planejar e versionar especificações antes da implementação. A configuração fica em `openspec/config.yaml` e as skills dos agentes já estão versionadas no repositório em `.agents/skills/` (Antigravity, Gemini CLI e Cursor) e `.claude/skills/` (Claude Code).

### Fluxo básico

1. **Explorar (`explore`)** — pensar na solução, investigar o código e tirar dúvidas de requisitos sem alterar arquivos:
   ```text
   openspec explore <tema ou dúvida>
   ```
   *(ou via slash command `/openspec-explore`, dependendo do agente)*

2. **Propor (`propose`)** — cria uma nova mudança em `openspec/changes/<nome>/` com `proposal.md`, `design.md`, deltas em `specs/` e o checklist `tasks.md`:
   ```text
   openspec propose <descrição da feature ou mudança>
   ```
   *(ou `/openspec-propose`)*

3. **Implementar (`apply`)** — executa as tarefas do `tasks.md` da mudança ativa e marca cada item conforme avança:
   ```text
   openspec apply <nome-da-mudanca>
   ```
   *(ou `/openspec-apply-change`)*

4. **Arquivar (`archive`)** — finaliza a mudança após a implementação, consolidando os deltas em `openspec/specs/` e movendo a mudança para o histórico:
   ```text
   openspec archive <nome-da-mudanca>
   ```
   *(ou `/openspec-archive-change`)*
