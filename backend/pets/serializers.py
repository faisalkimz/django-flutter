from django.contrib.auth import get_user_model
from rest_framework import serializers

from .models import Category, Favorite, Pet, PetMedia, Tag


class CategorySerializer(serializers.ModelSerializer):
    class Meta:
        model = Category
        fields = ["id", "name", "slug", "icon"]


class TagSerializer(serializers.ModelSerializer):
    class Meta:
        model = Tag
        fields = ["id", "name", "slug", "color_hex"]


class PetMediaSerializer(serializers.ModelSerializer):
    class Meta:
        model = PetMedia
        fields = ["id", "image_url", "is_primary", "order"]


class PetListSerializer(serializers.ModelSerializer):
    category = CategorySerializer(read_only=True)
    tags = TagSerializer(many=True, read_only=True)
    age_display = serializers.CharField(source="age_label", read_only=True)
    is_favorite = serializers.SerializerMethodField()

    class Meta:
        model = Pet
        fields = [
            "id",
            "name",
            "breed",
            "sex",
            "age_years",
            "age_display",
            "distance_km",
            "price_usd",
            "cover_image",
            "category",
            "tags",
            "is_featured",
            "is_favorite",
        ]

    def get_is_favorite(self, obj: Pet) -> bool:
        user = self.context.get("request").user
        if not user or not user.is_authenticated:
            return False
        return obj.favorited_by.filter(user=user).exists()


class PetDetailSerializer(PetListSerializer):
    media = PetMediaSerializer(many=True, read_only=True)

    class Meta(PetListSerializer.Meta):
        fields = PetListSerializer.Meta.fields + [
            "description",
            "temperament",
            "media",
            "created_at",
        ]


class FavoriteSerializer(serializers.ModelSerializer):
    pet = PetListSerializer(read_only=True)
    pet_id = serializers.PrimaryKeyRelatedField(
        queryset=Pet.objects.all(), source="pet", write_only=True
    )

    class Meta:
        model = Favorite
        fields = ["id", "pet", "pet_id", "created_at"]

    def create(self, validated_data):
        user = self.context["request"].user
        favorite, _ = Favorite.objects.get_or_create(user=user, **validated_data)
        return favorite

