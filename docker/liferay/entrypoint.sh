#!/bin/bash
set -e

echo "Esperando a que MariaDB esté listo..."
/wait-for.sh mariadb 3306 -- echo "MariaDB lista ✅"

echo "Arrancando Liferay..."
exec /opt/liferay/tomcat/bin/catalina.sh run