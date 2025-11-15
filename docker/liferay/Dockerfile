# Imagen base oficial de Liferay DXP
FROM liferay/dxp:2025.q1.0-lts

# Cambiar a root para instalar/cambiar permisos
USER root

# Copiar scripts
COPY wait-for.sh /wait-for.sh
COPY entrypoint.sh /entrypoint.sh

RUN chmod +x /wait-for.sh /entrypoint.sh \
    && rm -f /opt/liferay/data/license/* \
    && rm -f /opt/liferay/osgi/modules/*license*.xml /opt/liferay/osgi/modules/*activation*.xml \
    && curl -L -o /opt/liferay/osgi/modules/mariadb-java-client-3.1.4.jar \
         https://downloads.mariadb.com/Connectors/java/connector-java-3.1.4/mariadb-java-client-3.1.4.jar \
    && chmod 644 /opt/liferay/osgi/modules/mariadb-java-client-3.1.4.jar \
    && chown liferay:liferay /opt/liferay/osgi/modules/mariadb-java-client-3.1.4.jar \
    && apt-get update && apt-get install -y netcat-openbsd && rm -rf /var/lib/apt/lists/*

# Copiar configs y portal-ext.properties
COPY configs /opt/liferay/osgi/configs
COPY configs/portal-ext.properties /opt/liferay/portal-ext.properties

# Instalar netcat
RUN apt-get update && apt-get install -y netcat-openbsd && rm -rf /var/lib/apt/lists/*

# Cambiar a usuario liferay
USER liferay

ENTRYPOINT ["/entrypoint.sh"]