#!/bin/bash
# Generate all secrets for LibreChat production deployment

set -e

echo "=========================================="
echo "LibreChat Security Secrets Generator"
echo "=========================================="
echo ""
echo "This script generates cryptographically secure secrets."
echo "IMPORTANT: Save these values securely!"
echo ""

# Check if openssl is available
if ! command -v openssl &> /dev/null; then
    echo "ERROR: openssl is required but not installed."
    echo "Please install openssl and try again."
    exit 1
fi

echo "Generating secrets..."
echo ""

# Generate CREDS_KEY (64 hex characters)
CREDS_KEY=$(openssl rand -hex 32)
echo "CREDS_KEY=$CREDS_KEY"
echo ""

# Generate CREDS_IV (32 hex characters)
CREDS_IV=$(openssl rand -hex 16)
echo "CREDS_IV=$CREDS_IV"
echo ""

# Generate JWT_SECRET (64 hex characters)
JWT_SECRET=$(openssl rand -hex 32)
echo "JWT_SECRET=$JWT_SECRET"
echo ""

# Generate JWT_REFRESH_SECRET (64 hex characters)
JWT_REFRESH_SECRET=$(openssl rand -hex 32)
echo "JWT_REFRESH_SECRET=$JWT_REFRESH_SECRET"
echo ""

# Generate MEILI_MASTER_KEY (base64, 32 bytes)
MEILI_MASTER_KEY=$(openssl rand -base64 32)
echo "MEILI_MASTER_KEY=$MEILI_MASTER_KEY"
echo ""

# Generate MongoDB password
MONGO_PASSWORD=$(openssl rand -base64 24 | tr -d "=+/" | cut -c1-24)
echo "MONGO_PASSWORD=$MONGO_PASSWORD"
echo ""

# Generate PostgreSQL password
POSTGRES_PASSWORD=$(openssl rand -base64 24 | tr -d "=+/" | cut -c1-24)
echo "POSTGRES_PASSWORD=$POSTGRES_PASSWORD"
echo ""

echo "=========================================="
echo "NEXT STEPS:"
echo "=========================================="
echo ""
echo "1. Copy the values above and update your .env file:"
echo "   - Line 278: CREDS_KEY"
echo "   - Line 279: CREDS_IV"
echo "   - Line 362: MEILI_MASTER_KEY"
echo "   - Line 453: JWT_SECRET"
echo "   - Line 454: JWT_REFRESH_SECRET"
echo ""
echo "2. Create docker-compose.override.yml with MongoDB and PostgreSQL passwords"
echo ""
echo "3. IMPORTANT: Store these secrets in a secure password manager!"
echo "   Never commit them to git!"
echo ""
echo "4. After updating .env, restart services:"
echo "   docker compose down && docker compose up -d"
echo ""

# Option to save to file (with warning)
echo ""
read -p "Save secrets to file? (NOT recommended for production) [y/N]: " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    SECRETS_FILE="secrets-$(date +%Y%m%d_%H%M%S).txt"
    cat > "$SECRETS_FILE" << EOF
# LibreChat Secrets - Generated $(date)
# STORE THIS FILE SECURELY AND DELETE AFTER COPYING TO .env

CREDS_KEY=$CREDS_KEY
CREDS_IV=$CREDS_IV
JWT_SECRET=$JWT_SECRET
JWT_REFRESH_SECRET=$JWT_REFRESH_SECRET
MEILI_MASTER_KEY=$MEILI_MASTER_KEY
MONGO_PASSWORD=$MONGO_PASSWORD
POSTGRES_PASSWORD=$POSTGRES_PASSWORD

# Update these lines in .env:
# Line 278: CREDS_KEY
# Line 279: CREDS_IV
# Line 362: MEILI_MASTER_KEY
# Line 453: JWT_SECRET
# Line 454: JWT_REFRESH_SECRET

# Add MongoDB and PostgreSQL passwords to docker-compose.override.yml
EOF
    echo ""
    echo "Secrets saved to: $SECRETS_FILE"
    echo "⚠️  WARNING: DELETE THIS FILE after copying values to .env!"
    echo "⚠️  This file contains sensitive secrets!"
fi

echo ""
echo "Done!"
