"""
AAKAR — Emotion Detection Backend
FastAPI + DeepFace | Windows-compatible | Final Year Project
"""

import os
import uuid
import tempfile
import traceback

from fastapi import FastAPI, File, UploadFile, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

# ─── App ───────────────────────────────────────────────────────────────────────

app = FastAPI(
    title="AAKAR Emotion Detection API",
    description="DeepFace-powered facial emotion detection for Autism Assistive Kit",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ─── Emotion label sync ────────────────────────────────────────────────────────
# Maps DeepFace lowercase labels → AAKAR Flutter app capitalized labels
# Both use FER2013 dataset — exactly 7 emotions, same labels.
DEEPFACE_TO_APP: dict[str, str] = {
    "angry":    "Angry",
    "disgust":  "Disgust",
    "fear":     "Fear",
    "happy":    "Happy",
    "neutral":  "Neutral",
    "sad":      "Sad",
    "surprise": "Surprise",
}
APP_EMOTIONS = list(DEEPFACE_TO_APP.values())   # ['Angry', 'Disgust', ...]

# ─── Config ────────────────────────────────────────────────────────────────────

MAX_FILE_SIZE_BYTES = 2 * 1024 * 1024   # 2 MB
ALLOWED_EXTENSIONS = {"jpg", "jpeg", "png"}


def _ext(filename: str) -> str:
    return filename.rsplit(".", 1)[-1].lower() if "." in filename else "jpg"


# ─── Global exception handler ──────────────────────────────────────────────────

@app.exception_handler(Exception)
async def global_exception_handler(request, exc):
    tb = traceback.format_exc()
    print(f"[AAKAR] Unhandled exception:\n{tb}")
    return JSONResponse(
        status_code=500,
        content={"error": "Internal server error", "detail": str(exc)},
    )


# ─── Routes ────────────────────────────────────────────────────────────────────

@app.get("/", summary="Health check")
def health():
    return {"status": "ok", "service": "AAKAR Emotion Detection API", "emotions": APP_EMOTIONS}


@app.post("/analyze-emotion", summary="Detect facial emotion with DeepFace")
async def analyze_emotion(
    image: UploadFile = File(...),
    user_id: str = "anonymous",
):
    """
    Accepts a face image, runs DeepFace emotion detection,
    returns dominant emotion + all 7 probabilities (synchronized with AAKAR app labels).
    Raw image is deleted immediately — never stored.
    """
    # ── Read & validate ────────────────────────────────────────────────────────
    contents = await image.read()
    print(f"[AAKAR] Received: {image.filename}, {len(contents)} bytes")

    if len(contents) > MAX_FILE_SIZE_BYTES:
        raise HTTPException(413, "Image too large. Maximum 2 MB.")
    ext = _ext(image.filename or "face.jpg")
    if ext not in ALLOWED_EXTENSIONS:
        raise HTTPException(400, f"Invalid file type '{ext}'. Use jpg/jpeg/png.")

    # ── Save temp file (cross-platform: works on Windows + Linux) ──────────────
    tmp_path = None
    try:
        tmp_path = os.path.join(tempfile.gettempdir(), f"aakar_{uuid.uuid4().hex}.jpg")
        with open(tmp_path, "wb") as f:
            f.write(contents)
        print(f"[AAKAR] Saved temp: {tmp_path}")

        # ── Run DeepFace ───────────────────────────────────────────────────────
        print("[AAKAR] Running DeepFace.analyze ...")
        from deepface import DeepFace

        results = DeepFace.analyze(
            img_path=tmp_path,
            actions=["emotion"],
            enforce_detection=True,
            silent=True,
        )
        result = results[0] if isinstance(results, list) else results

        # ── Extract & normalize ────────────────────────────────────────────────
        dominant_raw: str = str(result["dominant_emotion"]).lower()
        raw_emotions: dict = result["emotion"]       # {str: numpy.float32, 0–100}

        # Normalize to 0.0–1.0 using only the 7 known FER2013 labels
        # Convert numpy.float32 → Python float to avoid JSON serialization errors
        normalized: dict[str, float] = {}
        for deepface_label, app_label in DEEPFACE_TO_APP.items():
            raw_val = float(raw_emotions.get(deepface_label, 0.0))
            normalized[app_label] = raw_val

        total = sum(normalized.values()) or 1.0
        normalized = {k: round(v / total, 4) for k, v in normalized.items()}

        # Map dominant emotion to app label
        dominant_app: str = DEEPFACE_TO_APP.get(dominant_raw, "Neutral")
        confidence: float = normalized.get(dominant_app, 0.0)

        print(f"[AAKAR] Result: {dominant_app} ({confidence:.1%}), all={normalized}")

        return JSONResponse(content={
            "emotion": dominant_app,        # e.g. "Happy"  (matches app label)
            "confidence": confidence,        # 0.0–1.0
            "all_emotions": normalized,      # {"Angry": 0.02, "Happy": 0.85, ...}
        })

    except ValueError as exc:
        msg = str(exc).lower()
        print(f"[AAKAR] ValueError: {exc}")
        if any(word in msg for word in ["face", "detect", "no face", "cannot"]):
            return JSONResponse(
                status_code=422,
                content={
                    "error": "No face detected",
                    "detail": "Use a clear, front-facing, well-lit photo.",
                },
            )
        return JSONResponse(status_code=422, content={"error": str(exc)})

    except Exception as exc:
        tb = traceback.format_exc()
        print(f"[AAKAR] Exception:\n{tb}")
        return JSONResponse(
            status_code=500,
            content={"error": "Analysis failed", "detail": str(exc)},
        )

    finally:
        if tmp_path and os.path.exists(tmp_path):
            try:
                os.remove(tmp_path)
                print(f"[AAKAR] Deleted temp: {tmp_path}")
            except Exception:
                pass


@app.get("/emotion-history/{user_id}")
def get_history(user_id: str):
    return {"user_id": user_id, "emotions": APP_EMOTIONS, "history": []}
