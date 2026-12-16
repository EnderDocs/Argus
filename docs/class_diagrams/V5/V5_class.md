# V5 — Criar Conta / Entrar (Diagrama de Classes)

> **Ator:** Visitante  
> **Resumo:** Página única de autenticação: criação de conta (papel inicial Investigador), login por e-mail/password, OAuth GitHub/Google e recuperação de password.

## Ficheiros
- **Visualização vetorial (SVG):** [V5_class.svg](./V5_class.svg)
- **PlantUML:** [V5_class.puml](./V5_class.puml)
- **Draw.io:** [V5_class.drawio](./V5_class.drawio)

![Diagrama de Classes V5](./V5_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `FrontendAuthViews` | `<<View>>` | 0 | 3 |
| `UsersRouter` | `<<Router>>` | 0 | 3 |
| `AccountAdapter` | `<<Adapter>>` | 0 | 1 |
| `SocialAccountAdapter` | `<<Adapter>>` | 0 | 1 |
| `User` | `<<Model>>` | 6 | 2 |

## Código PlantUML
```plantuml
@startuml V5_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title V5 — Criar Conta / Entrar · Diagrama de Classes (Visitante)

class FrontendAuthViews <<View>> {
  +FrontendLoginView
  +FrontendSignupView
  +frontend_inactive_view(request)
}
class UsersRouter <<Router>> {
  +csrf(request)
  +auth_providers(request)
  +request_password_reset(request, email)
}
class AccountAdapter <<Adapter>> {
  +save_user(request, user, form)
}
class SocialAccountAdapter <<Adapter>> {
  +populate_user(request, sociallogin, data)
}
class User <<Model>> {
  +user_id: int
  +nome: str
  +email: str
  +role: SET
  +flags: SET
  +last_login: datetime
  --
  +is_suspended: bool
  +has_role(*roles): bool
}

FrontendAuthViews --> AccountAdapter : email/password
FrontendAuthViews --> SocialAccountAdapter : GitHub/Google
AccountAdapter --> User : cria investigador
UsersRouter --> User : reset password
@enduml
```
