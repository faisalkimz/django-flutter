from django.conf import settings
from django.db import models


class Category(models.Model):
    name = models.CharField(max_length=100)
    slug = models.SlugField(unique=True)
    icon = models.CharField(
        max_length=32, blank=True, help_text="Emoji or short label used by the UI."
    )
    order = models.PositiveIntegerField(default=0)

    class Meta:
        ordering = ["order", "name"]

    def __str__(self) -> str:
        return self.name


class Tag(models.Model):
    name = models.CharField(max_length=80)
    slug = models.SlugField(unique=True)
    color_hex = models.CharField(
        max_length=7, default="#EFEFEF", help_text="Hex color used for chips."
    )

    class Meta:
        ordering = ["name"]

    def __str__(self) -> str:
        return self.name


class Pet(models.Model):
    SEX_MALE = "male"
    SEX_FEMALE = "female"
    SEX_CHOICES = [
        (SEX_MALE, "Male"),
        (SEX_FEMALE, "Female"),
    ]

    name = models.CharField(max_length=120)
    category = models.ForeignKey(
        Category, on_delete=models.CASCADE, related_name="pets"
    )
    breed = models.CharField(max_length=120)
    sex = models.CharField(max_length=10, choices=SEX_CHOICES)
    age_years = models.DecimalField(max_digits=4, decimal_places=1)
    age_label = models.CharField(max_length=80, default="Adult")
    distance_km = models.DecimalField(max_digits=5, decimal_places=1, default=0)
    price_usd = models.DecimalField(
        max_digits=8, decimal_places=2, null=True, blank=True
    )
    description = models.TextField()
    temperament = models.CharField(max_length=120, blank=True)
    cover_image = models.URLField()
    is_featured = models.BooleanField(default=False)
    tags = models.ManyToManyField(Tag, related_name="pets", blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ["-is_featured", "name"]

    def __str__(self) -> str:
        return self.name

    @property
    def age_display(self) -> str:
        return self.age_label or f"{self.age_years} yrs"


class PetMedia(models.Model):
    pet = models.ForeignKey(Pet, on_delete=models.CASCADE, related_name="media")
    image_url = models.URLField()
    is_primary = models.BooleanField(default=False)
    order = models.PositiveIntegerField(default=0)

    class Meta:
        ordering = ["order"]

    def __str__(self) -> str:
        return f"{self.pet.name} media"


class Favorite(models.Model):
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="favorites"
    )
    pet = models.ForeignKey(Pet, on_delete=models.CASCADE, related_name="favorited_by")
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        unique_together = ("user", "pet")
        ordering = ["-created_at"]

    def __str__(self) -> str:
        return f"{self.user} ❤️ {self.pet}"
