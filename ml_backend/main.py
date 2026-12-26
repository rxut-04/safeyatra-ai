from contextlib import asynccontextmanager
import joblib
import numpy as np
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel

from train_model import MODEL_PATH, train_and_save

_bundle: dict = {}


@asynccontextmanager
async def lifespan(app: FastAPI):
    global _bundle
    if MODEL_PATH.exists():
        _bundle = joblib.load(MODEL_PATH)
    else:
        _bundle = train_and_save()
    yield


app = FastAPI(title="SafeYatra AI/ML Risk Engine", version="1.0.0", lifespan=lifespan)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


class TelemetryInput(BaseModel):
    speed_mps: float = 1.0
    idle_seconds: float = 0.0
    distance_span_m: float = 20.0
    zone_risk_level: int = 1
    is_night: int = 0
    is_resting_green: int = 0


@app.get("/health")
def health():
    return {"status": "ok", "model": "IsolationForest + RandomForestRegressor"}


@app.post("/predict-risk")
def predict_risk(data: TelemetryInput):
    features = np.array([[
        data.speed_mps,
        data.idle_seconds,
        data.distance_span_m,
        data.zone_risk_level,
        data.is_night,
        data.is_resting_green,
    ]])

    scaled = _bundle["scaler"].transform(features)
    iso_pred = int(_bundle["iso"].predict(scaled)[0])  # -1 = anomaly, 1 = normal
    reg_score = float(_bundle["reg"].predict(scaled)[0])

    # Safety guardrails matching the research paper
    if data.is_resting_green == 1 and data.zone_risk_level <= 2:
        reg_score = min(reg_score, 18.0)
        iso_pred = 1

    if data.zone_risk_level >= 4:
        reg_score = max(reg_score, 72.0)

    score = int(np.clip(round(reg_score), 0, 100))
    anomaly = iso_pred == -1 or score >= 65

    reasons = []
    if data.zone_risk_level >= 4:
        reasons.append("ML: High-risk / Danger geo-fence exposure")
    elif data.zone_risk_level == 3:
        reasons.append("ML: Restricted zone boundary entered")
    if data.is_resting_green == 1:
        reasons.append("ML: Stationary suppressed (Safe/Resting active)")
    elif data.idle_seconds >= 90 and data.distance_span_m < 6:
        reasons.append("ML: Abnormal stationary duration detected")
    if data.speed_mps > 28:
        reasons.append("ML: Sudden high-speed trajectory spike")
    if iso_pred == -1 and not reasons:
        reasons.append("ML: IsolationForest flagged trajectory outlier")
    if not reasons:
        reasons.append("ML: Normal trajectory inside safe corridor")

    level = (
        "Critical" if score >= 75 else
        "High" if score >= 50 else
        "Moderate" if score >= 25 else
        "Low"
    )

    return {
        "score": score,
        "level": level,
        "anomaly_detected": anomaly,
        "model_source": "sklearn_isolation_forest",
        "reasons": reasons,
    }
