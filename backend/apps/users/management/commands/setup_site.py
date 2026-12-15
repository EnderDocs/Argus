from django.conf import settings
from django.contrib.sites.models import Site
from django.core.management.base import BaseCommand


class Command(BaseCommand):
    help = 'Sincroniza o django_site com o host local (nome e dominio).'

    def add_arguments(self, parser):
        parser.add_argument('--domain', default='localhost:8000')
        parser.add_argument('--name', default='Argus')

    def handle(self, *args, **options):
        site, _ = Site.objects.update_or_create(
            pk=settings.SITE_ID,
            defaults={'domain': options['domain'], 'name': options['name']},
        )
        self.stdout.write(self.style.SUCCESS(f'Site {site.pk}: {site.name} -> {site.domain}'))
