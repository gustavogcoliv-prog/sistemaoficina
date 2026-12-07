# Stage 1: Build da aplicação com Java 25 (mesma versão do toolchain no build.gradle.kts)
FROM eclipse-temurin:25-jdk AS build

WORKDIR /app

COPY gradlew settings.gradle.kts build.gradle.kts ./
COPY gradle ./gradle
RUN chmod +x gradlew && ./gradlew dependencies --no-daemon

COPY src ./src
RUN ./gradlew bootJar --no-daemon

# Stage 2: Runtime leve apenas com o JRE e o JAR executável
FROM eclipse-temurin:25-jre

WORKDIR /app

COPY --from=build /app/build/libs/*.jar app.jar

# Porta da API
EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
