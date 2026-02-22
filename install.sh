#!/bin/bash
echo "============================================"
echo "  BlogVerse - Complete Setup Script"
echo "============================================"

# Run main setup
bash setup.sh

# Run templates setup  
python3 setup_templates.py

echo ""
echo "============================================"
echo "  NEXT STEPS:"
echo "============================================"
echo ""
echo "1. Fill in your Cloudinary keys:"
echo "   nano .env"
echo ""
echo "2. Install packages:"
echo "   pip install -r requirements.txt --break-system-packages"
echo ""
echo "3. Run migrations:"
echo "   python manage.py makemigrations"
echo "   python manage.py migrate"
echo ""
echo "4. Seed database:"
echo "   python manage.py seed_data"
echo ""
echo "5. Collect static:"
echo "   python manage.py collectstatic --noinput"
echo ""
echo "6. Run server:"
echo "   python manage.py runserver"
echo ""
echo "Admin: admin / admin123"
