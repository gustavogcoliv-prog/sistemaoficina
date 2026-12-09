# Imagem com Java 25 (deve bater com o toolchain do build.gradle.kts)
FROM eclipse-temurin:25-jre

WORKDIR /app

COPY build/libs/*.jar app.jar

# Porta da API
EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
