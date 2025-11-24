"""
Celery configuration for asynchronous task processing.
"""

import os
from celery import Celery
from celery.schedules import crontab

# Set default Django settings module
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'config.settings')

app = Celery('bar_club_management')

# Load configuration from Django settings with CELERY_ prefix
app.config_from_object('django.conf:settings', namespace='CELERY')

# Auto-discover tasks from all installed apps
app.autodiscover_tasks()


# Celery Beat schedule for periodic tasks
app.conf.beat_schedule = {
    # Check for low stock every hour
    'check-low-stock': {
        'task': 'apps.inventory.tasks.check_low_stock',
        'schedule': crontab(minute=0),  # Every hour
    },

    # Generate daily sales reports at midnight
    'generate-daily-sales-report': {
        'task': 'apps.analytics.tasks.generate_daily_sales_report',
        'schedule': crontab(hour=0, minute=0),  # Midnight
    },

    # Check for suspicious activities every 30 minutes
    'check-suspicious-activities': {
        'task': 'apps.security.tasks.check_suspicious_activities',
        'schedule': crontab(minute='*/30'),  # Every 30 minutes
    },

    # Cleanup old audit logs monthly
    'cleanup-old-audit-logs': {
        'task': 'apps.security.tasks.cleanup_old_audit_logs',
        'schedule': crontab(day_of_month=1, hour=2, minute=0),  # 1st of month at 2am
    },

    # Process pending sync queue items every 5 minutes
    'process-sync-queue': {
        'task': 'apps.sync.tasks.process_sync_queue',
        'schedule': crontab(minute='*/5'),  # Every 5 minutes
    },
}


@app.task(bind=True, ignore_result=True)
def debug_task(self):
    """Debug task for testing Celery."""
    print(f'Request: {self.request!r}')
