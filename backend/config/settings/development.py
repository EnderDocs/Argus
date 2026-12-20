from .base import *

# O modo de desenvolvimento é sempre explicitamente local e não se propaga
# para deploys quando DJANGO_DEBUG não foi definido no ambiente.
DEBUG = True

# Permitir todas as origens em desenvolvimento para testes rápidos
CORS_ALLOW_ALL_ORIGINS = True
