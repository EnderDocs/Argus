from django.db import models


class DatasetAccess(models.Model):
    access_id = models.BigAutoField(primary_key=True)
    dataset = models.ForeignKey(
        'datasets.Dataset', on_delete=models.CASCADE, db_column='dataset_id',
        related_name='access_requests',
    )
    user = models.ForeignKey(
        'users.User', on_delete=models.CASCADE, db_column='user_id',
        related_name='access_requests',
    )
    status = models.CharField(max_length=15, default='pendente')
    justification = models.TextField()
    proof_path = models.CharField(max_length=500, null=True, blank=True)
    requested_at = models.DateTimeField(auto_now_add=True)
    decided_by = models.ForeignKey(
        'users.User', on_delete=models.SET_NULL, db_column='decided_by',
        related_name='access_decisions', null=True, blank=True,
    )
    decided_at = models.DateTimeField(null=True, blank=True)
    decision_note = models.TextField(null=True, blank=True)

    class Meta:
        db_table = 'dataset_access'
        managed = False


class Download(models.Model):
    download_id = models.BigAutoField(primary_key=True)
    dataset = models.ForeignKey(
        'datasets.Dataset', on_delete=models.CASCADE, db_column='dataset_id',
        related_name='download_events',
    )
    user = models.ForeignKey(
        'users.User', on_delete=models.CASCADE, db_column='user_id',
        related_name='download_events',
    )
    downloaded_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'downloads'
        managed = False
