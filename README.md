# Docs Summarizer Bot

Upload PDFs or documents to get AI-powered summaries using Vertex AI PaLM2.

## Quick start (local)

```bash
git clone https://github.com/manoj652/docs-summarizer-bot.git
cd docs-summarizer-bot

# Install dependencies
npm install

# Run development server
npm run dev
```

Open http://localhost:3000

## Deploy to GCP

1. Install Google Cloud SDK and Terraform
2. Set up GCP service account with required permissions
3. Run `./infra/gcloud/deploy.sh` or Terraform

## Architecture

- **Frontend:** Next.js (Server-side rendering)
- **Backend:** Next.js API Routes
- **LLM:** Vertex AI PaLM2
- **Storage:** Cloud Storage
- **Analytics:** BigQuery

## License

MIT
