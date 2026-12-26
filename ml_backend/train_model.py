"""
Trains an IsolationForest (anomaly detector) + RandomForestRegressor (risk score 0..100)
on tourist trajectory features and saves them to model_bundle.joblib.
"""
from pathlib import Path
import joblib
import numpy as np
from sklearn.ensemble import IsolationForest, RandomForestRegressor
from sklearn.preprocessing import StandardScaler

MODEL_PATH = Path(__file__).parent / "model_bundle.joblib"


def generate_dataset(seed: int = 42):
    rng = np.random.default_rng(seed)

    # Features: [speed_mps, idle_seconds, distance_span_m, zone_risk_level (1..5), is_night (0/1), is_resting_green (0/1)]
    # 1. Normal walking / sightseeing in safe zones
    n_normal = 800
    normal_x = np.column_stack([
        rng.uniform(0.3, 4.5, n_normal),        # walking / slow transit
        rng.uniform(0, 60, n_normal),           # short pauses
        rng.uniform(15, 250, n_normal),         # steady movement
        rng.choice([1, 2], n_normal, p=[0.8, 0.2]),
        rng.choice([0, 1], n_normal, p=[0.85, 0.15]),
        rng.choice([0, 1], n_normal, p=[0.7, 0.3]),
    ])
    normal_y = rng.uniform(5, 24, n_normal)

    # 2. Safe / Resting (Green button active — stationary but safe)
    n_rest = 300
    rest_x = np.column_stack([
        rng.uniform(0.0, 0.4, n_rest),
        rng.uniform(90, 900, n_rest),
        rng.uniform(0, 5, n_rest),
        np.ones(n_rest),
        rng.choice([0, 1], n_rest),
        np.ones(n_rest),
    ])
    rest_y = rng.uniform(4, 15, n_rest)

    # 3. Anomalous / High-Risk trajectories (danger zones, erratic speed, unflagged idle)
    n_anom = 400
    anom_x = np.column_stack([
        rng.choice([0.0, 32.0], n_anom) + rng.uniform(0, 6, n_anom),
        rng.uniform(120, 600, n_anom),
        rng.uniform(0, 8, n_anom),
        rng.choice([3, 4, 5], n_anom, p=[0.3, 0.3, 0.4]),
        rng.choice([0, 1], n_anom, p=[0.4, 0.6]),
        np.zeros(n_anom),
    ])
    anom_y = rng.uniform(68, 98, n_anom)

    X = np.vstack([normal_x, rest_x, anom_x])
    y = np.concatenate([normal_y, rest_y, anom_y])
    return X, y


def train_and_save() -> dict:
    X, y = generate_dataset()
    scaler = StandardScaler()
    X_scaled = scaler.fit_transform(X)

    # Fit IsolationForest primarily on normal + resting trajectories
    iso = IsolationForest(contamination=0.22, random_state=42)
    iso.fit(X_scaled)

    reg = RandomForestRegressor(n_estimators=80, max_depth=8, random_state=42)
    reg.fit(X_scaled, y)

    bundle = {"scaler": scaler, "iso": iso, "reg": reg}
    joblib.dump(bundle, MODEL_PATH)
    print(f"[ML] Saved trained IsolationForest + RandomForest bundle to {MODEL_PATH}")
    return bundle


if __name__ == "__main__":
    train_and_save()
