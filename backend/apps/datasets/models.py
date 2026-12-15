from django.db import models


class Dataset(models.Model):
    """Dataset (tabela `datasets` gerida por SQL, não por migrações)."""

    dataset_id = models.BigAutoField(primary_key=True)
    owner = models.ForeignKey(
        'users.User',
        on_delete=models.DO_NOTHING,
        db_column='owner_id',
        related_name='datasets',
    )
    name = models.CharField(max_length=200)
    description = models.TextField()
    dataset_version = models.CharField(max_length=100, default='v1.0')
    visibility = models.CharField(max_length=10, default='publico')
    status = models.CharField(max_length=10, default='publicado')
    price = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    sample_rate = models.DecimalField(
        max_digits=10, decimal_places=3, null=True, blank=True
    )
    device_model = models.CharField(max_length=150, null=True, blank=True)
    connection = models.CharField(max_length=10, default='wired')
    file_path = models.CharField(max_length=500)
    preview_json = models.JSONField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'datasets'
        managed = False

    def __str__(self):
        return self.name


class DatasetSensor(models.Model):
    sensor_id = models.BigAutoField(primary_key=True)
    dataset = models.ForeignKey(
        Dataset,
        on_delete=models.CASCADE,
        db_column='dataset_id',
        related_name='sensors',
    )
    model = models.CharField(max_length=120)
    position = models.CharField(max_length=120)
    details = models.TextField(null=True, blank=True)

    class Meta:
        db_table = 'dataset_sensors'
        managed = False


class Tag(models.Model):
    tag_id = models.BigAutoField(primary_key=True)
    name = models.CharField(max_length=60, unique=True)

    class Meta:
        db_table = 'tags'
        managed = False

    def __str__(self):
        return self.name


class DatasetTag(models.Model):
    dataset = models.ForeignKey(
        Dataset, on_delete=models.CASCADE, db_column='dataset_id',
        related_name='dataset_tags',
    )
    tag = models.ForeignKey(
        Tag, on_delete=models.CASCADE, db_column='tag_id',
        related_name='dataset_tags',
    )

    class Meta:
        db_table = 'dataset_tags'
        managed = False
        unique_together = (('dataset', 'tag'),)
