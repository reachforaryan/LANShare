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

## How to Use (Cross-Device)
1.  **Connect to Wi-Fi**: Ensure both your Computer (Server) and Mobile Device are on the **same Wi-Fi network**.
2.  **Find Computer IP**:
    -   **Mac**: System Settings -> Wi-Fi -> Details -> IP Address (e.g., `192.168.1.5`).
    -   **Terminal**: Run `ipconfig getifaddr en0`.
3.  **Start Server**: Run `cd backend && cargo run` on your computer.
4.  **Access on Mobile**: Open your mobile browser and go to `http://<YOUR_IP>:8080` (e.g., `http://192.168.1.5:8080`).
5.  **Share**:
    -   Upload a file from your computer -> It appears instantly on your phone.
    -   Upload a file from your phone -> It appears instantly on your computer.
