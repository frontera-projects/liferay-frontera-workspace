#!/bin/sh
# wait-for.sh

HOST="$1"
PORT="${2:-3306}"
shift 2  # quitamos HOST y PORT

# Si hay un --, quitamos el primer parámetro
if [ "$1" = "--" ]; then
  shift
fi

# Mostrar mensaje de espera solo una vez
while ! nc -z "$HOST" "$PORT"; do
  sleep 1
done

echo "Connection to $HOST:$PORT succeeded ✅"

# Ejecutar el comando que viene después del --
if [ "$#" -gt 0 ]; then
  exec "$@"
fi