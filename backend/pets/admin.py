from django.contrib import admin

from .models import Category, Favorite, Pet, PetMedia, Tag


class PetMediaInline(admin.TabularInline):
    model = PetMedia
    extra = 1


@admin.register(Pet)
class PetAdmin(admin.ModelAdmin):
    list_display = ("name", "category", "breed", "sex", "is_featured")
    list_filter = ("category", "sex", "is_featured")
    search_fields = ("name", "breed")
    inlines = [PetMediaInline]
    filter_horizontal = ("tags",)


@admin.register(Category)
class CategoryAdmin(admin.ModelAdmin):
    prepopulated_fields = {"slug": ("name",)}
    list_display = ("name", "icon", "order")


@admin.register(Tag)
class TagAdmin(admin.ModelAdmin):
    prepopulated_fields = {"slug": ("name",)}
    list_display = ("name", "color_hex")


@admin.register(Favorite)
class FavoriteAdmin(admin.ModelAdmin):
    list_display = ("user", "pet", "created_at")
    autocomplete_fields = ("user", "pet")
