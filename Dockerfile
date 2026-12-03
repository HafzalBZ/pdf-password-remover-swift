FROM swift:6.0-jammy
USER root
RUN ! command -v qpdf
WORKDIR /app
COPY . .
RUN swift build
CMD ["sh", "test.sh"]
