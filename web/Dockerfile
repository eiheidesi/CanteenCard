FROM python:3.11-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . /app

# Run as an unprivileged user: the app needs no root, and the database
# password comes from the environment instead of being baked into the image.
RUN useradd --create-home app \
    && mkdir -p /var/log/canteencard /app/exports /app/backups \
    && touch /var/log/canteencard/app.log \
    && printf 'receipt,kind,amount\n1,transfer,4.50\n2,topup,20.00\n' > /app/exports/transactions-2026-11.csv \
    && printf 'username,role,balance\nadmin,admin,0.00\ncashier.wu,cashier,0.00\nalice,student,20.00\n' \
        > /app/backups/cards_backup.csv \
    && chown -R app:app /var/log/canteencard /app/backups \
    && chmod 0750 /var/log/canteencard /app/backups \
    && chmod 0644 /app/exports/transactions-2026-11.csv

USER app

EXPOSE 5000

CMD ["python", "app.py"]
