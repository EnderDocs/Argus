from ninja.errors import HttpError


def require_role(request, *roles):
    user = request.auth
    if user.is_suspended:
        raise HttpError(403, 'Conta suspensa ou banida')
    if not user.has_role(*roles):
        raise HttpError(403, 'Não tem permissão para esta ação')
    return user


def require_investigator(request):
    return require_role(request, 'investigador')


def require_contributor(request):
    return require_role(request, 'contribuidor')


def require_moderator(request):
    return require_role(request, 'moderador')


def require_admin(request):
    return require_role(request, 'admin')
