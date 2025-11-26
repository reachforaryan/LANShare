# LANShare

A lightweight LAN-only file sharing and messaging web application.

## Prerequisites
- Rust (latest stable)
- Node.js & npm

## Project Structure
- `backend/`: Rust Axum server
- `frontend/`: React + Vite + Tailwind + ShadCN
- `build.sh`: Script to build frontend and copy to backend

## Setup & Run
1.  **Build Frontend**:
    ```bash
    ./build.sh
    ```
2.  **Run Backend**:
    ```bash
    cd backend
    cargo run
    ```
    The server will start at `http://0.0.0.0:8080`.

## Development
- **Frontend**: `cd frontend && npm run dev`
- **Backend**: `cd backend && cargo run`
