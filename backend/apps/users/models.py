from typing import ClassVar

from django.contrib.auth.models import AbstractBaseUser, BaseUserManager
from django.db import models


class UserManager(BaseUserManager):
    use_in_migrations = True

    def create_user(self, email, nome, password=None, **extra_fields):
        if not email:
            raise ValueError('O email é obrigatório')
        email = self.normalize_email(email)
        user = self.model(email=email, nome=nome, **extra_fields)
        user.set_password(password)
        user.save(using=self._db)
        return user

    def create_superuser(self, email, nome, password=None, **extra_fields):
        extra_fields.setdefault('role', 'admin')
        extra_fields.setdefault('flags', 'verificado')
        return self.create_user(email, nome, password, **extra_fields)


class User(AbstractBaseUser):
    """Utilizador da plataforma (tabela `users` gerida por SQL, não por migrações)."""

    ROLE_CHOICES: ClassVar[list[tuple[str, str]]] = [
        ('investigador', 'Investigador'),
        ('contribuidor', 'Contribuidor'),
        ('moderador', 'Moderador'),
        ('admin', 'Administrador'),
    ]
    FLAG_CHOICES: ClassVar[list[tuple[str, str]]] = [
        ('suspenso', 'Suspenso'),
        ('banido', 'Banido'),
        ('verificado', 'Verificado'),
        ('sinalizado', 'Sinalizado'),
    ]

    user_id = models.BigAutoField(primary_key=True)
    nome = models.CharField(max_length=150)
    email = models.EmailField(max_length=255, unique=True)
    password = models.CharField(max_length=255, db_column='password_hash')
    role = models.CharField(max_length=100, default='investigador')
    flags = models.CharField(max_length=100, default='', blank=True)
    affiliation = models.CharField(max_length=200, null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    last_login = models.DateTimeField(null=True, blank=True)

    objects = UserManager()

    USERNAME_FIELD = 'email'
    REQUIRED_FIELDS: ClassVar[list[str]] = ['nome']

    class Meta:
        db_table = 'users'
        managed = False

    def __str__(self):
        return self.nome

    @property
    def roles(self) -> set[str]:
        return {r for r in (self.role or '').split(',') if r}

    @property
    def flag_set(self) -> set[str]:
        return {f for f in (self.flags or '').split(',') if f}

    def has_role(self, *roles: str) -> bool:
        return bool(self.roles.intersection(roles))

    @property
    def is_suspended(self) -> bool:
        return 'suspenso' in self.flag_set or 'banido' in self.flag_set

    @property
    def is_active(self) -> bool:
        # Contas suspensas/banidas não autenticam (RN-17), em qualquer backend.
        return not self.is_suspended

    @property
    def is_staff(self) -> bool:
        return self.has_role('admin')

    @property
    def is_superuser(self) -> bool:
        return self.has_role('admin')

    def has_perm(self, perm, obj=None):
        return self.is_staff

    def has_module_perms(self, app_label):
        return self.is_staff
