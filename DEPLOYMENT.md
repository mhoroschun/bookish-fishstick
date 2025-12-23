# Deployment Guide

## Local Development

### Prerequisites

- Python 3.9 or higher
- pip

### Setup

1. Install dependencies:
```bash
pip install -r requirements.txt
```

2. Serve locally:
```bash
mkdocs serve
# or
./serve.sh
```

3. Visit http://127.0.0.1:8000

### Build Static Site

```bash
mkdocs build
```

The static site will be in the `site/` directory.

## Deployment Options

### Option 1: AWS S3 + CloudFront

1. Build the site:
```bash
mkdocs build
```

2. Create S3 bucket:
```bash
aws s3 mb s3://your-pattern-library-bucket
```

3. Configure bucket for static website hosting:
```bash
aws s3 website s3://your-pattern-library-bucket \
  --index-document index.html \
  --error-document 404.html
```

4. Upload files:
```bash
aws s3 sync site/ s3://your-pattern-library-bucket/ \
  --delete \
  --cache-control "max-age=3600"
```

5. (Optional) Create CloudFront distribution for HTTPS and CDN.

### Option 2: GitHub Pages

1. Install ghp-import (already in requirements.txt):
```bash
pip install ghp-import
```

2. Deploy to GitHub Pages:
```bash
mkdocs gh-deploy
```

This will build and push to the `gh-pages` branch.

### Option 3: GitLab Pages

Add `.gitlab-ci.yml`:

```yaml
pages:
  stage: deploy
  image: python:3.9
  script:
    - pip install -r requirements.txt
    - mkdocs build --site-dir public
  artifacts:
    paths:
      - public
  only:
    - main
```

### Option 4: Netlify

1. Connect your repository to Netlify

2. Configure build settings:
   - Build command: `mkdocs build`
   - Publish directory: `site`

3. Add `runtime.txt`:
```
3.9
```

### Option 5: Docker

Create `Dockerfile`:

```dockerfile
FROM python:3.9-slim

WORKDIR /docs

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

RUN mkdocs build

# Serve with simple HTTP server
FROM nginx:alpine
COPY --from=0 /docs/site /usr/share/nginx/html
```

Build and run:
```bash
docker build -t cfn-pattern-library .
docker run -p 8080:80 cfn-pattern-library
```

## Continuous Deployment

### GitHub Actions

Create `.github/workflows/deploy.yml`:

```yaml
name: Deploy MkDocs

on:
  push:
    branches:
      - main

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Setup Python
        uses: actions/setup-python@v4
        with:
          python-version: '3.9'
      
      - name: Install dependencies
        run: pip install -r requirements.txt
      
      - name: Build site
        run: mkdocs build
      
      - name: Deploy to S3
        env:
          AWS_ACCESS_KEY_ID: ${{ secrets.AWS_ACCESS_KEY_ID }}
          AWS_SECRET_ACCESS_KEY: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
        run: |
          aws s3 sync site/ s3://your-bucket/ --delete
```

## Custom Domain

### With S3 + CloudFront

1. Request ACM certificate in us-east-1
2. Create CloudFront distribution
3. Point to S3 bucket
4. Add CNAME record in Route 53

### With GitHub Pages

1. Add `CNAME` file to `docs/` directory:
```
patterns.example.com
```

2. Configure DNS:
```
CNAME patterns.example.com username.github.io
```

## Updating Content

1. Edit CloudFormation templates in `cloudformation/`
2. Update documentation in `docs/patterns/`
3. Test locally: `mkdocs serve`
4. Build: `mkdocs build`
5. Deploy using your chosen method

## Troubleshooting

### Build Errors

If you see snippet errors:
- Verify file paths in markdown are correct
- Ensure CloudFormation files exist
- Check `mkdocs.yml` configuration

### Missing Styles

If styles don't load:
- Check `site_url` in `mkdocs.yml`
- Verify all assets are uploaded
- Clear browser cache

### 404 Errors

- Ensure `404.html` exists in site root
- Configure web server to use custom 404 page
- Check navigation links in `mkdocs.yml`
