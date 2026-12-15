from django.db import models


class Review(models.Model):
    review_id = models.BigAutoField(primary_key=True)
    dataset = models.ForeignKey(
        'datasets.Dataset', on_delete=models.CASCADE, db_column='dataset_id',
        related_name='reviews',
    )
    user = models.ForeignKey(
        'users.User', on_delete=models.CASCADE, db_column='user_id',
        related_name='reviews',
    )
    rating = models.SmallIntegerField()
    comment = models.CharField(max_length=500, null=True, blank=True)
    hidden = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'reviews'
        managed = False


class Report(models.Model):
    report_id = models.BigAutoField(primary_key=True)
    reporter = models.ForeignKey(
        'users.User', on_delete=models.DO_NOTHING, db_column='reporter_id',
        related_name='reports_created',
    )
    dataset = models.ForeignKey(
        'datasets.Dataset', on_delete=models.CASCADE, db_column='dataset_id',
        related_name='reports', null=True, blank=True,
    )
    target_user = models.ForeignKey(
        'users.User', on_delete=models.CASCADE, db_column='target_user_id',
        related_name='reports_received', null=True, blank=True,
    )
    category = models.CharField(max_length=30)
    description = models.TextField()
    status = models.CharField(max_length=15, default='aberto')
    resolved_by = models.ForeignKey(
        'users.User', on_delete=models.SET_NULL, db_column='resolved_by',
        related_name='reports_resolved', null=True, blank=True,
    )
    resolved_at = models.DateTimeField(null=True, blank=True)
    resolution_note = models.TextField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'reports'
        managed = False


class Certification(models.Model):
    cert_id = models.BigAutoField(primary_key=True)
    dataset = models.ForeignKey(
        'datasets.Dataset', on_delete=models.CASCADE, db_column='dataset_id',
        related_name='certifications',
    )
    status = models.CharField(max_length=15, default='pendente')
    robot_desc = models.TextField()
    env_desc = models.TextField()
    evidence_path = models.CharField(max_length=500, null=True, blank=True)
    requested_at = models.DateTimeField(auto_now_add=True)
    decided_by = models.ForeignKey(
        'users.User', on_delete=models.SET_NULL, db_column='decided_by',
        related_name='certification_decisions', null=True, blank=True,
    )
    decided_at = models.DateTimeField(null=True, blank=True)
    decision_note = models.TextField(null=True, blank=True)

    class Meta:
        db_table = 'certifications'
        managed = False


class Message(models.Model):
    message_id = models.BigAutoField(primary_key=True)
    dataset = models.ForeignKey(
        'datasets.Dataset', on_delete=models.CASCADE, db_column='dataset_id',
        related_name='messages', null=True, blank=True,
    )
    sender = models.ForeignKey(
        'users.User', on_delete=models.CASCADE, db_column='sender_id',
        related_name='messages_sent',
    )
    receiver = models.ForeignKey(
        'users.User', on_delete=models.CASCADE, db_column='receiver_id',
        related_name='messages_received',
    )
    parent = models.ForeignKey(
        'self', on_delete=models.CASCADE, db_column='parent_id',
        related_name='replies', null=True, blank=True,
    )
    body = models.TextField()
    created_at = models.DateTimeField(auto_now_add=True)
    read_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        db_table = 'messages'
        managed = False
