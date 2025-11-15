#!/bin/bash

# Ruta del docker-compose.yml
DC_FILE="./docker/docker-compose.yml"

# Nombre de los servicios
SERVICE_MARIADB="mariadb"
SERVICE_LIFERAY="liferay"

# Nombre contenedor MariaDB
CONTAINER_MARIADB="liferay-mariadb"

chmod +x ./docker/liferay/activate-license.sh

# Función para comprobar si MariaDB está healthy
wait_for_mariadb() {
    echo "Esperando a que MariaDB esté lista..."
    until [ "$(docker inspect --format='{{.State.Health.Status}}' ${CONTAINER_MARIADB})" == "healthy" ]; do
        echo -n "."
        sleep 2
    done
    echo "MariaDB está lista ✅"
}

# Arrancar MariaDB
start_mariadb() {
    echo "Arrancando solo MariaDB..."
    docker compose -f "$DC_FILE" up -d "$SERVICE_MARIADB"
    wait_for_mariadb
}

# Arrancar todo (MariaDB + Liferay)
start_all() {
    echo "Arrancando MariaDB y Liferay..."
    docker compose -f "$DC_FILE" up -d "$SERVICE_MARIADB"
    wait_for_mariadb
    docker compose -f "$DC_FILE" up -d "$SERVICE_LIFERAY"
    wait_for_liferay
    echo "Activando licencia..."
    ./docker/liferay/activate-license.sh
    deploy_all
}

# Parar todos los servicios
stop_all() {
    echo "Parando todos los servicios..."
    docker compose -f "$DC_FILE" down
}

# Borrar contenedores, volúmenes y redes
rm_all() {
    echo "Eliminando contenedores, volúmenes y redes..."
    docker compose -f "$DC_FILE" down -v --remove-orphans
    echo "🧹 Limpiando carpeta de despliegue previa..."
    rm -f ./docker/liferay/deploy/*
}

# Reiniciar solo Liferay
restart_liferay() {
    echo "🧹 Limpiando carpeta de despliegue previa..."
    rm -f ./docker/liferay/deploy/*
    echo "Reiniciando solo Liferay..."
    docker compose -f "$DC_FILE" restart "$SERVICE_LIFERAY"
    wait_for_liferay
    echo "Activando licencia..."
    ./docker/liferay/activate-license.sh
    deploy_all
}

liferay-cleaner() {
    echo "Limpiando temporales y caches de Liferay..."
    docker exec -it liferay bash -c "rm -rf /opt/liferay/work/* /opt/liferay/tomcat/temp/* /opt/liferay/tomcat/work/*"
}

wait_for_liferay() {
    echo "Esperando a que Liferay esté listo..."
    until [ "$(docker inspect --format='{{.State.Health.Status}}' liferay)" == "healthy" ]; do
        echo -n "."
        sleep 2
    done
    echo "Liferay levantado ✅ http://localhost:8080"
}

deploy_all() {
    echo "Compilando y desplegando módulos, client extensions y theme..."
    rm -f ./docker/liferay/deploy/*
    rm -rf ./docker/liferay/osgi/*
    ./gradlew clean deploy
    for file in ./docker/liferay/osgi/modules/*.jar; do
      docker cp "$file" liferay:/opt/liferay/osgi/modules/
    done
    for file in ./docker/liferay/osgi/client-extensions/*.zip; do
      docker cp "$file" liferay:/opt/liferay/osgi/client-extensions/
    done
    for file in ./docker/liferay/deploy/*.war; do
      docker cp "$file" liferay:/opt/liferay/osgi/war/
    done
}

# Comprobar argumentos
case "$1" in
    start)
        start_all
        ;;
    start-mariadb)
        start_mariadb
        ;;
    stop)
        stop_all
        ;;
    rm)
        rm_all
        ;;
    restart-liferay)
        restart_liferay
        ;;
    deploy-all)
        deploy_all
        ;;
    liferay-clean)
        liferay-cleaner
        ;;
    *)
        echo "Uso: $0 {start | start-mariadb | stop | rm | restart-liferay | deploy-all}"
        exit 1
        ;;
esac
