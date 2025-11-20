FROM python:3.11-slim
WORKDIR /app
COPY . /app
RUN pip install --no-cache-dir --upgrade pip && pip install --no-cache-dir Django==4.2
RUN chmod +x /app/setup.sh /app/run.sh /app/test.sh
RUN /app/setup.sh
CMD ["/app/test.sh"]
