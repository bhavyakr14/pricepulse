# PricePulse - Adaptive Dynamic Pricing & Revenue Optimization Engine

Project 2 of the *AI Internship Master Portfolio 2026-2027*.  An end-to-end pricing system:
data -> features -> Random Forest / XGBoost -> pricing engine (competitor blending, inventory &
demand rules, flash-sale detection, guard-rails) -> FastAPI -> Streamlit -> Docker / AWS.

## Quick start
```bash
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
export PYTHONPATH=src            # Windows PowerShell: $env:PYTHONPATH="src"
bash scripts/run_pipeline.sh     # generate data, train models, train RL policy
uvicorn pricepulse.api:app --port 8000        # API  -> http://localhost:8000/docs
streamlit run app/dashboard.py                # UI   -> http://localhost:8501
pytest -q tests
```
Docker: `docker compose up --build` (API :8000, dashboard :8501, Redis cache).

## Roadmap coverage (from the guide)
| Level | Item | Where |
|---|---|---|
| Basic | Random Forest price regressor, feature engineering, label encoding, Streamlit | `train.py`, `features.py`, `app/dashboard.py` |
| Intermediate | XGBoost (target MAE < 8), competitor API, sliding-window demand (5 min / 1 min slide), FastAPI | `train.py`, `competitor.py`, `flash_sale.py`, `api.py` |
| Advanced | Flash-sale detection (Flink-CEP equivalent), 30/70 competitor blending, inventory & demand adjustments, RL pricing, non-linear optimisation | `flash_sale.py`, `pricing_engine.py`, `rl_agent.py`, `optimizer.py` |
| Ops | Real-time alerts, Prometheus-style metrics, revenue tracking, Kafka, Redis, Lambda, EC2, S3 | `monitoring.py`, `streaming/`, `deploy/` |

## API
* `POST /recommend` - price recommendation (see `/docs` for the schema)
* `POST /events/order` - feed order events to the flash-sale detector
* `GET /alerts`, `GET /metrics` (Prometheus text format), `GET /health`

```bash
curl -X POST localhost:8000/recommend -H 'content-type: application/json' -d \
 '{"sku_id":"SKU_0001","category":"home","base_price":70,"cost":40,"competitor_price":66,
   "inventory":120,"demand_7d":9,"dow":2,"month":11}'
```

## Notes
* The dataset is **synthetic** (`data_generator.py`) with a known demand curve, so metrics
  (R^2 ~ 0.99) are optimistic. Swap in the Kaggle e-commerce / UCI price-elasticity data by
  producing the same columns (see `data_generator.generate`) to get realistic numbers.
* The flash-sale detector is a pure-Python equivalent of the Flink CEP job; `streaming/kafka_consumer.py`
  wires it to Kafka. For a real Flink deployment, port the window logic to PyFlink.
* RL uses tabular Q-learning (fast, dependency-free). To upgrade to DQN/PPO, wrap `PricingEnv`
  in a Gymnasium env and train with stable-baselines3.
* Business targets (10-20% uplift, 15% fewer stockouts) must be validated with an A/B test or
  off-policy evaluation on real data - they are not claimed by this synthetic setup.

## AWS free tier
EC2 t2.micro: `deploy/ec2_setup.sh` | S3: `deploy/s3_sync.sh <bucket>` | Lambda: `deploy/lambda_handler.py`
(container image) behind API Gateway | CloudWatch for logs.
