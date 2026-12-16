from datetime import UTC, datetime

from django.contrib.auth import logout
from django.contrib.sessions.models import Session
from django.db import transaction
from django.db.models import Q
from django.http import HttpRequest
from django.middleware.csrf import get_token
from django.utils import timezone
from ninja import Body, Router
from ninja.errors import HttpError
from ninja.security import django_auth

from apps.access.models import DatasetAccess
from apps.audit.services import log_action
from apps.datasets.models import Dataset
from apps.moderation.models import Certification, Message, Review

from .models import User
from .permissions import require_admin

router = Router(tags=['Utilizadores'])


def _user_dict(user):
    return {
        'user_id': user.user_id,
        'nome': user.nome,
        'email': user.email,
        'roles': sorted(user.roles),
        'flags': sorted(user.flag_set),
        'affiliation': user.affiliation,
        'created_at': user.created_at,
        'last_login': user.last_login,
    }


@router.get('/csrf')
def csrf(request: HttpRequest):
    return {'csrf_token': get_token(request)}


@router.get('/auth-providers')
def auth_providers(request: HttpRequest):
    from django.conf import settings
    providers = settings.SOCIALACCOUNT_PROVIDERS
    return {
        'github': bool(providers.get('github', {}).get('APP', {}).get('client_id')
                       and providers.get('github', {}).get('APP', {}).get('secret')),
        'google': bool(providers.get('google', {}).get('APP', {}).get('client_id')
                       and providers.get('google', {}).get('APP', {}).get('secret')),
    }


@router.post('/password-reset')
def request_password_reset(request: HttpRequest, payload: Body[dict]):
    from django.conf import settings
    from django.contrib.auth.tokens import default_token_generator
    from django.core.mail import send_mail
    from django.utils.encoding import force_bytes
    from django.utils.http import urlsafe_base64_encode

    email = (payload.get('email') or '').strip().lower()
    if not email:
        raise HttpError(400, 'Indica o teu endereço de e-mail')
    user = User.objects.filter(email__iexact=email).first()
    if user and not user.is_suspended:
        uid = urlsafe_base64_encode(force_bytes(user.pk))
        token = default_token_generator.make_token(user)
        reset_link = request.build_absolute_uri(f'/accounts/password/reset/key/{uid}-{token}/')
        send_mail(
            subject='Argus — Recuperação de password',
            message=f'Olá {user.nome},\n\nUsa o link seguinte para definir uma nova password:\n{reset_link}\n',
            from_email=settings.DEFAULT_FROM_EMAIL,
            recipient_list=[user.email],
            fail_silently=True,
        )
    return {'success': True}


@router.get('/me', auth=django_auth)
def me(request: HttpRequest):
    return _user_dict(request.auth)


@router.patch('/me', auth=django_auth)
def update_me(request: HttpRequest, payload: Body[dict]):
    user = request.auth
    if 'nome' in payload:
        nome = (payload['nome'] or '').strip()
        if not nome:
            raise HttpError(400, 'O nome não pode estar vazio')
        user.nome = nome[:150]
    if 'affiliation' in payload:
        user.affiliation = (payload['affiliation'] or '').strip()[:200] or None
    user.save()
    return _user_dict(user)


@router.get('/sessions', auth=django_auth)
def active_sessions(request: HttpRequest):
    sessions = Session.objects.filter(expire_date__gt=timezone.now()).order_by('-expire_date')
    result = []
    for session in sessions:
        data = session.get_decoded()
        if str(data.get('_auth_user_id')) == str(request.auth.user_id):
            result.append({
                'session_key': session.session_key,
                'expire_date': session.expire_date,
                'current': session.session_key == request.session.session_key,
            })
    return result


@router.delete('/sessions/{session_key}', auth=django_auth)
def terminate_session(request: HttpRequest, session_key: str):
    session = Session.objects.filter(session_key=session_key).first()
    if session is None:
        raise HttpError(404, 'Sessão não encontrada')
    if str(session.get_decoded().get('_auth_user_id')) != str(request.auth.user_id):
        raise HttpError(403, 'Não podes terminar a sessão de outro utilizador')
    session.delete()
    return {'success': True}


@router.delete('/me', auth=django_auth)
def delete_account(request: HttpRequest):
    user = request.auth
    with transaction.atomic():
        Review.objects.filter(user=user).delete()
        Message.objects.filter(Q(sender=user) | Q(receiver=user)).delete()
        DatasetAccess.objects.filter(user=user).delete()
        Dataset.objects.filter(owner=user).update(status='escondido')
        flags = (user.flag_set | {'banido'}) - {'verificado', 'sinalizado'}
        user.flags = ','.join(sorted(flags))
        user.email = f'deleted-{user.user_id}@deleted.argus.local'
        user.nome = 'Conta eliminada'
        user.affiliation = None
        user.set_unusable_password()
        user.save()
    log_action('system', 'conta_eliminada', f'user_id={user.user_id}')
    logout(request)
    return {'success': True}


@router.get('/notifications', auth=django_auth)
def notifications(request: HttpRequest, since: datetime | None = None):
    return notification_items(request.auth, since)


def notification_items(user: User, since: datetime | None = None):
    since = since or datetime.min.replace(tzinfo=UTC)
    items = []
    messages = Message.objects.filter(
        receiver=user, read_at__isnull=True, created_at__gte=since
    ).select_related('sender', 'dataset')
    for item in messages:
        items.append({
            'type': 'message', 'id': item.message_id, 'created_at': item.created_at,
            'title': f'Mensagem de {item.sender.nome}', 'dataset_id': item.dataset_id,
            'user_id': item.sender_id,
        })
    accesses = DatasetAccess.objects.filter(
        user=user, decided_at__isnull=False, decided_at__gte=since
    ).select_related('dataset')
    for item in accesses:
        items.append({
            'type': 'access', 'id': item.access_id, 'created_at': item.decided_at,
            'title': f'Acesso {item.status}: {item.dataset.name}', 'dataset_id': item.dataset_id,
        })
    reviews = Review.objects.filter(
        dataset__owner=user, created_at__gte=since
    ).select_related('dataset', 'user')
    for item in reviews:
        items.append({
            'type': 'review', 'id': item.review_id, 'created_at': item.created_at,
            'title': f'Nova review de {item.user.nome} em {item.dataset.name}',
            'dataset_id': item.dataset_id,
        })
    certifications = Certification.objects.filter(
        dataset__owner=user, decided_at__isnull=False, decided_at__gte=since
    ).select_related('dataset')
    for item in certifications:
        items.append({
            'type': 'certification', 'id': item.cert_id, 'created_at': item.decided_at,
            'title': f'Certificação {item.status}: {item.dataset.name}',
            'dataset_id': item.dataset_id,
        })
    return sorted(items, key=lambda item: item['created_at'], reverse=True)


notification_router = Router(tags=['Notificações'])


@notification_router.get('', auth=django_auth)
def list_notifications(request: HttpRequest, since: datetime | None = None):
    return notification_items(request.auth, since)


@router.get('', auth=django_auth)
def list_users(request: HttpRequest, q: str = ''):
    require_admin(request)
    users = User.objects.all()
    if q:
        users = users.filter(Q(nome__icontains=q) | Q(email__icontains=q))
    return [_user_dict(user) for user in users.order_by('nome')]


@router.get('/directory', auth=django_auth)
def user_directory(request: HttpRequest, q: str = ''):
    if request.auth.is_suspended:
        raise HttpError(403, 'Conta suspensa ou banida')
    users = User.objects.exclude(user_id=request.auth.user_id)
    if q:
        users = users.filter(Q(nome__icontains=q) | Q(affiliation__icontains=q))
    return list(users.order_by('nome').values('user_id', 'nome', 'affiliation')[:50])


@router.post('', auth=django_auth)
def create_user(request: HttpRequest, payload: Body[dict]):
    require_admin(request)
    email = (payload.get('email') or '').strip().lower()
    nome = (payload.get('nome') or '').strip()
    password = payload.get('password') or ''
    if not email or not nome or len(password) < 8:
        raise HttpError(400, 'Email, nome e password com pelo menos 8 caracteres são obrigatórios')
    if User.objects.filter(email__iexact=email).exists():
        raise HttpError(409, 'Já existe um utilizador com este email')
    roles = payload.get('roles', ['investigador'])
    valid_roles = {'investigador', 'contribuidor', 'moderador', 'admin'}
    if not isinstance(roles, list) or not roles or not set(roles) <= valid_roles:
        raise HttpError(400, 'Roles inválidos')
    user = User.objects.create_user(
        email=email, nome=nome, password=password,
        role=','.join(roles), affiliation=payload.get('affiliation'),
    )
    log_action(request.auth.email, 'utilizador_criado', f'user_id={user.user_id}')
    return _user_dict(user)


@router.delete('/{user_id}', auth=django_auth)
def delete_user(request: HttpRequest, user_id: int):
    admin = require_admin(request)
    if user_id == admin.user_id:
        raise HttpError(403, 'Não podes remover a tua própria conta')
    try:
        user = User.objects.get(user_id=user_id)
    except User.DoesNotExist:
        raise HttpError(404, 'Utilizador não encontrado') from None

    user.nome = 'Conta eliminada'
    user.email = f'deleted-{user.user_id}@deleted.argus.local'
    user.affiliation = None
    user.role = 'investigador'
    user.flags = ','.join(sorted((user.flag_set | {'banido'}) - {'verificado', 'sinalizado'}))
    user.set_unusable_password()
    user.save()
    log_action(admin.email, 'utilizador_eliminado', f'user_id={user_id}')
    return {'success': True}


@router.patch('/{user_id}', auth=django_auth)
def update_user(request: HttpRequest, user_id: int, payload: Body[dict]):
    admin = require_admin(request)
    try:
        user = User.objects.get(user_id=user_id)
    except User.DoesNotExist:
        raise HttpError(404, 'Utilizador não encontrado') from None
    if 'roles' in payload:
        if user.user_id == admin.user_id:
            raise HttpError(403, 'Não podes alterar os teus próprios roles')
        roles = payload['roles']
        valid = {'investigador', 'contribuidor', 'moderador', 'admin'}
        if not isinstance(roles, list) or not roles or not set(roles) <= valid:
            raise HttpError(400, 'Roles inválidos')
        user.role = ','.join(sorted(set(roles)))
    if 'flags' in payload:
        flags = payload['flags']
        valid = {'suspenso', 'banido', 'verificado', 'sinalizado'}
        if not isinstance(flags, list) or not set(flags) <= valid:
            raise HttpError(400, 'Flags inválidas')
        if user.user_id == admin.user_id and ({'suspenso', 'banido'} & set(flags)):
            raise HttpError(403, 'Não podes suspender ou banir a tua própria conta')
        user.flags = ','.join(sorted(set(flags)))
    if 'nome' in payload:
        user.nome = (payload['nome'] or '').strip()[:150]
    if 'affiliation' in payload:
        user.affiliation = (payload['affiliation'] or '').strip()[:200] or None
    user.save()
    log_action(admin.email, 'utilizador_atualizado', f'user_id={user_id}')
    return _user_dict(user)


@router.get('/audit/log', auth=django_auth)
def audit_log(request: HttpRequest, date: str | None = None):
    require_admin(request)
    from django.conf import settings
    day = date or timezone.now().strftime('%Y_%m_%d')
    try:
        datetime.strptime(day, '%Y_%m_%d')
    except ValueError:
        raise HttpError(400, 'date tem de usar o formato YYYY_MM_DD') from None
    path = settings.AUDIT_LOG_DIR / f'{day}.log'
    if not path.is_file():
        return {'date': day, 'lines': []}
    return {'date': day, 'lines': path.read_text(encoding='utf-8').splitlines()}
