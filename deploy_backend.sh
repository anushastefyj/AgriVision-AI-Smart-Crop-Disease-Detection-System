#!/bin/bash
echo "Deploying Backend API..."

# Go to backend directory
cd backend || exit

# Check if render CLI is installed
if ! command -v render &> /dev/null
then
    echo "Render CLI could not be found. Please push to GitHub to deploy via Render dashboard."
    echo "Steps:"
    echo "1. git add backend/"
    echo "2. git commit -m 'Deploy backend'"
    echo "3. git push origin main"
    exit
fi

echo "Triggering Render deployment..."
# Assuming user has a render.yaml and is logged in
render blueprints apply render.yaml

echo "Deployment triggered. Monitor dashboard for completion."
