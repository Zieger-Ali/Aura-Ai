# Aura AI Dating App MVP

A next-generation Dating App featuring **Liveness Verification** (face & smile checking), **AI Onboarding Chat**, **Matching Feed**, and **AI Icebreaker Chat**.

This codebase is a Minimum Viable Product (MVP) containing a Flutter mobile/web client frontend and a Python FastAPI backend powered by MediaPipe and OpenCV.

---

## Architecture & Core Features

1. **Liveness Verification Screen**: Opens the user's camera, captures frame snapshots periodically, and posts them to the FastAPI backend. The backend uses MediaPipe Face Mesh to verify the user is physically present and smiles. Includes an animated scanner simulator fallback if no hardware camera is present.
2. **AI Onboarding Chat**: A gamified chat interface replacing the standard registration forms. Users converse with "Aura Matchmaker AI" to set up their preference profile.
3. **Matching Feed**: A clean card-based swipe feed displaying compatible profiles fetched from the backend. Liking a profile displays an "It's a Match!" dialog.
4. **AI Icebreaker Chat**: Chat room with matches containing a prominent "Generate AI Icebreaker" button. The backend generates a personalized chat-starter based on the match's bio, which immediately triggers realistic simulated responses from the match.

---

## Technical Stack

* **Frontend**: Flutter (Dart 3.x, Flutter 3.38+)
* **Backend**: Python 3.12, FastAPI, Uvicorn
* **AI/Vision**: MediaPipe, OpenCV (for real-time landmark calculation)

---

## Setup & Running Guide

### 1. Python FastAPI Backend

#### Prerequisites:
* Python 3.12 (Recommended for optimal pre-built wheels of MediaPipe and OpenCV on Windows/macOS/Linux)

#### Installation Steps:
1. Open a terminal and navigate to the `backend/` directory:
   ```bash
   cd backend
   ```
2. Create a virtual environment using Python 3.12:
   ```bash
   py -3.12 -m venv .venv
   ```
3. Activate the virtual environment:
   * **Windows (PowerShell)**:
     ```powershell
     .venv\Scripts\Activate.ps1
     ```
   * **Windows (Command Prompt)**:
     ```cmd
     .venv\Scripts\activate.bat
     ```
   * **macOS / Linux**:
     ```bash
     source .venv/bin/activate
     ```
4. Install the required libraries:
   ```bash
   pip install -r requirements.txt
   ```

#### Running the Backend:
Start the server locally:
```bash
uvicorn main:app --reload --host 127.0.0.1 --port 8000
```
* The API will be available at `http://127.0.0.1:8000`.
* You can view interactive Swagger documentation at `http://127.0.0.1:8000/docs`.

---

### 2. Flutter Frontend

#### Prerequisites:
* Flutter SDK (3.x or higher)
* Dart SDK

#### Run Steps:
1. Open a separate terminal and navigate to the `frontend/` directory:
   ```bash
   cd frontend
   ```
2. Fetch package dependencies:
   ```bash
   flutter pub get
   ```
3. Run the application:
   * **For Web (Chrome)**:
     ```bash
     flutter run -d chrome
     ```
   * **For Android Emulator/iOS Simulator or connected device**:
     ```bash
     flutter run
     ```

#### Note on Host Connection for Simulators/Devices:
The `api_service.dart` automatically resolves the correct loopback address depending on where the app runs:
* **Web & iOS Simulator**: Communicates with `localhost:8000`.
* **Android Emulator**: Automatically communicates with `10.0.2.2:8000` (which routes back to your computer's `localhost`).
* **Physical Device**: Update the `baseUrl` in `frontend/lib/services/api_service.dart` to match your local computer's local IP address (e.g., `192.168.x.x`).
