import type { Metadata } from 'next'
import './globals.css'

export const metadata: Metadata = {
  title: 'Docs Summarizer Bot',
  description: 'AI-powered document summarization using Vertex AI',
}

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  )
}
