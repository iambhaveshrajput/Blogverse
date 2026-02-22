#!/bin/bash

echo "🚀 Setting up BlogVerse..."

# Create directory structure
mkdir -p blogsite blog/management/commands users templates/blog templates/users static/blog/css static/blog/img

# ============================================================
# manage.py
# ============================================================
cat > manage.py << 'EOF'
#!/usr/bin/env python
import os
import sys

def main():
    os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'blogsite.settings')
    try:
        from django.core.management import execute_from_command_line
    except ImportError as exc:
        raise ImportError("Couldn't import Django.") from exc
    execute_from_command_line(sys.argv)

if __name__ == '__main__':
    main()
EOF

# ============================================================
# requirements.txt
# ============================================================
cat > requirements.txt << 'EOF'
Django>=4.2
cloudinary>=1.36.0
django-cloudinary-storage>=0.3.0
Pillow>=10.0.0
python-dotenv>=1.0.0
django-crispy-forms>=2.0
crispy-bootstrap5>=0.7
django-taggit>=4.0.0
django-ckeditor>=6.7.0
django-allauth>=0.57.0
django-notifications-hq>=1.8.3
whitenoise>=6.6.0
gunicorn>=21.2.0
django-hitcount>=1.3.5
EOF

# ============================================================
# .env.example
# ============================================================
cat > .env.example << 'EOF'
SECRET_KEY=django-insecure-change-this-to-a-random-string
DEBUG=True
CLOUDINARY_CLOUD_NAME=your_cloud_name_here
CLOUDINARY_API_KEY=your_api_key_here
CLOUDINARY_API_SECRET=your_api_secret_here
EOF

# ============================================================
# .gitignore
# ============================================================
cat > .gitignore << 'EOF'
__pycache__/
*.pyc
.env
db.sqlite3
staticfiles/
media/
.venv/
EOF

# ============================================================
# blogsite/__init__.py
# ============================================================
touch blogsite/__init__.py

# ============================================================
# blogsite/wsgi.py
# ============================================================
cat > blogsite/wsgi.py << 'EOF'
import os
from django.core.wsgi import get_wsgi_application
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'blogsite.settings')
application = get_wsgi_application()
EOF

# ============================================================
# blogsite/asgi.py
# ============================================================
cat > blogsite/asgi.py << 'EOF'
import os
from django.core.asgi import get_asgi_application
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'blogsite.settings')
application = get_asgi_application()
EOF

# ============================================================
# blogsite/settings.py
# ============================================================
cat > blogsite/settings.py << 'EOF'
import os
from pathlib import Path
from dotenv import load_dotenv
load_dotenv()

BASE_DIR = Path(__file__).resolve().parent.parent
SECRET_KEY = os.getenv('SECRET_KEY', 'django-insecure-change-me-in-production')
DEBUG = os.getenv('DEBUG', 'True') == 'True'
ALLOWED_HOSTS = ['*']

INSTALLED_APPS = [
    'django.contrib.admin',
    'django.contrib.auth',
    'django.contrib.contenttypes',
    'django.contrib.sessions',
    'django.contrib.messages',
    'django.contrib.staticfiles',
    'django.contrib.sites',
    'django.contrib.humanize',
    'cloudinary_storage',
    'cloudinary',
    'crispy_forms',
    'crispy_bootstrap5',
    'taggit',
    'ckeditor',
    'ckeditor_uploader',
    'allauth',
    'allauth.account',
    'allauth.socialaccount',
    'allauth.socialaccount.providers.google',
    'allauth.socialaccount.providers.github',
    'notifications',
    'hitcount',
    'blog',
    'users',
]

MIDDLEWARE = [
    'django.middleware.security.SecurityMiddleware',
    'whitenoise.middleware.WhiteNoiseMiddleware',
    'django.contrib.sessions.middleware.SessionMiddleware',
    'django.middleware.common.CommonMiddleware',
    'django.middleware.csrf.CsrfViewMiddleware',
    'django.contrib.auth.middleware.AuthenticationMiddleware',
    'django.contrib.messages.middleware.MessageMiddleware',
    'django.middleware.clickjacking.XFrameOptionsMiddleware',
    'allauth.account.middleware.AccountMiddleware',
]

ROOT_URLCONF = 'blogsite.urls'

TEMPLATES = [
    {
        'BACKEND': 'django.template.backends.django.DjangoTemplates',
        'DIRS': [BASE_DIR / 'templates'],
        'APP_DIRS': True,
        'OPTIONS': {
            'context_processors': [
                'django.template.context_processors.debug',
                'django.template.context_processors.request',
                'django.contrib.auth.context_processors.auth',
                'django.contrib.messages.context_processors.messages',
                'blog.context_processors.sidebar_data',
            ],
        },
    },
]

WSGI_APPLICATION = 'blogsite.wsgi.application'

DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.sqlite3',
        'NAME': BASE_DIR / 'db.sqlite3',
    }
}

AUTH_PASSWORD_VALIDATORS = [
    {'NAME': 'django.contrib.auth.password_validation.UserAttributeSimilarityValidator'},
    {'NAME': 'django.contrib.auth.password_validation.MinimumLengthValidator'},
    {'NAME': 'django.contrib.auth.password_validation.CommonPasswordValidator'},
    {'NAME': 'django.contrib.auth.password_validation.NumericPasswordValidator'},
]

LANGUAGE_CODE = 'en-us'
TIME_ZONE = 'UTC'
USE_I18N = True
USE_TZ = True

STATIC_URL = '/static/'
STATICFILES_DIRS = [BASE_DIR / 'static']
STATIC_ROOT = BASE_DIR / 'staticfiles'
STATICFILES_STORAGE = 'whitenoise.storage.CompressedManifestStaticFilesStorage'

DEFAULT_FILE_STORAGE = 'cloudinary_storage.storage.MediaCloudinaryStorage'
CLOUDINARY_STORAGE = {
    'CLOUD_NAME': os.getenv('CLOUDINARY_CLOUD_NAME', ''),
    'API_KEY': os.getenv('CLOUDINARY_API_KEY', ''),
    'API_SECRET': os.getenv('CLOUDINARY_API_SECRET', ''),
}

import cloudinary
cloudinary.config(
    cloud_name=os.getenv('CLOUDINARY_CLOUD_NAME', ''),
    api_key=os.getenv('CLOUDINARY_API_KEY', ''),
    api_secret=os.getenv('CLOUDINARY_API_SECRET', ''),
)

DEFAULT_AUTO_FIELD = 'django.db.models.BigAutoField'

CKEDITOR_UPLOAD_PATH = 'blog_content/'
CKEDITOR_IMAGE_BACKEND = 'pillow'
CKEDITOR_CONFIGS = {
    'default': {
        'toolbar': 'full',
        'height': 400,
        'width': '100%',
    },
}

CRISPY_ALLOWED_TEMPLATE_PACKS = 'bootstrap5'
CRISPY_TEMPLATE_PACK = 'bootstrap5'

SITE_ID = 1
AUTHENTICATION_BACKENDS = [
    'django.contrib.auth.backends.ModelBackend',
    'allauth.account.auth_backends.AuthenticationBackend',
]
LOGIN_URL = '/accounts/login/'
LOGIN_REDIRECT_URL = '/'
LOGOUT_REDIRECT_URL = '/'
ACCOUNT_EMAIL_REQUIRED = True
ACCOUNT_USERNAME_REQUIRED = True
ACCOUNT_AUTHENTICATION_METHOD = 'username_email'
ACCOUNT_EMAIL_VERIFICATION = 'optional'
ACCOUNT_SIGNUP_FORM_CLASS = 'users.forms.CustomSignupForm'

EMAIL_BACKEND = 'django.core.mail.backends.console.EmailBackend'
TAGGIT_CASE_INSENSITIVE = True
HITCOUNT_KEEP_HIT_ACTIVE = {'days': 1}
HITCOUNT_HITS_PER_IP_LIMIT = 0

from django.contrib.messages import constants as messages
MESSAGE_TAGS = {
    messages.DEBUG: 'secondary',
    messages.INFO: 'info',
    messages.SUCCESS: 'success',
    messages.WARNING: 'warning',
    messages.ERROR: 'danger',
}
EOF

# ============================================================
# blogsite/urls.py
# ============================================================
cat > blogsite/urls.py << 'EOF'
from django.contrib import admin
from django.urls import path, include
from django.conf import settings
from django.conf.urls.static import static

urlpatterns = [
    path('admin/', admin.site.urls),
    path('', include('blog.urls')),
    path('users/', include('users.urls')),
    path('accounts/', include('allauth.urls')),
    path('ckeditor/', include('ckeditor_uploader.urls')),
    path('notifications/', include('notifications.urls', namespace='notifications')),
    path('hitcount/', include('hitcount.urls', namespace='hitcount')),
]

if settings.DEBUG:
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)
EOF

# ============================================================
# blog/__init__.py + apps.py + tests.py
# ============================================================
touch blog/__init__.py blog/tests.py
cat > blog/apps.py << 'EOF'
from django.apps import AppConfig
class BlogConfig(AppConfig):
    default_auto_field = 'django.db.models.BigAutoField'
    name = 'blog'
EOF

touch blog/management/__init__.py
touch blog/management/commands/__init__.py

# ============================================================
# blog/models.py
# ============================================================
cat > blog/models.py << 'EOF'
from django.db import models
from django.contrib.auth.models import User
from django.urls import reverse
from django.utils.text import slugify
from django.utils import timezone
from ckeditor_uploader.fields import RichTextUploadingField
from taggit.managers import TaggableManager
from hitcount.models import HitCountMixin, HitCount
from django.contrib.contenttypes.fields import GenericRelation
import uuid


class Category(models.Model):
    name = models.CharField(max_length=100, unique=True)
    slug = models.SlugField(unique=True, blank=True)
    description = models.TextField(blank=True)
    icon = models.CharField(max_length=50, default='fas fa-folder')
    color = models.CharField(max_length=7, default='#6c63ff')
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        verbose_name_plural = 'Categories'
        ordering = ['name']

    def save(self, *args, **kwargs):
        if not self.slug:
            self.slug = slugify(self.name)
        super().save(*args, **kwargs)

    def __str__(self):
        return self.name

    def get_absolute_url(self):
        return reverse('blog:category_detail', kwargs={'slug': self.slug})

    def post_count(self):
        return self.posts.filter(status='published').count()


class Post(models.Model, HitCountMixin):
    STATUS_CHOICES = [
        ('draft', 'Draft'),
        ('published', 'Published'),
        ('archived', 'Archived'),
    ]
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    title = models.CharField(max_length=300)
    slug = models.SlugField(unique=True, max_length=350, blank=True)
    author = models.ForeignKey(User, on_delete=models.CASCADE, related_name='posts')
    category = models.ForeignKey(Category, on_delete=models.SET_NULL, null=True, blank=True, related_name='posts')
    thumbnail = models.ImageField(upload_to='post_thumbnails/', blank=True, null=True)
    excerpt = models.TextField(max_length=500, blank=True)
    content = RichTextUploadingField()
    tags = TaggableManager()
    status = models.CharField(max_length=10, choices=STATUS_CHOICES, default='draft')
    featured = models.BooleanField(default=False)
    allow_comments = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    published_at = models.DateTimeField(null=True, blank=True)
    hit_count_generic = GenericRelation(HitCount, object_id_field='object_pk',
                                         related_query_name='hit_count_generic_relation')

    class Meta:
        ordering = ['-published_at', '-created_at']

    def save(self, *args, **kwargs):
        if not self.slug:
            base_slug = slugify(self.title)
            slug = base_slug
            n = 1
            while Post.objects.filter(slug=slug).exists():
                slug = f'{base_slug}-{n}'
                n += 1
            self.slug = slug
        if self.status == 'published' and not self.published_at:
            self.published_at = timezone.now()
        super().save(*args, **kwargs)

    def __str__(self):
        return self.title

    def get_absolute_url(self):
        return reverse('blog:post_detail', kwargs={'slug': self.slug})

    def get_like_count(self):
        return self.likes.count()

    def get_comment_count(self):
        return self.comments.filter(parent=None, approved=True).count()

    def get_reading_time(self):
        word_count = len(self.content.split())
        return max(1, word_count // 200)

    def get_related_posts(self, count=3):
        from itertools import chain
        related = Post.objects.filter(status='published', tags__in=self.tags.all()).exclude(id=self.id).distinct()[:count]
        if related.count() < count:
            extra = Post.objects.filter(status='published', category=self.category).exclude(id=self.id).exclude(id__in=related)[:count - related.count()]
            return list(chain(related, extra))
        return related


class Like(models.Model):
    post = models.ForeignKey(Post, on_delete=models.CASCADE, related_name='likes')
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='likes')
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        unique_together = ('post', 'user')


class Comment(models.Model):
    post = models.ForeignKey(Post, on_delete=models.CASCADE, related_name='comments')
    author = models.ForeignKey(User, on_delete=models.CASCADE, related_name='comments')
    parent = models.ForeignKey('self', on_delete=models.CASCADE, null=True, blank=True, related_name='replies')
    content = models.TextField(max_length=2000)
    approved = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    edited = models.BooleanField(default=False)

    class Meta:
        ordering = ['created_at']

    def __str__(self):
        return f'Comment by {self.author.username} on {self.post.title}'

    def get_replies(self):
        return self.replies.filter(approved=True)


class CommentLike(models.Model):
    comment = models.ForeignKey(Comment, on_delete=models.CASCADE, related_name='likes')
    user = models.ForeignKey(User, on_delete=models.CASCADE)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        unique_together = ('comment', 'user')


class Bookmark(models.Model):
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='bookmarks')
    post = models.ForeignKey(Post, on_delete=models.CASCADE, related_name='bookmarks')
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        unique_together = ('user', 'post')


class Follow(models.Model):
    follower = models.ForeignKey(User, on_delete=models.CASCADE, related_name='following')
    following = models.ForeignKey(User, on_delete=models.CASCADE, related_name='followers')
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        unique_together = ('follower', 'following')


class Newsletter(models.Model):
    email = models.EmailField(unique=True)
    subscribed_at = models.DateTimeField(auto_now_add=True)
    is_active = models.BooleanField(default=True)

    def __str__(self):
        return self.email
EOF

# ============================================================
# blog/admin.py
# ============================================================
cat > blog/admin.py << 'EOF'
from django.contrib import admin
from .models import Post, Category, Comment, Like, Bookmark, Follow, Newsletter

@admin.register(Category)
class CategoryAdmin(admin.ModelAdmin):
    list_display = ['name', 'slug', 'color']
    prepopulated_fields = {'slug': ('name',)}

@admin.register(Post)
class PostAdmin(admin.ModelAdmin):
    list_display = ['title', 'author', 'category', 'status', 'featured', 'published_at']
    list_filter = ['status', 'featured', 'category']
    search_fields = ['title', 'author__username']
    prepopulated_fields = {'slug': ('title',)}
    list_editable = ['status', 'featured']

@admin.register(Comment)
class CommentAdmin(admin.ModelAdmin):
    list_display = ['author', 'post', 'approved', 'created_at']
    list_editable = ['approved']

@admin.register(Newsletter)
class NewsletterAdmin(admin.ModelAdmin):
    list_display = ['email', 'subscribed_at', 'is_active']

admin.site.register(Like)
admin.site.register(Bookmark)
admin.site.register(Follow)
EOF

# ============================================================
# blog/forms.py
# ============================================================
cat > blog/forms.py << 'EOF'
from django import forms
from .models import Post, Comment, Newsletter
from crispy_forms.helper import FormHelper
from crispy_forms.layout import Layout, Submit, Row, Column

class PostForm(forms.ModelForm):
    class Meta:
        model = Post
        fields = ['title', 'category', 'thumbnail', 'excerpt', 'content', 'tags', 'status', 'featured', 'allow_comments']
        widgets = {
            'excerpt': forms.Textarea(attrs={'rows': 3, 'placeholder': 'Brief description...'}),
            'title': forms.TextInput(attrs={'placeholder': 'Enter post title...'}),
        }

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.helper = FormHelper()
        self.helper.layout = Layout(
            Row(Column('title', css_class='col-md-12')),
            Row(Column('category', css_class='col-md-6'), Column('status', css_class='col-md-6')),
            'thumbnail', 'excerpt', 'content', 'tags',
            Row(Column('featured', css_class='col-md-6'), Column('allow_comments', css_class='col-md-6')),
            Submit('submit', 'Save Post', css_class='btn btn-primary btn-lg')
        )

class CommentForm(forms.ModelForm):
    class Meta:
        model = Comment
        fields = ['content']
        widgets = {
            'content': forms.Textarea(attrs={'rows': 3, 'placeholder': 'Write a comment...', 'class': 'form-control'})
        }

class NewsletterForm(forms.ModelForm):
    class Meta:
        model = Newsletter
        fields = ['email']
        widgets = {'email': forms.EmailInput(attrs={'placeholder': 'Enter your email', 'class': 'form-control'})}
EOF

# ============================================================
# blog/context_processors.py
# ============================================================
cat > blog/context_processors.py << 'EOF'
from .models import Category, Post
from django.db.models import Count

def sidebar_data(request):
    categories = Category.objects.annotate(post_count=Count('posts')).filter(post_count__gt=0).order_by('-post_count')[:8]
    popular_posts = Post.objects.filter(status='published').annotate(like_count=Count('likes')).order_by('-like_count')[:5]
    popular_tags = Post.objects.filter(status='published').values('tags__name','tags__slug').annotate(count=Count('tags')).order_by('-count').filter(tags__name__isnull=False)[:20]
    unread_notifications = 0
    if request.user.is_authenticated:
        unread_notifications = request.user.notifications.unread().count()
    return {
        'sidebar_categories': categories,
        'sidebar_popular_posts': popular_posts,
        'sidebar_popular_tags': popular_tags,
        'unread_notifications': unread_notifications,
    }
EOF

# ============================================================
# blog/urls.py
# ============================================================
cat > blog/urls.py << 'EOF'
from django.urls import path
from . import views

app_name = 'blog'

urlpatterns = [
    path('', views.PostListView.as_view(), name='home'),
    path('post/create/', views.PostCreateView.as_view(), name='post_create'),
    path('post/<slug:slug>/', views.PostDetailView.as_view(), name='post_detail'),
    path('post/<slug:slug>/edit/', views.PostUpdateView.as_view(), name='post_update'),
    path('post/<slug:slug>/delete/', views.PostDeleteView.as_view(), name='post_delete'),
    path('post/<slug:slug>/like/', views.toggle_like, name='toggle_like'),
    path('post/<slug:slug>/bookmark/', views.toggle_bookmark, name='toggle_bookmark'),
    path('post/<slug:slug>/comment/', views.add_comment, name='add_comment'),
    path('comment/<int:comment_id>/delete/', views.delete_comment, name='delete_comment'),
    path('comment/<int:comment_id>/like/', views.toggle_comment_like, name='toggle_comment_like'),
    path('category/<slug:slug>/', views.CategoryDetailView.as_view(), name='category_detail'),
    path('tag/<slug:tag_slug>/', views.tag_posts, name='tag_posts'),
    path('author/<str:username>/', views.author_posts, name='author_posts'),
    path('follow/<str:username>/', views.toggle_follow, name='toggle_follow'),
    path('search/', views.SearchView.as_view(), name='search'),
    path('ajax-search/', views.ajax_search, name='ajax_search'),
    path('my-posts/', views.my_posts, name='my_posts'),
    path('bookmarks/', views.bookmarked_posts, name='bookmarks'),
    path('newsletter/subscribe/', views.subscribe_newsletter, name='subscribe_newsletter'),
    path('notifications/', views.notifications_view, name='notifications'),
]
EOF

# ============================================================
# blog/views.py
# ============================================================
cat > blog/views.py << 'EOF'
from django.shortcuts import render, get_object_or_404, redirect
from django.contrib.auth.decorators import login_required
from django.views.generic import ListView, DetailView, CreateView, UpdateView, DeleteView
from django.contrib import messages
from django.http import JsonResponse
from django.db.models import Q, Count
from django.urls import reverse_lazy
from django.utils import timezone
from django.core.paginator import Paginator
from django.views.decorators.http import require_POST
from hitcount.views import HitCountDetailView
from notifications.signals import notify

from .models import Post, Category, Comment, Like, Bookmark, Follow, Newsletter, CommentLike
from .forms import PostForm, CommentForm, NewsletterForm
from users.models import Profile


class PostListView(ListView):
    model = Post
    template_name = 'blog/home.html'
    context_object_name = 'posts'
    paginate_by = 9

    def get_queryset(self):
        queryset = Post.objects.filter(status='published').select_related('author', 'category').prefetch_related('tags', 'likes')
        sort = self.request.GET.get('sort', 'latest')
        if sort == 'popular':
            queryset = queryset.annotate(like_count=Count('likes')).order_by('-like_count', '-published_at')
        elif sort == 'trending':
            queryset = queryset.filter(published_at__gte=timezone.now() - timezone.timedelta(days=7)).annotate(like_count=Count('likes')).order_by('-like_count')
        else:
            queryset = queryset.order_by('-published_at')
        return queryset

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        context['featured_posts'] = Post.objects.filter(status='published', featured=True).order_by('-published_at')[:3]
        context['sort'] = self.request.GET.get('sort', 'latest')
        return context


class PostDetailView(HitCountDetailView):
    model = Post
    template_name = 'blog/post_detail.html'
    context_object_name = 'post'
    count_hit = True

    def get_queryset(self):
        return Post.objects.filter(status='published')

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        post = self.object
        user = self.request.user
        context['comment_form'] = CommentForm()
        context['comments'] = post.comments.filter(parent=None, approved=True).select_related('author').prefetch_related('replies__author')
        context['related_posts'] = post.get_related_posts()
        context['is_liked'] = user.is_authenticated and Like.objects.filter(post=post, user=user).exists()
        context['is_bookmarked'] = user.is_authenticated and Bookmark.objects.filter(post=post, user=user).exists()
        context['like_count'] = post.get_like_count()
        if user.is_authenticated:
            context['is_following'] = Follow.objects.filter(follower=user, following=post.author).exists()
        else:
            context['is_following'] = False
        return context


class PostCreateView(LoginRequiredMixin, CreateView):
    model = Post
    form_class = PostForm
    template_name = 'blog/post_form.html'

    def form_valid(self, form):
        form.instance.author = self.request.user
        response = super().form_valid(form)
        followers = Follow.objects.filter(following=self.request.user)
        for follow in followers:
            notify.send(self.request.user, recipient=follow.follower, verb='published a new post', target=self.object, description=self.object.title)
        messages.success(self.request, 'Post created successfully!')
        return response

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        context['action'] = 'Create'
        return context


class PostUpdateView(LoginRequiredMixin, UpdateView):
    model = Post
    form_class = PostForm
    template_name = 'blog/post_form.html'

    def get_queryset(self):
        return Post.objects.filter(author=self.request.user)

    def form_valid(self, form):
        messages.success(self.request, 'Post updated successfully!')
        return super().form_valid(form)

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        context['action'] = 'Update'
        return context


class PostDeleteView(LoginRequiredMixin, DeleteView):
    model = Post
    template_name = 'blog/post_confirm_delete.html'
    success_url = reverse_lazy('blog:home')

    def get_queryset(self):
        return Post.objects.filter(author=self.request.user)

    def form_valid(self, form):
        messages.success(self.request, 'Post deleted!')
        return super().form_valid(form)


class CategoryDetailView(ListView):
    model = Post
    template_name = 'blog/category_detail.html'
    context_object_name = 'posts'
    paginate_by = 9

    def get_queryset(self):
        self.category = get_object_or_404(Category, slug=self.kwargs['slug'])
        return Post.objects.filter(category=self.category, status='published').order_by('-published_at')

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        context['category'] = self.category
        return context


class SearchView(ListView):
    model = Post
    template_name = 'blog/search.html'
    context_object_name = 'posts'
    paginate_by = 10

    def get_queryset(self):
        query = self.request.GET.get('q', '')
        queryset = Post.objects.filter(status='published')
        if query:
            queryset = queryset.filter(Q(title__icontains=query) | Q(content__icontains=query) | Q(excerpt__icontains=query) | Q(author__username__icontains=query))
        return queryset.distinct().order_by('-published_at')

    def get_context_data(self, **kwargs):
        context = super().get_context_data(**kwargs)
        context['query'] = self.request.GET.get('q', '')
        return context


from django.contrib.auth.mixins import LoginRequiredMixin


@login_required
@require_POST
def toggle_like(request, slug):
    post = get_object_or_404(Post, slug=slug, status='published')
    like, created = Like.objects.get_or_create(post=post, user=request.user)
    if not created:
        like.delete()
        liked = False
    else:
        liked = True
        if post.author != request.user:
            notify.send(request.user, recipient=post.author, verb='liked your post', target=post)
    return JsonResponse({'liked': liked, 'count': post.get_like_count()})


@login_required
@require_POST
def toggle_bookmark(request, slug):
    post = get_object_or_404(Post, slug=slug, status='published')
    bookmark, created = Bookmark.objects.get_or_create(post=post, user=request.user)
    if not created:
        bookmark.delete()
        bookmarked = False
    else:
        bookmarked = True
    return JsonResponse({'bookmarked': bookmarked})


@login_required
@require_POST
def add_comment(request, slug):
    post = get_object_or_404(Post, slug=slug, status='published')
    if not post.allow_comments:
        return JsonResponse({'error': 'Comments disabled'}, status=403)
    form = CommentForm(request.POST)
    if form.is_valid():
        comment = form.save(commit=False)
        comment.post = post
        comment.author = request.user
        parent_id = request.POST.get('parent_id')
        if parent_id:
            try:
                comment.parent = Comment.objects.get(id=parent_id)
            except Comment.DoesNotExist:
                pass
        comment.save()
        if post.author != request.user:
            notify.send(request.user, recipient=post.author, verb='commented on your post', target=post)
        avatar_url = ''
        try:
            avatar_url = request.user.profile.get_avatar_url()
        except:
            pass
        return JsonResponse({'success': True, 'comment': {
            'id': comment.id,
            'content': comment.content,
            'author': comment.author.username,
            'author_avatar': avatar_url,
            'created_at': comment.created_at.strftime('%B %d, %Y'),
            'is_reply': comment.parent is not None,
        }})
    return JsonResponse({'success': False, 'errors': form.errors})


@login_required
@require_POST
def delete_comment(request, comment_id):
    comment = get_object_or_404(Comment, id=comment_id)
    if comment.author != request.user and not request.user.is_staff:
        return JsonResponse({'error': 'Forbidden'}, status=403)
    comment.delete()
    return JsonResponse({'success': True})


@login_required
@require_POST
def toggle_comment_like(request, comment_id):
    comment = get_object_or_404(Comment, id=comment_id)
    like, created = CommentLike.objects.get_or_create(comment=comment, user=request.user)
    if not created:
        like.delete()
        liked = False
    else:
        liked = True
    return JsonResponse({'liked': liked, 'count': comment.likes.count()})


@login_required
@require_POST
def toggle_follow(request, username):
    from django.contrib.auth.models import User
    target_user = get_object_or_404(User, username=username)
    if target_user == request.user:
        return JsonResponse({'error': 'Cannot follow yourself'}, status=400)
    follow, created = Follow.objects.get_or_create(follower=request.user, following=target_user)
    if not created:
        follow.delete()
        following = False
    else:
        following = True
        notify.send(request.user, recipient=target_user, verb='started following you')
    return JsonResponse({'following': following, 'followers_count': target_user.followers.count()})


def subscribe_newsletter(request):
    if request.method == 'POST':
        form = NewsletterForm(request.POST)
        if form.is_valid():
            form.save()
            messages.success(request, 'Successfully subscribed!')
        else:
            messages.error(request, 'Already subscribed.')
    return redirect(request.META.get('HTTP_REFERER', '/'))


@login_required
def my_posts(request):
    posts = Post.objects.filter(author=request.user).order_by('-created_at')
    return render(request, 'blog/my_posts.html', {
        'posts': posts,
        'draft_count': posts.filter(status='draft').count(),
        'published_count': posts.filter(status='published').count(),
    })


@login_required
def bookmarked_posts(request):
    bookmarks = Bookmark.objects.filter(user=request.user).select_related('post').order_by('-created_at')
    return render(request, 'blog/bookmarks.html', {'bookmarks': bookmarks})


def tag_posts(request, tag_slug):
    from taggit.models import Tag
    tag = get_object_or_404(Tag, slug=tag_slug)
    posts = Post.objects.filter(tags__in=[tag], status='published').order_by('-published_at')
    paginator = Paginator(posts, 9)
    posts = paginator.get_page(request.GET.get('page'))
    return render(request, 'blog/tag_posts.html', {'tag': tag, 'posts': posts})


def author_posts(request, username):
    from django.contrib.auth.models import User
    author = get_object_or_404(User, username=username)
    posts = Post.objects.filter(author=author, status='published').order_by('-published_at')
    is_following = request.user.is_authenticated and Follow.objects.filter(follower=request.user, following=author).exists()
    paginator = Paginator(posts, 9)
    posts = paginator.get_page(request.GET.get('page'))
    return render(request, 'blog/author_posts.html', {
        'author': author, 'posts': posts,
        'is_following': is_following,
        'followers_count': author.followers.count(),
        'following_count': author.following.count(),
    })


def ajax_search(request):
    query = request.GET.get('q', '')
    results = []
    if query:
        posts = Post.objects.filter(Q(title__icontains=query) | Q(excerpt__icontains=query), status='published')[:5]
        results = [{'title': p.title, 'url': p.get_absolute_url(), 'author': p.author.username} for p in posts]
    return JsonResponse({'results': results})


@login_required
def notifications_view(request):
    notifs = request.user.notifications.all()
    notifs.unread().mark_all_as_read()
    return render(request, 'blog/notifications.html', {'notifications': notifs})
EOF

# ============================================================
# blog/management/commands/seed_data.py
# ============================================================
cat > blog/management/commands/seed_data.py << 'EOF'
from django.core.management.base import BaseCommand
from django.contrib.auth.models import User
from blog.models import Category

class Command(BaseCommand):
    help = 'Create sample data'

    def handle(self, *args, **kwargs):
        if not User.objects.filter(username='admin').exists():
            User.objects.create_superuser('admin', 'admin@example.com', 'admin123')
            self.stdout.write(self.style.SUCCESS('Created admin (password: admin123)'))

        categories = [
            ('Technology', 'fas fa-microchip', '#6c63ff'),
            ('Design', 'fas fa-palette', '#ff6584'),
            ('Business', 'fas fa-briefcase', '#f6a623'),
            ('Science', 'fas fa-flask', '#43b89c'),
            ('Culture', 'fas fa-globe', '#e17055'),
            ('Health', 'fas fa-heartbeat', '#d63031'),
            ('Travel', 'fas fa-plane', '#0984e3'),
            ('Food', 'fas fa-utensils', '#00b894'),
        ]
        for name, icon, color in categories:
            cat, created = Category.objects.get_or_create(name=name, defaults={'icon': icon, 'color': color})
            if created:
                self.stdout.write(f'Created category: {name}')

        self.stdout.write(self.style.SUCCESS('Done! Visit /admin to manage content.'))
EOF

# ============================================================
# users/__init__.py + apps.py + tests.py
# ============================================================
touch users/__init__.py users/tests.py
cat > users/apps.py << 'EOF'
from django.apps import AppConfig
class UsersConfig(AppConfig):
    default_auto_field = 'django.db.models.BigAutoField'
    name = 'users'
EOF

# ============================================================
# users/models.py
# ============================================================
cat > users/models.py << 'EOF'
from django.db import models
from django.contrib.auth.models import User
from django.db.models.signals import post_save
from django.dispatch import receiver
from cloudinary.models import CloudinaryField

class Profile(models.Model):
    user = models.OneToOneField(User, on_delete=models.CASCADE, related_name='profile')
    avatar = CloudinaryField('avatar', blank=True, null=True)
    bio = models.TextField(max_length=500, blank=True)
    location = models.CharField(max_length=100, blank=True)
    website = models.URLField(blank=True)
    twitter = models.CharField(max_length=100, blank=True)
    github = models.CharField(max_length=100, blank=True)
    linkedin = models.CharField(max_length=100, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f'{self.user.username} Profile'

    def get_avatar_url(self):
        if self.avatar:
            return self.avatar.url
        return '/static/blog/img/default-avatar.svg'

    def get_post_count(self):
        return self.user.posts.filter(status='published').count()

@receiver(post_save, sender=User)
def create_profile(sender, instance, created, **kwargs):
    if created:
        Profile.objects.get_or_create(user=instance)

@receiver(post_save, sender=User)
def save_profile(sender, instance, **kwargs):
    try:
        instance.profile.save()
    except Profile.DoesNotExist:
        Profile.objects.create(user=instance)
EOF

# ============================================================
# users/forms.py
# ============================================================
cat > users/forms.py << 'EOF'
from django import forms
from django.contrib.auth.models import User
from .models import Profile
from allauth.account.forms import SignupForm

class CustomSignupForm(SignupForm):
    first_name = forms.CharField(max_length=30, label='First Name')
    last_name = forms.CharField(max_length=30, label='Last Name')

    def save(self, request):
        user = super().save(request)
        user.first_name = self.cleaned_data['first_name']
        user.last_name = self.cleaned_data['last_name']
        user.save()
        return user

class UserUpdateForm(forms.ModelForm):
    class Meta:
        model = User
        fields = ['first_name', 'last_name', 'email']

class ProfileUpdateForm(forms.ModelForm):
    class Meta:
        model = Profile
        fields = ['avatar', 'bio', 'location', 'website', 'twitter', 'github', 'linkedin']
        widgets = {'bio': forms.Textarea(attrs={'rows': 4})}
EOF

# ============================================================
# users/admin.py
# ============================================================
cat > users/admin.py << 'EOF'
from django.contrib import admin
from .models import Profile

@admin.register(Profile)
class ProfileAdmin(admin.ModelAdmin):
    list_display = ['user', 'location', 'created_at']
    search_fields = ['user__username', 'bio']
EOF

# ============================================================
# users/views.py
# ============================================================
cat > users/views.py << 'EOF'
from django.shortcuts import render, redirect, get_object_or_404
from django.contrib.auth.decorators import login_required
from django.contrib.auth.models import User
from django.contrib import messages
from .models import Profile
from .forms import ProfileUpdateForm, UserUpdateForm

@login_required
def profile_view(request, username=None):
    user = get_object_or_404(User, username=username) if username else request.user
    profile, _ = Profile.objects.get_or_create(user=user)
    from blog.models import Post, Follow
    posts = Post.objects.filter(author=user, status='published').order_by('-published_at')[:6]
    is_following = request.user.is_authenticated and request.user != user and Follow.objects.filter(follower=request.user, following=user).exists()
    return render(request, 'users/profile.html', {
        'profile_user': user, 'profile': profile, 'posts': posts,
        'is_following': is_following,
        'followers_count': user.followers.count(),
        'following_count': user.following.count(),
    })

@login_required
def edit_profile(request):
    profile, _ = Profile.objects.get_or_create(user=request.user)
    if request.method == 'POST':
        u_form = UserUpdateForm(request.POST, instance=request.user)
        p_form = ProfileUpdateForm(request.POST, request.FILES, instance=profile)
        if u_form.is_valid() and p_form.is_valid():
            u_form.save()
            p_form.save()
            messages.success(request, 'Profile updated!')
            return redirect('users:profile')
    else:
        u_form = UserUpdateForm(instance=request.user)
        p_form = ProfileUpdateForm(instance=profile)
    return render(request, 'users/edit_profile.html', {'u_form': u_form, 'p_form': p_form})

@login_required
def followers_list(request, username):
    user = get_object_or_404(User, username=username)
    from blog.models import Follow
    followers = Follow.objects.filter(following=user).select_related('follower__profile')
    return render(request, 'users/follow_list.html', {'list_user': user, 'users': followers, 'list_type': 'Followers'})

@login_required
def following_list(request, username):
    user = get_object_or_404(User, username=username)
    from blog.models import Follow
    following = Follow.objects.filter(follower=user).select_related('following__profile')
    return render(request, 'users/follow_list.html', {'list_user': user, 'users': following, 'list_type': 'Following'})
EOF

# ============================================================
# users/urls.py
# ============================================================
cat > users/urls.py << 'EOF'
from django.urls import path
from . import views

app_name = 'users'

urlpatterns = [
    path('profile/', views.profile_view, name='profile'),
    path('profile/edit/', views.edit_profile, name='edit_profile'),
    path('profile/<str:username>/', views.profile_view, name='profile_detail'),
    path('<str:username>/followers/', views.followers_list, name='followers'),
    path('<str:username>/following/', views.following_list, name='following'),
]
EOF

# ============================================================
# static/blog/img/default-avatar.svg
# ============================================================
cat > static/blog/img/default-avatar.svg << 'EOF'
<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100" viewBox="0 0 100 100">
  <circle cx="50" cy="50" r="50" fill="#6c63ff"/>
  <circle cx="50" cy="38" r="16" fill="white" opacity="0.9"/>
  <ellipse cx="50" cy="82" rx="26" ry="18" fill="white" opacity="0.9"/>
</svg>
EOF

echo ""
echo "✅ ALL FILES CREATED SUCCESSFULLY!"
echo ""
echo "Now run:"
echo "  pip install -r requirements.txt --break-system-packages"
echo "  cp .env.example .env"
echo "  (edit .env with your Cloudinary keys)"
echo "  python manage.py makemigrations"
echo "  python manage.py migrate"
echo "  python manage.py seed_data"
echo "  python manage.py collectstatic --noinput"
echo "  python manage.py runserver"
