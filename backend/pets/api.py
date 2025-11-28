from rest_framework.routers import DefaultRouter

from .views import CategoryViewSet, FavoriteViewSet, PetViewSet, TagViewSet

router = DefaultRouter()
router.register("categories", CategoryViewSet, basename="category")
router.register("tags", TagViewSet, basename="tag")
router.register("pets", PetViewSet, basename="pet")
router.register("favorites", FavoriteViewSet, basename="favorite")

urlpatterns = router.urls

