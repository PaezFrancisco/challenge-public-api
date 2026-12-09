FROM python:3.11-slim-bookworm

ENV OPENSSL_armcap=0

# Install Java (required by PySpark) and procps
RUN apt-get update && \
    apt-get install -y --no-install-recommends openjdk-17-jre-headless procps && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy and install dependencies (in a separate layer to take advantage of the cache)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

EXPOSE 5000

CMD ["flask", "run", "--host=0.0.0.0"]
