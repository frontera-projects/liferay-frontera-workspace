#!/bin/bash
set -e

CONTAINER_NAME="liferay"
LICENSE_SOURCE="./docker/liferay/activation-key-*.xml"
LICENSE_TARGET="/opt/liferay/deploy"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WAIT_FOR="$SCRIPT_DIR/wait-for.sh"

echo "⏳ Esperando a que Liferay esté operativo en localhost:8080..."
"$WAIT_FOR" localhost 8080 -- echo "✅ Liferay responde en el puerto 8080."


echo "📄 Copiando licencia desde el host al contenedor..."
docker cp $LICENSE_SOURCE $CONTAINER_NAME:$LICENSE_TARGET

echo "🔧 Ajustando permisos dentro del contenedor..."
docker exec -u 0 $CONTAINER_NAME bash -c "chown liferay:liferay $LICENSE_TARGET/*.xml"

echo "🎉 Licencia desplegada correctamente."