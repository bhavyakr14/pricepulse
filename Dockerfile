FROM python:3.11-slim
WORKDIR /app
ENV PYTHONPATH=/app/src PYTHONUNBUFFERED=1
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
RUN python -m pricepulse.data_generator && python -m pricepulse.train && python -m pricepulse.rl_agent
EXPOSE 8000 8501
CMD ["uvicorn", "pricepulse.api:app", "--host", "0.0.0.0", "--port", "8000"]
