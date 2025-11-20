FROM python:3.11-slim
WORKDIR /app

# Install system deps
RUN apt-get update && apt-get install -y --no-install-recommends curl gcc libpq-dev && rm -rf /var/lib/apt/lists/*

# Copy project
COPY . /app

# Install python deps and run migrations
RUN pip install --upgrade pip setuptools wheel
RUN pip install "Django>=4.2,<5"

RUN chmod +x /app/setup.sh /app/run.sh /app/test.sh
RUN /app/setup.sh

EXPOSE 8000

CMD ["/app/test.sh"]
