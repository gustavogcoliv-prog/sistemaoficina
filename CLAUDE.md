# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project overview

`sistemaoficina` ("Sistema de oficina" — auto repair shop management system, Pós-FIAP project) is a Kotlin + Spring Boot backend. The codebase is currently at a bootstrap stage: only the Spring Boot application entry point exists (`SistemaoficinaApplication.kt`), with no controllers, entities, or services yet. The dependencies in `build.gradle.kts` (JPA, Liquibase, PostgreSQL, springdoc OpenAPI) indicate the intended architecture even though most of it isn't implemented yet.

Base package: `com.grupo54.autorepairshopsystem`.

## Commands

All commands use the Gradle wrapper — do not invoke a system-installed `gradle`.

- Build: `./gradlew build`
- Run the app locally: `./gradlew bootRun`
- Run all tests: `./gradlew test`
- Run a single test class: `./gradlew test --tests "com.grupo54.autorepairshopsystem.SistemaoficinaApplicationTests"`
- Run a single test method: `./gradlew test --tests "com.grupo54.autorepairshopsystem.SistemaoficinaApplicationTests.contextLoads"`

Tests run on JUnit 5 (`useJUnitPlatform()`).

## Toolchain

- Kotlin 2.4.21, Spring Boot 4.2.0, Java toolchain 25 (Dockerfile runtime image is `eclipse-temurin:21-jre`, so the build JDK and the runtime JRE versions differ — keep this in mind if packaging/runtime issues come up).
- Jackson Kotlin module and `kotlin-reflect` are included for JSON (de)serialization of Kotlin classes.

## Running with Docker / database

`compose.yaml` defines two services:
- `database`: Postgres 16, db `db`, user/password `admin`/`admin`, exposed on `5432`.
- `api`: built from the local `Dockerfile` (expects a prebuilt jar at `build/libs/*.jar` — run `./gradlew build` first), exposed on `8080`, depends on the database being healthy.

The `api` service passes `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD` as environment variables, but `application.properties` currently only sets `spring.application.name` — datasource configuration wiring these env vars to Spring's `spring.datasource.*` properties (and a Liquibase changelog under `src/main/resources/db/changelog/`) still needs to be added as JPA/Liquibase-backed features are implemented.

To run the full stack: `docker compose up --build`.
