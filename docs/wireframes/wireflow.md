# Argus — Wireflow (Diagrama de Fluxo entre Páginas)

> **Disciplina:** Modelação de Sistemas de Informação (ModSI) — ISEP 2026/27  
> **Referência:** Tópico 3d do Guião (Diagramas de fluxo de dados entre páginas) e `docs/wireframes/` (`WF 01`–`WF 21`).

Diagrama vetorial pronto para o relatório: [wireflow.svg](./wireflow.svg).

---

## Fluxo Principal por Ator (Mermaid)

```mermaid
flowchart LR
    subgraph PUBLICO["Área Pública (Visitante)"]
        CAT["/ Catálogo (WF 01)"]
        DET["/datasets/:id Detalhe (WF 02)"]
        RANK["/rankings Rankings (WF 14)"]
        ABOUT["/about Sobre"]
        CPROF["/contributors/:id Perfil Público (WF 19)"]
        AUTH["/login Criar Conta / Entrar (WF 03)"]
    end

    subgraph INV["Investigador"]
        LIB["/library Biblioteca (WF 16)"]
        MSG["/messages Mensagens (WF 08)"]
        NOTIF["/notifications Notificações (WF 17)"]
        SET["/settings Perfil / Definições (WF 21)"]
    end

    subgraph CONTRIB["Contribuidor"]
        CDASH["/contributor Visão geral (WF 06)"]
        CDATA["/contributor/datasets Os meus datasets (WF 22)"]
        UPL["/upload Wizard 4 Passos (WF 07)"]
        CACC["/contributor/access-requests Acessos (WF 09)"]
    end

    subgraph MOD["Moderador"]
        MREP["/moderation Reports (WF 12)"]
        MCERT["/moderation/certifications Certificações (WF 13)"]
        MPAY["/moderation/payments Pagamentos (WF 15)"]
    end

    subgraph ADM["Administrador"]
        ADASH["/admin Visão Geral (WF 10)"]
        AUSER["/admin/users Utilizadores & permissões (WF 11)"]
        ATAG["/admin/tags Tags (WF 18)"]
        AAUD["/admin/audit Auditoria"]
    end

    CAT --> DET
    CAT --> RANK
    DET --> CPROF
    CAT -- "Ação sem sessão" --> AUTH
    DET -- "Download / Report / Acesso / Review" --> AUTH

    AUTH -- "Login OK" --> CAT
    AUTH -- "Login OK" --> LIB
    DET -- "Download / Acesso aprovado" --> LIB
    DET -- "Enviar mensagem" --> MSG
    CPROF -- "Enviar mensagem" --> MSG

    CDASH --> CDATA
    CDATA --> UPL
    CDASH --> CACC
    UPL -- "Publicar dataset" --> DET

    MREP -- "Pedir correções" --> MSG
    MREP -- "Ver ficha / Ocultar review" --> DET
    MCERT --> DET
    ADASH --> AUSER
    ADASH --> ATAG
    ADASH --> AAUD
    ADASH -. "Leitura (Moderador)" .-> MREP
```
