# ⚖️ Courtroom Simulator (SpecterRossAI)

An AI-powered legal simulation platform for mock trials and deposition practice.

It combines:
- **React/Vite frontend** for trial setup and live simulation UX
- **FastAPI backend** for signed ElevenLabs voice URLs, PDF ingestion, RAG querying, and judgement generation
- **Node conversation API** for live transcript streaming and per-case conversation buffering

---

## ✨ Core Capabilities

- 🎙️ Real-time AI voice session initialization via ElevenLabs signed URLs
- 📄 PDF case document upload, parsing, chunking, embeddings, and storage in Databricks
- 🧠 Retrieval-Augmented Generation (RAG) assistant (`/api/query`) during simulations
- 🧾 AI judgement generation with optional PDF export (`/api/cases/{case_id}/judgement`)
- 🗂️ Case document dashboard and in-app PDF/image preview
- 📡 Live transcript stream over WebSocket with fallback behavior

---

## 🏗️ Architecture

### High-Level System Diagram

```mermaid
flowchart LR
    U[User in Browser]
    subgraph FE[Frontend - React + Vite]
      H[Home / Configure / Trial Simulation]
      VOICE["@elevenlabs/react useConversation"]
      STRAT[Strategy Panel]
      DOCS[Document Dashboard + Viewer]
    end
    subgraph NODE["Conversation API - Node/Express + WS :3001"]
      C1[POST /api/conversation]
      C2[POST /api/conversation/clear]
      C3[GET /api/conversation/updates]
      C4[WS /ws/transcription]
    end
    subgraph PY[Backend - FastAPI :8000]
      P1[GET /signed-url]
      P2["POST /api/cases/{case_id}/pdf"]
      P3[POST /conversation-upload]
      P4[POST /api/query]
      P5["POST|GET /api/cases/{case_id}/judgement"]
      P6["GET /api/cases/{case_id}/files/{filename}"]
    end
    subgraph EXT[External Services]
      EL[ElevenLabs]
      DB[(Databricks Volume + SQL)]
      GM[Google Gemini]
    end
    U --> FE
    FE --> NODE
    FE --> PY
    FE --> EL
    PY --> DB
    PY --> GM
    PY --> EL
```

### Trial Runtime Flow

```mermaid
sequenceDiagram
    participant User
    participant Frontend
    participant FastAPI
    participant ConvAPI as Conversation API
    participant ElevenLabs
    participant Databricks
    participant Gemini

    User->>Frontend: Configure case + upload PDFs
    Frontend->>FastAPI: POST /api/cases/{case_id}/pdf
    FastAPI->>Databricks: Store file + chunks
    FastAPI->>Gemini: Create embeddings
    FastAPI->>Databricks: Insert rag_chunks

    Frontend->>FastAPI: GET /signed-url
    FastAPI->>ElevenLabs: Request signed URL
    Frontend->>ElevenLabs: Start voice websocket session

    Frontend->>ConvAPI: POST /api/conversation (incremental transcript)
    ConvAPI-->>Frontend: WS /ws/transcription updates

    Frontend->>FastAPI: POST /conversation-upload (batched Defence/Plaintiff)
    FastAPI->>Gemini: Embed conversation text
    FastAPI->>Databricks: Insert conversation + chunks

    Frontend->>FastAPI: POST /api/query
    FastAPI->>Databricks: Retrieve top chunks
    FastAPI->>Gemini: Generate grounded answer
    FastAPI-->>Frontend: answer + chunks_used

    Frontend->>FastAPI: POST /api/cases/{case_id}/judgement
    FastAPI->>Databricks: Retrieve judgement context
    FastAPI->>Gemini: Generate structured judgement
    FastAPI-->>Frontend: JSON or PDF
```

---

## 🧩 Repository Structure

```text
Courtroom-Simulator/
├── backend/
│   ├── main.py                  # FastAPI app (voice URL, RAG, judgement, file serving)
│   ├── requirements.txt
│   ├── requirements-dev.txt
│   ├── .env.example
│   └── ARCHITECTURE.md
└── frontend/
    ├── src/
    │   ├── pages/               # Home, Configure, TrialSimulation
    │   ├── components/          # UI + simulation + document components
    │   ├── hooks/               # WebSocket + live transcription hooks
    │   └── types/
    ├── server/
    │   ├── index.js             # Conversation API + WS transcript stream
    │   └── README.md
    ├── package.json
    └── vite.config.ts
```

---

## 🚀 Quick Start

### 1) Backend (FastAPI)

```bash
cd backend
pip install -r requirements.txt
cp .env.example .env
# fill env vars
python main.py
```

Backend default URL: `http://localhost:8000`

### 2) Frontend

```bash
cd frontend
npm install
npm run dev
```

Frontend default URL: `http://localhost:8080`

### 3) Conversation API (required for live transcript WS)

```bash
cd frontend
npm run conversation-api
```

Conversation API default URL: `http://localhost:3001`

---

## 🔐 Environment Variables

### Backend (`backend/.env`)

- `PORT` (default `8000`)
- `ELEVENLABS_API_KEY`
- `ELEVENLABS_AGENT_ID`
- `DATABRICKS_HOST`
- `DATABRICKS_TOKEN`
- `DATABRICKS_HTTP_PATH`
- `GEMINI_API_KEY`

### Frontend (optional)

- `VITE_API_URL` (FastAPI base URL)
- `VITE_CONVERSATION_API_URL` (Conversation API base URL)

---

## 🔌 API Surface (FastAPI)

- `GET /health`
- `GET /signed-url`
- `POST /api/cases/{case_id}/pdf`
- `GET /api/cases/{case_id}/files/{filename}`
- `POST /conversation-upload`
- `POST /api/query`
- `GET|POST /api/cases/{case_id}/judgement` (`?format=json|pdf`, optional `?perspective=plaintiff|defendant`)

---

## 🧪 Development Commands

From `frontend/`:

```bash
npm run lint
npm run test
npm run build
```

From `backend/`:

```bash
python -m pytest
```

---

## 🧠 Data & AI Pipeline Summary

1. **Documents**: PDFs are uploaded to Databricks volume, text is extracted and chunked.
2. **Embeddings**: Gemini embeddings are generated for chunks and stored in `rag_chunks`.
3. **Conversation**: Defence/Plaintiff transcripts are embedded and inserted as RAG chunks.
4. **Retrieval**: Similarity search over stored vectors returns top chunks.
5. **Generation**: Gemini answers strategy queries and produces a structured final judgement.

---

## 📌 Notes

- Document upload path in UI currently enforces **PDF-only** uploads.
- Strategy panel references RAG context and displays page hints when parsable from chunk text.
- Judgement endpoint supports both JSON and downloadable PDF outputs.
