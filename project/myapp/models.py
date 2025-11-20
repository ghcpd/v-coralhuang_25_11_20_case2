from django.db import models

from project.utils.model_cache import my_model_cache


class UserProfile(models.Model):
    user_id = models.IntegerField(unique=True)
    nickname = models.CharField(max_length=64)

    @my_model_cache("user_profile")
    def get_profile_data(self):
        """
        Simulate a relatively expensive operation that we want to cache.
        """
        return {
            "user_id": self.user_id,
            "nickname": self.nickname,
        }

    def __str__(self) -> str:
        return f"UserProfile<{self.user_id}, {self.nickname}>"
