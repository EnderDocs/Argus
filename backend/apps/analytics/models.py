from django.db import models


class AdminDashboard(models.Model):
    total_users = models.IntegerField(primary_key=True)
    suspended_users = models.IntegerField()
    flagged_users = models.IntegerField()
    total_datasets = models.IntegerField()
    published_datasets = models.IntegerField()
    total_downloads = models.IntegerField()
    open_reports = models.IntegerField()
    pending_certifications = models.IntegerField()
    pending_payments = models.IntegerField()

    class Meta:
        db_table = 'vw_admin_dashboard'
        managed = False


class RoleDistribution(models.Model):
    role = models.CharField(max_length=30, primary_key=True)
    total = models.IntegerField()

    class Meta:
        db_table = 'vw_role_distribution'
        managed = False


class MonthlyDownloads(models.Model):
    year_month = models.CharField(max_length=7, primary_key=True)
    total_downloads = models.IntegerField()
    unique_users = models.IntegerField()
    active_datasets = models.IntegerField()

    class Meta:
        db_table = 'vw_monthly_downloads'
        managed = False
