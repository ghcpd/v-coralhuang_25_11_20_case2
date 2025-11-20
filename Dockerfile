FROM python:3.10-slim

# Set working directory
WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    curl \
    procps \
    && rm -rf /var/lib/apt/lists/*

# Copy project files
COPY . /app/

# Make scripts executable
RUN chmod +x setup.sh run.sh test.sh

# Run setup to install dependencies and prepare database
RUN bash setup.sh

# Expose port 8000
EXPOSE 8000

# Run tests as the main command
CMD ["bash", "test.sh"]
