from django.contrib import admin
from django.contrib.auth.admin import UserAdmin as BaseUserAdmin

from .models import User


@admin.register(User)
class UserAdmin(BaseUserAdmin):
    ordering = ('email',)
    list_display = ('email', 'nome', 'role', 'flags', 'affiliation', 'created_at')
    search_fields = ('email', 'nome')
    list_filter = ('role', 'flags')
    filter_horizontal = ()
    fieldsets = (
        (None, {'fields': ('email', 'password')}),
        ('Perfil', {'fields': ('nome', 'affiliation')}),
        ('Permissoes', {'fields': ('role', 'flags')}),
        ('Datas', {'fields': ('last_login', 'created_at')}),
    )
    add_fieldsets = (
        (None, {
            'classes': ('wide',),
            'fields': ('email', 'nome', 'password1', 'password2', 'role'),
        }),
    )
    readonly_fields = ('created_at',)
