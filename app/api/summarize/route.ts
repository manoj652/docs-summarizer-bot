import { NextRequest, NextResponse } from 'next/server'
import { Storage } from '@google-cloud/storage'
import { AIPlatformClient } from '@google-cloud/aiplatform'

const storage = new Storage()
const BUCKET_NAME = process.env.GCS_BUCKET_NAME || 'docs-summarizer-bucket'

export async function POST(request: NextRequest) {
  try {
    const formData = await request.formData()
    const file = formData.get('file') as File

    if (!file) {
      return NextResponse.json({ error: 'No file provided' }, { status: 400 })
    }

    // Upload to Cloud Storage
    const bucket = storage.bucket(BUCKET_NAME)
    const gcsPath = `uploads/${Date.now()}-${file.name}`
    const gcsFile = bucket.file(gcsPath)

    const buffer = Buffer.from(await file.arrayBuffer())
    await gcsFile.save(buffer, {
      contentType: file.type
    })

    const gcsUri = `gs://${BUCKET_NAME}/${gcsPath}`

    // Extract text (simplified - in production use proper PDF parsing)
    const text = `Document: ${file.name}\n\nThis is a placeholder for the extracted text from the uploaded document. In production, you would use a PDF parsing library to extract text from the uploaded file.`

    // Call Vertex AI PaLM2 for summarization
    const client = new AIPlatformClient({
      apiEndpoint: 'us-central1-aiplatform.googleapis.com'
    })

    const [response] = await client.predict({
      endpoint: `projects/${process.env.GCP_PROJECT_ID}/locations/us-central1/publishers/google/models/text-bison-001`,
      instance: {
        content: `Summarize the following document:\n\n${text}`
      },
      parameters: {
        temperature: 0.2,
        maxOutputTokens: 1024,
        topP: 0.8,
        topK: 40
      }
    })

    const summary = response.prediction || 'No summary generated'

    // Log to BigQuery (optional)
    // await logToBigQuery(file.name, summary)

    return NextResponse.json({ summary, fileName: file.name })
  } catch (error) {
    console.error('Error processing document:', error)
    return NextResponse.json(
      { error: 'Failed to process document' },
      { status: 500 }
    )
  }
}
