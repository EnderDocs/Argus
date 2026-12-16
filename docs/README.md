# Argus — Documentação de Modelação e Projeto (`docs/`)

> **Disciplina:** Modelação de Sistemas de Informação (ModSI) — ISEP 2026/27  
> **Sistema:** Plataforma de Gestão, Partilha e Certificação de Datasets de Sensores de Robótica

---

## Índice Completo da Documentação

| Pasta / Ficheiro | Conteúdo | Destaque |
|---|---|---|
| **[RelatorioArgus.odt](./RelatorioArgus.odt)** | Relatório oficial do projeto (LibreOffice Writer) | Base para submissão PDF no Moodle |
| **[use_cases/](./use_cases/README.md)** | Atores (5), Tabela de Casos de Uso (**29 UCs**: `V1–V5`, `I1–I5`, `C1–C5`, `M1–M8`, `A1–A6`), Cenários, Regras de Negócio (`RN-01`–`RN-26`) e Diagrama UML | [Argus_Use_Cases.svg](./use_cases/Argus_Use_Cases.svg) · [modelacao_casos_de_uso.md](./use_cases/modelacao_casos_de_uso.md) |
| **[der/](./der/README.md)** | Modelo Entidade-Relação (DER) das **11 tabelas** normalizadas (3FN), 5 vistas SQL, trigger, `CHECK`s e justificação de 1FN | [der_argus.svg](./der/der_argus.svg) · [der_argus.md](./der/der_argus.md) |
| **[class_diagrams/](./class_diagrams/README.md)** | **Diagrama de Classes de Domínio Unificado** (regras UML Aula III) + 29 diagramas arquiteturais por US (`.md`, `.svg`, `.puml`, `.drawio`) | [Argus_Domain_Class_Diagram.svg](./class_diagrams/Argus_Domain_Class_Diagram.svg) |
| **[sequence_diagrams/](./sequence_diagrams/README.md)** | **29 Diagramas de Sequência** detalhados com barras `activate`/`deactivate` (`.md`, `.svg`, `.puml`, `.drawio`) | [README.md](./sequence_diagrams/README.md) |
| **[wireframes/](./wireframes/README.md)** | 20 Wireframes (`WF 01`–`WF 21`, PNG + SVG) e **Wireflow** (fluxo entre páginas por ator) | [wireflow.svg](./wireframes/wireflow.svg) · [wireflow.md](./wireframes/wireflow.md) |
| **[relatorio_anexos/](./relatorio_anexos/README.md)** | Matriz de Rastreabilidade (29 UCs), Ficha de KPIs/BI (Aula 11), Arquitetura 3 Camadas / Docker e Diagrama de Estados | [matriz_rastreabilidade.md](./relatorio_anexos/matriz_rastreabilidade.md) · [ficha_kpis_bi.md](./relatorio_anexos/ficha_kpis_bi.md) |
| **[notes/](./notes/)** | Notas e brainstorming inicial do projeto | `brainstorming_inicial.pdf` |
