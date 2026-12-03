FROM swift:6.0-jammy
USER root
RUN apt-get update && apt-get install -y --no-install-recommends qpdf && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY . .
RUN swift build
CMD ["sh", "test.sh"]
