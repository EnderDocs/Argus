# V5 — Criar Conta / Entrar (Diagrama de Sequência)

> **Ator:** Visitante  
> **Resumo:** Página única de autenticação: criação de conta (papel inicial Investigador), login por e-mail/password, OAuth GitHub/Google e recuperação de password.

## Ficheiros
- **Visualização vetorial (SVG):** [V5_sequence.svg](./V5_sequence.svg)
- **PlantUML:** [V5_sequence.puml](./V5_sequence.puml)
- **Draw.io:** [V5_sequence.drawio](./V5_sequence.drawio)

![Diagrama de Sequência V5](./V5_sequence.svg)

## Fluxo Detalhado
1. **Visitante → AuthUI:** Acede a /login/ (Criar conta | Entrar)
2. **AuthUI → UsersRouter:** GET /users/csrf + GET /users/auth-providers
3. **UsersRouter → AuthUI:** 200 OK { csrf_token, github: bool, google: bool }
4. **Visitante → AuthUI:** Submete registo (nome, email, password >=8) ou login
5. **AuthUI → Allauth:** POST /accounts/signup/ ou /accounts/login/ (CSRF)
6. **Allauth → MariaDB:** Valida/insere user (role='investigador') e verifica flags
7. **MariaDB → Allauth:** User válido -> cria django_session
8. **Allauth → AuthUI:** 302 Redirect -> / (ou /login/?error=inactive se suspenso)
9. **AuthUI → Visitante:** Entra autenticado ou exibe alerta limpo na SPA

## Regras e Exceções
- RN-16: password >=8 chars. RN-17: conta suspensa redireciona para /login/?error=inactive. RN-26: GitHub/Google via .env.

## Código PlantUML
```plantuml
@startuml V5_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title V5 — Criar Conta / Entrar (Visitante)

actor "Visitante" as Visitante
participant "AuthUI\n<<Auth.tsx>>" as AuthUI
participant "UsersRouter\n<</api/v1/users>>" as UsersRouter
participant "Allauth\n<</accounts/*>>" as Allauth
participant "MariaDB\n<<users/sessions>>" as MariaDB

activate Visitante
Visitante -> AuthUI : 1. Acede a /login/ (Criar conta | Entrar)
activate AuthUI
AuthUI -> UsersRouter : 2. GET /users/csrf + GET /users/auth-providers
activate UsersRouter
UsersRouter --> AuthUI : 3. 200 OK { csrf_token, github: bool, google: bool }
deactivate UsersRouter
Visitante -> AuthUI : 4. Submete registo (nome, email, password >=8) ou login
AuthUI -> Allauth : 5. POST /accounts/signup/ ou /accounts/login/ (CSRF)
activate Allauth
Allauth -> MariaDB : 6. Valida/insere user (role='investigador') e verifica flags
activate MariaDB
MariaDB --> Allauth : 7. User válido -> cria django_session
deactivate MariaDB
Allauth --> AuthUI : 8. 302 Redirect -> / (ou /login/?error=inactive se suspenso)
deactivate Allauth
AuthUI --> Visitante : 9. Entra autenticado ou exibe alerta limpo na SPA
deactivate AuthUI
deactivate Visitante

note over Visitante, MariaDB: RN-16: password >=8 chars. RN-17: conta suspensa redireciona para /login/?error=inactive. RN-26: GitHub/Google via .env.
@enduml
```
