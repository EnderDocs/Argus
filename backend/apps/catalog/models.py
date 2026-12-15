from django.db import models


class DatasetCatalog(models.Model):
    """Leitura da vista SQL vw_dataset_catalog."""

    dataset_id = models.BigIntegerField(primary_key=True)
    owner_id = models.BigIntegerField()
    owner_name = models.CharField(max_length=150)
    owner_affiliation = models.CharField(max_length=200, null=True)
    name = models.CharField(max_length=200)
    description = models.TextField()
    dataset_version = models.CharField(max_length=100)
    visibility = models.CharField(max_length=10)
    price = models.DecimalField(max_digits=10, decimal_places=2)
    sample_rate = models.DecimalField(max_digits=10, decimal_places=3, null=True)
    device_model = models.CharField(max_length=150, null=True)
    connection = models.CharField(max_length=10)
    downloads = models.IntegerField()
    review_count = models.IntegerField()
    avg_rating = models.DecimalField(max_digits=4, decimal_places=2, null=True)
    reviews_bom = models.IntegerField()
    reviews_neutra = models.IntegerField()
    reviews_mau = models.IntegerField()
    qualitative_label = models.CharField(max_length=20)
    is_certified = models.BooleanField()
    created_at = models.DateTimeField()
    updated_at = models.DateTimeField()

    class Meta:
        db_table = 'vw_dataset_catalog'
        managed = False
