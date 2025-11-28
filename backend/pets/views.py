from django.db.models import Q
from rest_framework import mixins, permissions, viewsets
from rest_framework.decorators import action
from rest_framework.response import Response

from .models import Category, Favorite, Pet, Tag
from .serializers import (
    CategorySerializer,
    FavoriteSerializer,
    PetDetailSerializer,
    PetListSerializer,
    TagSerializer,
)


class CategoryViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = Category.objects.all()
    serializer_class = CategorySerializer


class TagViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = Tag.objects.all()
    serializer_class = TagSerializer


class PetViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = (
        Pet.objects.select_related("category")
        .prefetch_related("tags", "media")
        .all()
    )

    def get_serializer_class(self):
        if self.action == "retrieve":
            return PetDetailSerializer
        return PetListSerializer

    def get_queryset(self):
        queryset = self.queryset
        params = self.request.query_params

        category_slug = params.get("category")
        if category_slug:
            queryset = queryset.filter(category__slug=category_slug)

        tag_slug = params.get("tag")
        if tag_slug:
            queryset = queryset.filter(tags__slug=tag_slug)

        featured = params.get("featured")
        if featured == "true":
            queryset = queryset.filter(is_featured=True)

        search = params.get("q")
        if search:
            queryset = queryset.filter(
                Q(name__icontains=search) | Q(breed__icontains=search)
            )

        return queryset.distinct()

    @action(detail=False)
    def featured(self, request):
        serializer = self.get_serializer(
            self.get_queryset().filter(is_featured=True)[:5], many=True
        )
        return Response(serializer.data)


class FavoriteViewSet(
    mixins.ListModelMixin,
    mixins.CreateModelMixin,
    mixins.DestroyModelMixin,
    viewsets.GenericViewSet,
):
    serializer_class = FavoriteSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return Favorite.objects.filter(user=self.request.user).select_related("pet")
