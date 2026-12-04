# Decisões arquiteturais do projeto:

## Banco de dados:
Relacional vs não relacional:

Nesse projeto entendo que relacional é melhor pois temos entidades claras e que dependem de conceitos ACIDs e de um bom controle transacional.

Além disso se usarmos um banco como Postgres temos a opção de colunas JSON que podem armazenar dados semi-estruturados.

Time aceitou - OK

## Arquitetura:
O PDF solicita arquitetura em camadas.

Arquitetura selecionada vs arquiteturas vistas nas aulas:

- Hexagonal: Descartado pois nesse primeiro momento de MVP não temos grande necessidade de trocar o ORM ou APIs externas por exemplo.

- Onion: Implica em maior separação do domínio vs aplicação com o uso de serviços "genéricos"/compartilhados para o domínio.

Ex: diferenças entre Onion e camadas:

|  | Camadas tradicional | Onion Architecture |
| --- | --- | --- |
| Direção das dependências | De cima para baixo: controller → service → repository → banco. | Sempre para dentro: infraestrutura e UI dependem dos Application Services, que dependem do núcleo de domínio. O núcleo não depende de nada. |
| Estrutura | 3 ou 4 camadas horizontais (apresentação, negócio, dados). | Anéis concêntricos: Domain Model → Domain Services → Application Services → Infraestrutura/UI/Testes. |
| Domínio e JPA | Normalmente as entidades levam anotações JPA (`@Entity`). O domínio fica acoplado ao framework e ao banco. | O modelo de domínio fica no centro, sem depender de framework. As entidades JPA ficam no anel externo, com mappers entre as duas. |
| Repositórios | O service usa direto o `JpaRepository`. | A interface do repositório fica no núcleo (`OrdemDeServicoRepository`), e a implementação JPA fica no anel de infraestrutura. |
| Regras de negócio | Concentradas em services grandes, o que tende a deixar o modelo anêmico. | Separadas em dois níveis: o modelo de domínio (agregados) e os Domain Services, para regras que não cabem em uma entidade (por exemplo, cálculo de orçamento com várias entidades). |
| Orquestração | No mesmo `Service` que tem as regras. | Nos Application Services (`OrdemDeServicoAppService`), que só coordenam, abrem transação e chamam o domínio. |
| Testes | Em geral precisam de Spring ou de mocks de repositório. | O domínio e os Domain Services são testados com unit tests puros, sem Spring. Os Application Services precisam só de mocks das interfaces. |
| Custo | Baixo. | Médio: mais classes e mappers, mas menos cerimônia que a Clean (sem uma classe por caso de uso). |

- Clean Architecture: Há uma separação ainda maior do domínio vs infra da aplicação, mas com casos de uso isolados.

Ex: Diferenças entre Clean arch e camadas:

|  | Camadas tradicional | Clean Architecture |
| --- | --- | --- |
| Direção das dependências | De cima para baixo: controller → service → repository → banco. | Sempre para dentro: infraestrutura e web dependem da aplicação, que depende do domínio. O domínio não depende de nada. |
| Domínio e JPA | Normalmente as entidades levam anotações JPA (`@Entity`). O domínio fica acoplado ao framework e ao banco. | O domínio é Java puro. As entidades JPA ficam na infraestrutura, com mappers entre as duas. |
| Repositórios | O service usa direto o `JpaRepository`. | O domínio ou a aplicação define uma interface (port), e a infraestrutura a implementa. |
| Casos de uso | Services grandes com vários métodos (`OrdemDeServicoService`). | Uma classe por caso de uso (`AbrirOrdemDeServico`, `AprovarOrcamento`), com input/output explícitos. |
| Testes | Em geral precisam de Spring ou de mocks de repositório. | O domínio e os casos de uso são testados com unit tests puros, sem Spring. |
| Custo | Baixo. | Mais classes, mais mappers e mais boilerplate. |

• Camadas: Controller → Service → Repository
• Onion: Controller → Service → Domain (Entity + Interface) ← Repository
• Clean: Controller → UseCase (DTOs + Interface) → Entity (e Repository → UseCase)

Decisão: Ir com a Onion architecture, assim separamos responsabilidade mas não ficamos com muito código boilerplate no mvp.