from django.contrib.auth import get_user_model
from django.core.management.base import BaseCommand
from rest_framework.authtoken.models import Token

from pets.models import Category, Pet, PetMedia, Tag


class Command(BaseCommand):
    help = "Seed demo data for the pet adoption experience."

    def handle(self, *args, **options):
        categories = [
            {"name": "Dog", "slug": "dog", "icon": "🐶"},
            {"name": "Cat", "slug": "cat", "icon": "🐱"},
            {"name": "Birds", "slug": "birds", "icon": "🐦"},
            {"name": "Fish", "slug": "fish", "icon": "🐠"},
        ]
        for order, data in enumerate(categories):
            Category.objects.update_or_create(
                slug=data["slug"], defaults={**data, "order": order}
            )

        tags = [
            {"name": "Good with Kids", "slug": "kids", "color_hex": "#FCEED6"},
            {"name": "Energetic", "slug": "energetic", "color_hex": "#E0F1FF"},
            {"name": "Loyal", "slug": "loyal", "color_hex": "#E8FADF"},
            {"name": "Friendly", "slug": "friendly", "color_hex": "#F1DEFF"},
            {"name": "Fluffy", "slug": "fluffy", "color_hex": "#FFE6EB"},
        ]
        tag_map = {}
        for tag in tags:
            obj, _ = Tag.objects.update_or_create(slug=tag["slug"], defaults=tag)
            tag_map[tag["slug"]] = obj

        pets = [
            {
                "name": "Luna",
                "category": "dog",
                "breed": "Siberian Husky",
                "sex": Pet.SEX_FEMALE,
                "age_years": 3,
                "age_label": "3 years",
                "distance_km": 0.9,
                "price_usd": 820,
                "description": "Luna is a snow-loving beauty who enjoys long walks and cuddles. She is leash-trained, friendly with kids, and dreams of a family who loves adventures.",
                "temperament": "Energetic • Loyal • Gentle",
                "cover_image": "https://images.unsplash.com/photo-1507146426996-ef05306b995a",
                "is_featured": True,
                "tags": ["kids", "energetic", "loyal"],
                "media": [
                    "https://images.unsplash.com/photo-1507149833265-60c372daea22",
                    "https://images.unsplash.com/photo-1507149833265-60c372daea22",
                ],
            },
            {
                "name": "Oliver",
                "category": "cat",
                "breed": "Orange Tabby",
                "sex": Pet.SEX_MALE,
                "age_years": 2,
                "age_label": "2 years",
                "distance_km": 1.2,
                "price_usd": 210,
                "description": "Oliver is a curious couch companion who loves sun spots and soft blankets. He is low-maintenance and ready to charm anyone with his big green eyes.",
                "temperament": "Curious • Calm • Affectionate",
                "cover_image": "https://images.unsplash.com/photo-1518791841217-8f162f1e1131",
                "is_featured": True,
                "tags": ["friendly", "fluffy"],
                "media": [
                    "https://images.unsplash.com/photo-1504208434309-cb69f4fe52b0",
                ],
            },
            {
                "name": "Sunny",
                "category": "birds",
                "breed": "Sun Conure",
                "sex": Pet.SEX_FEMALE,
                "age_years": 1,
                "age_label": "1 year",
                "distance_km": 3.5,
                "price_usd": 150,
                "description": "Sunny is a vibrant conure with a playful personality. She mimics short phrases and loves fresh fruit snacks.",
                "temperament": "Playful • Vocal • Social",
                "cover_image": "https://images.unsplash.com/photo-1501706362039-c6e08e4b78ba",
                "is_featured": False,
                "tags": ["energetic"],
                "media": [
                    "https://images.unsplash.com/photo-1501706362039-c6e08e4b78ba",
                ],
            },
        ]

        for pet_data in pets:
            category = Category.objects.get(slug=pet_data.pop("category"))
            tag_slugs = pet_data.pop("tags", [])
            media_urls = pet_data.pop("media", [])

            pet, _ = Pet.objects.update_or_create(
                name=pet_data["name"],
                defaults={**pet_data, "category": category},
            )
            pet.tags.set([tag_map[slug] for slug in tag_slugs])
            pet.media.all().delete()
            for order, url in enumerate(media_urls):
                PetMedia.objects.create(
                    pet=pet, image_url=url, is_primary=order == 0, order=order
                )

        User = get_user_model()
        demo_user, created = User.objects.get_or_create(
            username="demo_user", defaults={"email": "demo@pets.app"}
        )
        if created:
            demo_user.set_password("demo1234")
            demo_user.save()
        Token.objects.get_or_create(user=demo_user)

        self.stdout.write(self.style.SUCCESS("Demo data ready."))

