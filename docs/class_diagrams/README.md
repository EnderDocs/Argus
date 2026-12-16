# Argus — Diagramas de Classes (Domínio Unificado + 29 USs)

> **Diagrama de Classes de Domínio Unificado (UML 2.5 — Regras MODSI Aula III):**  
> [Argus_Domain_Class_Diagram.svg](./Argus_Domain_Class_Diagram.svg) · [domain_class_diagram.puml](./domain_class_diagram.puml)  
> *(11 entidades, atributos privados `-` tipados, operações públicas `+`, multiplicidades em ambas as pontas, composição `*--` e notas `{restrição}`).*

---

## Diagramas de Classes por US (`.md`, `.svg`, `.puml`, `.drawio`)

| US | Ator | Caso de Uso | Ficheiros |
|---|---|---|---|
| **V1** | Visitante | Pesquisar Datasets | [.md](./V1/V1_class.md) · [.svg](./V1/V1_class.svg) · [.puml](./V1/V1_class.puml) · [.drawio](./V1/V1_class.drawio) |
| **V2** | Visitante | Consultar Ficha Técnica do Dataset | [.md](./V2/V2_class.md) · [.svg](./V2/V2_class.svg) · [.puml](./V2/V2_class.puml) · [.drawio](./V2/V2_class.drawio) |
| **V3** | Visitante | Pré-visualizar Dados do Dataset | [.md](./V3/V3_class.md) · [.svg](./V3/V3_class.svg) · [.puml](./V3/V3_class.puml) · [.drawio](./V3/V3_class.drawio) |
| **V4** | Visitante | Consultar Rankings | [.md](./V4/V4_class.md) · [.svg](./V4/V4_class.svg) · [.puml](./V4/V4_class.puml) · [.drawio](./V4/V4_class.drawio) |
| **V5** | Visitante | Criar Conta / Entrar | [.md](./V5/V5_class.md) · [.svg](./V5/V5_class.svg) · [.puml](./V5/V5_class.puml) · [.drawio](./V5/V5_class.drawio) |
| **I1** | Investigador | Download Dataset | [.md](./I1/I1_class.md) · [.svg](./I1/I1_class.svg) · [.puml](./I1/I1_class.puml) · [.drawio](./I1/I1_class.drawio) |
| **I2** | Investigador | Comprar / Pedir Acesso a Dataset Privado | [.md](./I2/I2_class.md) · [.svg](./I2/I2_class.svg) · [.puml](./I2/I2_class.puml) · [.drawio](./I2/I2_class.drawio) |
| **I3** | Investigador | Avaliar Qualidade do Dataset (Review) | [.md](./I3/I3_class.md) · [.svg](./I3/I3_class.svg) · [.puml](./I3/I3_class.puml) · [.drawio](./I3/I3_class.drawio) |
| **I4** | Investigador | Reportar Problema | [.md](./I4/I4_class.md) · [.svg](./I4/I4_class.svg) · [.puml](./I4/I4_class.puml) · [.drawio](./I4/I4_class.drawio) |
| **I5** | Investigador | Enviar Mensagem a Outro Utilizador | [.md](./I5/I5_class.md) · [.svg](./I5/I5_class.svg) · [.puml](./I5/I5_class.puml) · [.drawio](./I5/I5_class.drawio) |
| **C1** | Contribuidor | Submeter Dataset Público | [.md](./C1/C1_class.md) · [.svg](./C1/C1_class.svg) · [.puml](./C1/C1_class.puml) · [.drawio](./C1/C1_class.drawio) |
| **C2** | Contribuidor | Submeter Dataset Privado | [.md](./C2/C2_class.md) · [.svg](./C2/C2_class.svg) · [.puml](./C2/C2_class.puml) · [.drawio](./C2/C2_class.drawio) |
| **C3** | Contribuidor | Solicitar Certificação do Dataset | [.md](./C3/C3_class.md) · [.svg](./C3/C3_class.svg) · [.puml](./C3/C3_class.puml) · [.drawio](./C3/C3_class.drawio) |
| **C4** | Contribuidor | Decidir Pedido de Acesso Gratuito | [.md](./C4/C4_class.md) · [.svg](./C4/C4_class.svg) · [.puml](./C4/C4_class.puml) · [.drawio](./C4/C4_class.drawio) |
| **C5** | Contribuidor | Responder a Mensagem | [.md](./C5/C5_class.md) · [.svg](./C5/C5_class.svg) · [.puml](./C5/C5_class.puml) · [.drawio](./C5/C5_class.drawio) |
| **M1** | Moderador | Validar Certificação | [.md](./M1/M1_class.md) · [.svg](./M1/M1_class.svg) · [.puml](./M1/M1_class.puml) · [.drawio](./M1/M1_class.drawio) |
| **M2** | Moderador | Validar Comprovativo de Pagamento | [.md](./M2/M2_class.md) · [.svg](./M2/M2_class.svg) · [.puml](./M2/M2_class.puml) · [.drawio](./M2/M2_class.drawio) |
| **M3** | Moderador | Atuar sobre Reports e Denúncias | [.md](./M3/M3_class.md) · [.svg](./M3/M3_class.svg) · [.puml](./M3/M3_class.puml) · [.drawio](./M3/M3_class.drawio) |
| **M4** | Moderador | Moderar Datasets Publicados e Reviews | [.md](./M4/M4_class.md) · [.svg](./M4/M4_class.svg) · [.puml](./M4/M4_class.puml) · [.drawio](./M4/M4_class.drawio) |
| **M5** | Moderador | Moderar Transações de Acesso | [.md](./M5/M5_class.md) · [.svg](./M5/M5_class.svg) · [.puml](./M5/M5_class.puml) · [.drawio](./M5/M5_class.drawio) |
| **M6** | Moderador | Moderar Mensagens | [.md](./M6/M6_class.md) · [.svg](./M6/M6_class.svg) · [.puml](./M6/M6_class.puml) · [.drawio](./M6/M6_class.drawio) |
| **M7** | Moderador | Consultar Métricas da Plataforma | [.md](./M7/M7_class.md) · [.svg](./M7/M7_class.svg) · [.puml](./M7/M7_class.puml) · [.drawio](./M7/M7_class.drawio) |
| **M8** | Moderador | Sinalizar Utilizador | [.md](./M8/M8_class.md) · [.svg](./M8/M8_class.svg) · [.puml](./M8/M8_class.puml) · [.drawio](./M8/M8_class.drawio) |
| **A1** | Administrador | Gerir Utilizadores | [.md](./A1/A1_class.md) · [.svg](./A1/A1_class.svg) · [.puml](./A1/A1_class.puml) · [.drawio](./A1/A1_class.drawio) |
| **A2** | Administrador | Gerir Permissões (Roles Acumuláveis) | [.md](./A2/A2_class.md) · [.svg](./A2/A2_class.svg) · [.puml](./A2/A2_class.puml) · [.drawio](./A2/A2_class.drawio) |
| **A3** | Administrador | Atuar sobre Utilizadores Sinalizados | [.md](./A3/A3_class.md) · [.svg](./A3/A3_class.svg) · [.puml](./A3/A3_class.puml) · [.drawio](./A3/A3_class.drawio) |
| **A4** | Administrador | Consultar Painel Global de Analytics | [.md](./A4/A4_class.md) · [.svg](./A4/A4_class.svg) · [.puml](./A4/A4_class.puml) · [.drawio](./A4/A4_class.drawio) |
| **A5** | Administrador | Gerir Taxonomia de Tags | [.md](./A5/A5_class.md) · [.svg](./A5/A5_class.svg) · [.puml](./A5/A5_class.puml) · [.drawio](./A5/A5_class.drawio) |
| **A6** | Administrador | Consultar Registo de Auditoria | [.md](./A6/A6_class.md) · [.svg](./A6/A6_class.svg) · [.puml](./A6/A6_class.puml) · [.drawio](./A6/A6_class.drawio) |
