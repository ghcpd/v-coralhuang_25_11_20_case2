FROM python:3.11-slim

WORKDIR /app

RUN apt-get update && \
    apt-get install -y --no-install-recommends curl && \
    rm -rf /var/lib/apt/lists/*

COPY requirements.txt requirements.txt
RUN pip install --upgrade pip && pip install -r requirements.txt

COPY . .

RUN chmod +x setup.sh run.sh test.sh

RUN /bin/bash setup.sh

CMD ["/bin/bash", "test.sh"]
