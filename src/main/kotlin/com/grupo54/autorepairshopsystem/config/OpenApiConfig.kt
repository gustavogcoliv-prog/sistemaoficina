package com.grupo54.autorepairshopsystem.config

import io.swagger.v3.oas.models.OpenAPI
import io.swagger.v3.oas.models.info.Info
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration

@Configuration
class OpenApiConfig {

    @Bean
    fun openApi(): OpenAPI = OpenAPI().info(
        Info()
            .title("Sistema de Oficina - Grupo 54")
            .description("API de gestão de oficina mecânica (Tech Challenge Pós-FIAP)")
            .version("v1")
    )
}
