FROM python:3.12-slim
RUN useradd --create-home appuser
WORKDIR /app
COPY app/app.py .
ENV PORT=8080 PYTHONUNBUFFERED=1
EXPOSE 8080
USER appuser
CMD ["python", "app.py"]