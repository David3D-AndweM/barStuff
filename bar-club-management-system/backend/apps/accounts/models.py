"""
User and authentication models for the Bar/Club Management System.
"""

from django.contrib.auth.models import AbstractBaseUser, PermissionsMixin, BaseUserManager
from django.db import models
from django.utils import timezone
from django.utils.translation import gettext_lazy as _


class UserManager(BaseUserManager):
    """Custom user manager for User model."""

    def create_user(self, username, email, password=None, **extra_fields):
        """Create and save a regular user."""
        if not username:
            raise ValueError(_('The Username field must be set'))
        if not email:
            raise ValueError(_('The Email field must be set'))

        email = self.normalize_email(email)
        user = self.model(username=username, email=email, **extra_fields)
        user.set_password(password)
        user.save(using=self._db)
        return user

    def create_superuser(self, username, email, password=None, **extra_fields):
        """Create and save a superuser."""
        extra_fields.setdefault('is_staff', True)
        extra_fields.setdefault('is_superuser', True)
        extra_fields.setdefault('is_active', True)
        extra_fields.setdefault('role', 'OWNER')

        if extra_fields.get('is_staff') is not True:
            raise ValueError(_('Superuser must have is_staff=True.'))
        if extra_fields.get('is_superuser') is not True:
            raise ValueError(_('Superuser must have is_superuser=True.'))

        return self.create_user(username, email, password, **extra_fields)


class User(AbstractBaseUser, PermissionsMixin):
    """
    Custom User model for the Bar/Club Management System.

    Supports different user roles:
    - Owner: Full access to all stores and features
    - Manager: Manages daily operations, approves requests
    - Waiter: Takes customer orders
    - Cashier: Processes payments
    - Storeman: Manages inventory
    """

    class Role(models.TextChoices):
        OWNER = 'OWNER', _('Owner')
        MANAGER = 'MANAGER', _('Manager')
        WAITER = 'WAITER', _('Waiter')
        CASHIER = 'CASHIER', _('Cashier')
        STOREMAN = 'STOREMAN', _('Storeman')

    # Basic Information
    username = models.CharField(
        _('username'),
        max_length=150,
        unique=True,
        help_text=_('Required. 150 characters or fewer.'),
        error_messages={
            'unique': _('A user with that username already exists.'),
        },
    )
    email = models.EmailField(_('email address'), unique=True)
    first_name = models.CharField(_('first name'), max_length=150, blank=True)
    last_name = models.CharField(_('last name'), max_length=150, blank=True)
    phone = models.CharField(_('phone number'), max_length=20, blank=True)

    # Role and Permissions
    role = models.CharField(
        _('role'),
        max_length=10,
        choices=Role.choices,
        default=Role.WAITER,
        help_text=_('User role determines access level and permissions.'),
    )

    # Store Assignment (for non-owners)
    # Owners can access all stores, others are assigned to specific stores
    assigned_stores = models.ManyToManyField(
        'stores.Store',
        related_name='staff',
        blank=True,
        help_text=_('Stores this user has access to.'),
    )

    # Bar/Till Assignment (for waiters, cashiers)
    assigned_bars = models.ManyToManyField(
        'stores.BarTill',
        related_name='staff',
        blank=True,
        help_text=_('Bars/tills this user is assigned to.'),
    )

    # Status
    is_active = models.BooleanField(
        _('active'),
        default=True,
        help_text=_('Designates whether this user should be treated as active.'),
    )
    is_staff = models.BooleanField(
        _('staff status'),
        default=False,
        help_text=_('Designates whether the user can log into the admin site.'),
    )

    # Timestamps
    date_joined = models.DateTimeField(_('date joined'), default=timezone.now)
    last_login = models.DateTimeField(_('last login'), blank=True, null=True)

    # Two-Factor Authentication (for owners)
    two_factor_enabled = models.BooleanField(
        _('two-factor authentication enabled'),
        default=False,
    )
    two_factor_secret = models.CharField(
        _('two-factor secret'),
        max_length=32,
        blank=True,
    )

    # Manager
    objects = UserManager()

    # Authentication
    USERNAME_FIELD = 'username'
    EMAIL_FIELD = 'email'
    REQUIRED_FIELDS = ['email']

    class Meta:
        verbose_name = _('user')
        verbose_name_plural = _('users')
        ordering = ['-date_joined']
        indexes = [
            models.Index(fields=['username']),
            models.Index(fields=['email']),
            models.Index(fields=['role']),
        ]

    def __str__(self):
        return f"{self.username} ({self.get_role_display()})"

    def get_full_name(self):
        """Return the first_name plus the last_name, with a space in between."""
        full_name = f"{self.first_name} {self.last_name}".strip()
        return full_name or self.username

    def get_short_name(self):
        """Return the short name for the user."""
        return self.first_name or self.username

    @property
    def is_owner(self):
        """Check if user is an owner."""
        return self.role == self.Role.OWNER

    @property
    def is_manager(self):
        """Check if user is a manager."""
        return self.role == self.Role.MANAGER

    @property
    def is_waiter(self):
        """Check if user is a waiter."""
        return self.role == self.Role.WAITER

    @property
    def is_cashier(self):
        """Check if user is a cashier."""
        return self.role == self.Role.CASHIER

    @property
    def is_storeman(self):
        """Check if user is a storeman."""
        return self.role == self.Role.STOREMAN

    def has_store_access(self, store):
        """Check if user has access to a specific store."""
        if self.is_owner:
            return True
        return self.assigned_stores.filter(pk=store.pk).exists()

    def has_bar_access(self, bar_till):
        """Check if user has access to a specific bar/till."""
        if self.is_owner or self.is_manager:
            return True
        return self.assigned_bars.filter(pk=bar_till.pk).exists()
